import { Inject, Injectable } from '@nestjs/common';
import {
  assertNoForbiddenFields,
  ConflictError,
  LIFE_EVENT_CHOICES,
  parseLifeEventVersion,
  resolveLifeEventWrite,
  type CaffeineDrink,
  type ExerciseIntensity,
  type LifeEventType,
  type LifeEventVersion,
  type LifeEventWriteOutcome,
  type MealSize,
  type RestKind,
  type ZonedTimestamp,
} from '@flowwave/core';
import type { Prisma } from '../../generated/prisma/client.js';
import { CLOCK, type Clock } from '../common/clock.js';
import { requireUuid } from '../importedRecords/ownership.js';
import { isUniqueViolation, translateDatabaseError } from '../prisma/databaseErrors.js';
import { PrismaService } from '../prisma/prismaService.js';

type Tx = Prisma.TransactionClient;

/** The data source of exercise and sleep the user enters by hand (decisions 0017 and 0018). */
export const MANUAL_ENTRY_SOURCE_KEY = 'manual_entry';

export interface SavedLifeEvent extends LifeEventVersion {
  readonly id: string;
}

export interface LifeEventWriteResult {
  /** What the server holds after the write; newer than the request when superseded. */
  readonly event: SavedLifeEvent;
  readonly outcome: LifeEventWriteOutcome;
}

/** A row with this ID, in whichever event table holds it. */
interface FoundEvent {
  readonly userId: string;
  readonly deletedAtUtc: Date | null;
  /** `null` when the row was not written through this endpoint (seed or import). */
  readonly stored: LifeEventVersion | null;
}

/** Another request changed the row between our read and our write. */
class ConcurrentWrite extends Error {}

const MAX_ATTEMPTS = 3;
const REST_KINDS: readonly string[] = LIFE_EVENT_CHOICES.rest;

const zoned = (utc: Date, timeZone: string, utcOffsetMinutes: number): ZonedTimestamp => ({
  utc: utc.toISOString(),
  timeZone,
  utcOffsetMinutes,
});

const zonedOrNull = (utc: Date | null, timeZone: string | null, offset: number | null): ZonedTimestamp | null =>
  utc === null || timeZone === null || offset === null ? null : zoned(utc, timeZone, offset);

const startColumns = (at: ZonedTimestamp) => ({
  startAtUtc: new Date(at.utc),
  startTimeZone: at.timeZone,
  startUtcOffsetMinutes: at.utcOffsetMinutes,
});

const endColumns = (at: ZonedTimestamp | null) => ({
  endAtUtc: at === null ? null : new Date(at.utc),
  endTimeZone: at?.timeZone ?? null,
  endUtcOffsetMinutes: at?.utcOffsetMinutes ?? null,
});

function requiredEnd(event: LifeEventVersion): ZonedTimestamp {
  // parseLifeEventVersion requires an end for exercise, rest and sleep.
  if (event.endAt === null) throw new Error(`A ${event.type} event without an end passed validation.`);
  return event.endAt;
}

function version(
  base: { version: number; startAt: ZonedTimestamp; deletedAtUtc: Date | null; note: string | null },
  fields: Pick<LifeEventVersion, 'type' | 'endAt' | 'choice' | 'amount'>,
): LifeEventVersion {
  return {
    version: base.version,
    startAt: base.startAt,
    note: base.note,
    deleted: base.deletedAtUtc !== null,
    ...fields,
  };
}

/**
 * Lifestyle events (decision note 0017). The phone sends the whole event with
 * its version number; the highest version wins, a repeated version is
 * answered without changing anything, and a deletion is a version too.
 */
@Injectable()
export class LifeEventService {
  constructor(
    private readonly prisma: PrismaService,
    @Inject(CLOCK) private readonly clock: Clock,
  ) {}

  async save(userId: string, eventId: string, body: unknown): Promise<LifeEventWriteResult> {
    requireUuid('id', eventId);
    assertNoForbiddenFields(body);
    const incoming = parseLifeEventVersion(body, this.clock.now());
    for (let attempt = 1; ; attempt += 1) {
      try {
        return await this.prisma.$transaction((tx) => this.write(tx, userId, eventId, incoming));
      } catch (error) {
        const retry = isUniqueViolation(error) || error instanceof ConcurrentWrite;
        if (!retry || attempt >= MAX_ATTEMPTS) throw translateDatabaseError(error);
      }
    }
  }

  private async write(tx: Tx, userId: string, eventId: string, incoming: LifeEventVersion): Promise<LifeEventWriteResult> {
    const found = await this.find(tx, eventId);
    if (found && (found.userId !== userId || found.stored === null)) {
      throw new ConflictError('id', 'This event ID is already used.');
    }
    const stored = found?.stored ?? null;
    const outcome = resolveLifeEventWrite(eventId, stored, incoming);
    if (outcome === 'unchanged' || outcome === 'superseded') {
      return { event: { id: eventId, ...stored! }, outcome };
    }
    const deletedAtUtc = incoming.deleted ? (found?.deletedAtUtc ?? this.clock.now()) : null;
    if (stored === null) {
      await this.create(tx, userId, eventId, incoming, deletedAtUtc);
    } else {
      await this.update(tx, userId, eventId, stored.version, incoming, deletedAtUtc);
    }
    return { event: { id: eventId, ...incoming }, outcome };
  }

  /** Event IDs are unique across the event tables, so the type of an event never changes. */
  private async find(tx: Tx, id: string): Promise<FoundEvent | null> {
    const meal = await tx.mealEvent.findUnique({ where: { id } });
    if (meal) {
      const fromForm = meal.mealType === null && meal.size !== null;
      return {
        userId: meal.userId,
        deletedAtUtc: meal.deletedAtUtc,
        stored: fromForm
          ? version(
              { ...meal, startAt: zoned(meal.eatenAtUtc, meal.eatenTimeZone, meal.eatenUtcOffsetMinutes) },
              { type: 'meal', endAt: null, choice: meal.size, amount: null },
            )
          : null,
      };
    }
    const caffeine = await tx.caffeineEvent.findUnique({ where: { id } });
    if (caffeine) {
      return {
        userId: caffeine.userId,
        deletedAtUtc: caffeine.deletedAtUtc,
        stored:
          caffeine.drink === null
            ? null
            : version(
                {
                  ...caffeine,
                  startAt: zoned(caffeine.consumedAtUtc, caffeine.consumedTimeZone, caffeine.consumedUtcOffsetMinutes),
                },
                { type: 'caffeine', endAt: null, choice: caffeine.drink, amount: caffeine.amount },
              ),
      };
    }
    const exercise = await tx.activitySession.findUnique({
      where: { id },
      include: { dataSource: { select: { sourceKey: true } } },
    });
    if (exercise) {
      const manual = exercise.dataSource.sourceKey === MANUAL_ENTRY_SOURCE_KEY && exercise.intensity !== null;
      return {
        userId: exercise.userId,
        deletedAtUtc: exercise.deletedAtUtc,
        stored: manual
          ? version(
              { ...exercise, startAt: zoned(exercise.startAtUtc, exercise.startTimeZone, exercise.startUtcOffsetMinutes) },
              {
                type: 'exercise',
                endAt: zoned(exercise.endAtUtc, exercise.endTimeZone, exercise.endUtcOffsetMinutes),
                choice: exercise.intensity,
                amount: null,
              },
            )
          : null,
      };
    }
    const rest = await tx.restEvent.findUnique({ where: { id } });
    if (rest) {
      const endAt = zonedOrNull(rest.endAtUtc, rest.endTimeZone, rest.endUtcOffsetMinutes);
      return {
        userId: rest.userId,
        deletedAtUtc: rest.deletedAtUtc,
        stored:
          REST_KINDS.includes(rest.restType) && endAt !== null
            ? version(
                { ...rest, startAt: zoned(rest.startAtUtc, rest.startTimeZone, rest.startUtcOffsetMinutes) },
                { type: 'rest', endAt, choice: rest.restType, amount: null },
              )
            : null,
      };
    }
    const sleep = await tx.sleepSession.findUnique({
      where: { id },
      include: { dataSource: { select: { sourceKey: true } } },
    });
    if (sleep) {
      const manual = sleep.dataSource.sourceKey === MANUAL_ENTRY_SOURCE_KEY && sleep.sourceRecordId === null;
      return {
        userId: sleep.userId,
        deletedAtUtc: sleep.deletedAtUtc,
        stored: manual
          ? version(
              { ...sleep, startAt: zoned(sleep.startAtUtc, sleep.startTimeZone, sleep.startUtcOffsetMinutes) },
              {
                type: 'sleep',
                endAt: zoned(sleep.endAtUtc, sleep.endTimeZone, sleep.endUtcOffsetMinutes),
                choice: null,
                amount: null,
              },
            )
          : null,
      };
    }
    const focus = await tx.focusSession.findUnique({ where: { id } });
    if (focus) {
      const fromButton = focus.plannedDurationMinutes === null && focus.selfRatedFocus === null;
      return {
        userId: focus.userId,
        deletedAtUtc: focus.deletedAtUtc,
        stored: fromButton
          ? version(
              { ...focus, startAt: zoned(focus.startAtUtc, focus.startTimeZone, focus.startUtcOffsetMinutes) },
              {
                type: 'focus',
                endAt: zonedOrNull(focus.endAtUtc, focus.endTimeZone, focus.endUtcOffsetMinutes),
                choice: null,
                amount: null,
              },
            )
          : null,
      };
    }
    return null;
  }

  private async create(tx: Tx, userId: string, id: string, event: LifeEventVersion, deletedAtUtc: Date | null): Promise<void> {
    const common = { id, userId, version: event.version, note: event.note, deletedAtUtc };
    switch (event.type) {
      case 'meal':
        await tx.mealEvent.create({ data: { ...common, ...this.mealColumns(event) } });
        return;
      case 'caffeine':
        await tx.caffeineEvent.create({ data: { ...common, ...this.caffeineColumns(event) } });
        return;
      case 'exercise':
        await tx.activitySession.create({
          data: {
            ...common,
            dataSourceId: await this.manualSource(tx, userId),
            idempotencyKey: `${MANUAL_ENTRY_SOURCE_KEY}:${id}`,
            ...this.exerciseColumns(event),
          },
        });
        return;
      case 'sleep':
        await tx.sleepSession.create({
          data: {
            ...common,
            dataSourceId: await this.manualSource(tx, userId),
            idempotencyKey: `${MANUAL_ENTRY_SOURCE_KEY}:${id}`,
            ...this.sleepColumns(event),
          },
        });
        return;
      case 'rest':
        await tx.restEvent.create({ data: { ...common, ...this.restColumns(event) } });
        return;
      case 'focus':
        await tx.focusSession.create({ data: { ...common, ...this.focusColumns(event) } });
        return;
    }
  }

  private async update(
    tx: Tx,
    userId: string,
    id: string,
    storedVersion: number,
    event: LifeEventVersion,
    deletedAtUtc: Date | null,
  ): Promise<void> {
    const where = { id, userId, version: storedVersion };
    const common = { version: event.version, note: event.note, deletedAtUtc };
    const updates: Record<LifeEventType, () => Promise<{ count: number }>> = {
      meal: () => tx.mealEvent.updateMany({ where, data: { ...common, ...this.mealColumns(event) } }),
      caffeine: () => tx.caffeineEvent.updateMany({ where, data: { ...common, ...this.caffeineColumns(event) } }),
      exercise: () => tx.activitySession.updateMany({ where, data: { ...common, ...this.exerciseColumns(event) } }),
      rest: () => tx.restEvent.updateMany({ where, data: { ...common, ...this.restColumns(event) } }),
      focus: () => tx.focusSession.updateMany({ where, data: { ...common, ...this.focusColumns(event) } }),
      sleep: () => tx.sleepSession.updateMany({ where, data: { ...common, ...this.sleepColumns(event) } }),
    };
    const { count } = await updates[event.type]();
    if (count !== 1) throw new ConcurrentWrite();
  }

  private async manualSource(tx: Tx, userId: string): Promise<string> {
    const source = await tx.healthDataSource.upsert({
      where: { userId_sourceKey: { userId, sourceKey: MANUAL_ENTRY_SOURCE_KEY } },
      create: { userId, kind: 'manual_entry', sourceKey: MANUAL_ENTRY_SOURCE_KEY },
      update: {},
      select: { id: true },
    });
    return source.id;
  }

  private mealColumns(event: LifeEventVersion) {
    return {
      eatenAtUtc: new Date(event.startAt.utc),
      eatenTimeZone: event.startAt.timeZone,
      eatenUtcOffsetMinutes: event.startAt.utcOffsetMinutes,
      mealType: null,
      mealTypeMissingReason: 'not_recorded' as const,
      size: event.choice as MealSize,
      sizeMissingReason: null,
    };
  }

  private caffeineColumns(event: LifeEventVersion) {
    return {
      consumedAtUtc: new Date(event.startAt.utc),
      consumedTimeZone: event.startAt.timeZone,
      consumedUtcOffsetMinutes: event.startAt.utcOffsetMinutes,
      drink: event.choice as CaffeineDrink,
      drinkMissingReason: null,
      amount: event.amount,
      amountMissingReason: event.amount === null ? ('user_skipped' as const) : null,
    };
  }

  private exerciseColumns(event: LifeEventVersion) {
    const end = requiredEnd(event);
    return {
      ...startColumns(event.startAt),
      endAtUtc: new Date(end.utc),
      endTimeZone: end.timeZone,
      endUtcOffsetMinutes: end.utcOffsetMinutes,
      activityType: null,
      activityTypeMissingReason: 'not_recorded' as const,
      intensity: event.choice as ExerciseIntensity,
      intensityMissingReason: null,
      sourceUpdatedAtUtc: this.clock.now(),
    };
  }

  private restColumns(event: LifeEventVersion) {
    return {
      ...startColumns(event.startAt),
      ...endColumns(requiredEnd(event)),
      restType: event.choice as RestKind,
    };
  }

  private focusColumns(event: LifeEventVersion) {
    const ended = event.endAt !== null;
    return {
      ...startColumns(event.startAt),
      ...endColumns(event.endAt),
      // Stopped by the user, with no plan to end early against (decision 0017).
      outcome: ended ? ('completed' as const) : null,
      selfRatedFocusMissingReason: ended ? ('not_recorded' as const) : null,
    };
  }

  private sleepColumns(event: LifeEventVersion) {
    const end = requiredEnd(event);
    return {
      ...startColumns(event.startAt),
      endAtUtc: new Date(end.utc),
      endTimeZone: end.timeZone,
      endUtcOffsetMinutes: end.utcOffsetMinutes,
      // Entered by hand: the user is not asked about stages (decision 0018).
      deepSleepMinutes: null,
      lightSleepMinutes: null,
      remSleepMinutes: null,
      awakeMinutes: null,
      stagesMissingReason: 'not_recorded' as const,
      sourceUpdatedAtUtc: this.clock.now(),
    };
  }
}
