import { Injectable } from '@nestjs/common';
import { assertNoForbiddenFields, HEALTH_ACTIVITY_TYPES, ValidationError, type HealthActivityType, type ZonedTimestamp } from '@flowwave/core';
import { ConsentService } from '../consent/consentService.js';
import { PrismaService } from '../prisma/prismaService.js';
import type { ImportedRecordDeletion } from './healthSampleRepository.js';
import { importIdempotently, tombstoneIdempotently, type ImportResult } from './idempotentImport.js';
import { requireActiveDataSource, requireUuid } from './ownership.js';
import { requireDate, requireNonBlank, zonedColumns } from './zonedColumns.js';

/** Consent scope exercise sessions are imported under (decision 0018). */
export const EXERCISE_CONSENT_SCOPE = 'exercise_sessions';

export interface ActivitySessionImport {
  readonly dataSourceId: string;
  readonly activityType: HealthActivityType;
  readonly start: ZonedTimestamp;
  readonly end: ZonedTimestamp;
  readonly sourceRecordId: string;
  readonly sourceUpdatedAt: Date;
  readonly idempotencyKey: string;
}

/**
 * Exercise sessions imported from Health Connect. Health Connect has no
 * intensity, so it is stored as missing (`source_unavailable`), never guessed.
 */
@Injectable()
export class ActivitySessionRepository {
  constructor(
    private readonly prisma: PrismaService,
    private readonly consents: ConsentService,
  ) {}

  async importSession(userId: string, session: ActivitySessionImport): Promise<ImportResult> {
    assertNoForbiddenFields(session);
    requireUuid('userId', userId);
    if (!(HEALTH_ACTIVITY_TYPES as readonly string[]).includes(session.activityType)) {
      throw new ValidationError('activityType', 'Unknown activity type.');
    }
    const sourceKind = await requireActiveDataSource(this.prisma, userId, session.dataSourceId);
    await this.consents.assertHealthDataConsent(userId, sourceKind, EXERCISE_CONSENT_SCOPE);

    const start = zonedColumns('start', session.start);
    const end = zonedColumns('end', session.end);
    const idempotencyKey = requireNonBlank('idempotencyKey', session.idempotencyKey);
    const sourceRecordId = requireNonBlank('sourceRecordId', session.sourceRecordId);
    const sourceUpdatedAtUtc = requireDate('sourceUpdatedAt', session.sourceUpdatedAt);

    const content = {
      dataSourceId: session.dataSourceId,
      activityType: session.activityType,
      activityTypeMissingReason: null,
      startAtUtc: start.atUtc,
      startTimeZone: start.timeZone,
      startUtcOffsetMinutes: start.utcOffsetMinutes,
      endAtUtc: end.atUtc,
      endTimeZone: end.timeZone,
      endUtcOffsetMinutes: end.utcOffsetMinutes,
      intensity: null,
      intensityMissingReason: 'source_unavailable' as const,
      sourceRecordId,
    };

    return importIdempotently({
      idempotencyKey,
      sourceUpdatedAt: sourceUpdatedAtUtc,
      content,
      insert: async (id) =>
        (
          await this.prisma.activitySession.createMany({
            data: [{ id, userId, ...content, sourceUpdatedAtUtc, idempotencyKey }],
            skipDuplicates: true,
          })
        ).count,
      findExisting: () =>
        this.prisma.activitySession.findFirst({
          where: { userId, OR: [{ idempotencyKey }, { dataSourceId: session.dataSourceId, sourceRecordId }] },
        }),
      updateIfOlder: async (id) =>
        (
          await this.prisma.activitySession.updateMany({
            where: { id, userId, sourceUpdatedAtUtc: { lt: sourceUpdatedAtUtc } },
            data: { ...content, sourceUpdatedAtUtc, deletedAtUtc: null, version: { increment: 1 } },
          })
        ).count,
    });
  }

  /** Applies a deletion at the source. Returns `null` when nothing was ever stored under the key. */
  async deleteSession(userId: string, deletion: ImportedRecordDeletion): Promise<ImportResult | null> {
    requireUuid('userId', userId);
    const idempotencyKey = requireNonBlank('idempotencyKey', deletion.idempotencyKey);
    const sourceUpdatedAtUtc = requireDate('sourceUpdatedAt', deletion.sourceUpdatedAt);
    return tombstoneIdempotently({
      sourceUpdatedAt: sourceUpdatedAtUtc,
      findExisting: () => this.prisma.activitySession.findFirst({ where: { userId, idempotencyKey } }),
      markDeletedIfNotNewer: async (id) =>
        (
          await this.prisma.activitySession.updateMany({
            where: { id, userId, deletedAtUtc: null, sourceUpdatedAtUtc: { lte: sourceUpdatedAtUtc } },
            data: { deletedAtUtc: new Date(), sourceUpdatedAtUtc, version: { increment: 1 } },
          })
        ).count,
    });
  }
}
