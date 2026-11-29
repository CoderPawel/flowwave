import { Inject, Injectable } from '@nestjs/common';
import {
  assertNoForbiddenFields,
  CHECK_IN_FORM_VERSION,
  ConflictError,
  parseCheckInVersion,
  resolveCheckInWrite,
  type CheckInValues,
  type CheckInVersion,
  type CheckInWriteOutcome,
  type StoredCheckInVersion,
  type ZonedTimestamp,
} from '@flowwave/core';
import type { Prisma } from '../../generated/prisma/client.js';
import { CLOCK, type Clock } from '../common/clock.js';
import { requireUuid } from '../importedRecords/ownership.js';
import { isUniqueViolation, translateDatabaseError } from '../prisma/databaseErrors.js';
import { PrismaService } from '../prisma/prismaService.js';

type Tx = Prisma.TransactionClient;

export interface SavedCheckIn extends StoredCheckInVersion {
  readonly id: string;
}

export interface CheckInWriteResult {
  /** What the server holds after the write; newer than the request when superseded. */
  readonly checkIn: SavedCheckIn;
  readonly outcome: CheckInWriteOutcome;
}

const CHECK_IN_SELECT = {
  id: true,
  userId: true,
  formVersion: true,
  version: true,
  deletedAtUtc: true,
  recordedAtUtc: true,
  recordedTimeZone: true,
  recordedUtcOffsetMinutes: true,
  energyLevel: true,
  focusLevel: true,
  overloadLevel: true,
  moodLevel: true,
  sleepinessLevel: true,
  stressLevel: true,
  note: true,
} as const;

type CheckInRow = Prisma.SelfCheckInGetPayload<{ select: typeof CHECK_IN_SELECT }>;

/** Another request changed the row between our read and our write. */
class ConcurrentWrite extends Error {}

const MAX_ATTEMPTS = 3;

function toSaved(row: CheckInRow): SavedCheckIn {
  if (row.energyLevel === null || row.focusLevel === null || row.overloadLevel === null) {
    // Ruled out by check_ins_v2_main_values_present; reaching this is a bug.
    throw new Error(`Check-in ${row.id} of form version 2 has no main values.`);
  }
  return {
    id: row.id,
    version: row.version,
    recordedAt: {
      utc: row.recordedAtUtc.toISOString(),
      timeZone: row.recordedTimeZone,
      utcOffsetMinutes: row.recordedUtcOffsetMinutes,
    },
    values: {
      energy: row.energyLevel,
      focus: row.focusLevel,
      overload: row.overloadLevel,
      mood: row.moodLevel,
      sleepiness: row.sleepinessLevel,
      stress: row.stressLevel,
      note: row.note,
    },
  };
}

function valueColumns(values: CheckInValues) {
  const optional = (value: number | null) => (value === null ? { level: null, missing: 'user_skipped' as const } : { level: value, missing: null });
  const mood = optional(values.mood);
  const sleepiness = optional(values.sleepiness);
  const stress = optional(values.stress);
  return {
    energyLevel: values.energy,
    focusLevel: values.focus,
    overloadLevel: values.overload,
    moodLevel: mood.level,
    moodMissingReason: mood.missing,
    sleepinessLevel: sleepiness.level,
    sleepinessMissingReason: sleepiness.missing,
    stressLevel: stress.level,
    stressMissingReason: stress.missing,
    note: values.note,
  };
}

function recordedColumns(recordedAt: ZonedTimestamp) {
  return {
    recordedAtUtc: new Date(recordedAt.utc),
    recordedTimeZone: recordedAt.timeZone,
    recordedUtcOffsetMinutes: recordedAt.utcOffsetMinutes,
  };
}

/**
 * Self check-ins of form version 2 (decision note 0016). The phone sends the
 * whole check-in with its version number; the highest version wins, and a
 * repeated version is answered without changing anything.
 */
@Injectable()
export class CheckInService {
  constructor(
    private readonly prisma: PrismaService,
    @Inject(CLOCK) private readonly clock: Clock,
  ) {}

  async save(userId: string, checkInId: string, body: unknown): Promise<CheckInWriteResult> {
    requireUuid('id', checkInId);
    assertNoForbiddenFields(body);
    const incoming = parseCheckInVersion(body, this.clock.now());
    for (let attempt = 1; ; attempt += 1) {
      try {
        return await this.prisma.$transaction((tx) => this.write(tx, userId, checkInId, incoming));
      } catch (error) {
        const retry = isUniqueViolation(error) || error instanceof ConcurrentWrite;
        if (!retry || attempt >= MAX_ATTEMPTS) throw translateDatabaseError(error);
      }
    }
  }

  private async write(tx: Tx, userId: string, checkInId: string, incoming: CheckInVersion): Promise<CheckInWriteResult> {
    const row = await tx.selfCheckIn.findUnique({ where: { id: checkInId }, select: CHECK_IN_SELECT });
    if (row && (row.userId !== userId || row.formVersion !== CHECK_IN_FORM_VERSION || row.deletedAtUtc !== null)) {
      throw new ConflictError('id', 'This check-in ID is already used.');
    }
    const stored = row ? toSaved(row) : null;
    const outcome = resolveCheckInWrite(checkInId, stored, incoming);
    const saved: SavedCheckIn = { id: checkInId, version: incoming.version, recordedAt: incoming.recordedAt, values: incoming.values };

    if (stored === null) {
      await tx.selfCheckIn.create({
        data: {
          id: checkInId,
          userId,
          formVersion: CHECK_IN_FORM_VERSION,
          version: incoming.version,
          ...recordedColumns(incoming.recordedAt),
          ...valueColumns(incoming.values),
        },
      });
      return { checkIn: saved, outcome };
    }
    if (outcome === 'updated') {
      const { count } = await tx.selfCheckIn.updateMany({
        where: { id: checkInId, userId, version: stored.version },
        data: { version: incoming.version, ...valueColumns(incoming.values) },
      });
      if (count !== 1) throw new ConcurrentWrite();
      return { checkIn: saved, outcome };
    }
    return { checkIn: stored, outcome };
  }
}
