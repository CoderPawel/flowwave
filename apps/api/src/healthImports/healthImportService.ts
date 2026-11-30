import { Inject, Injectable } from '@nestjs/common';
import {
  assertNoForbiddenFields,
  ConsentRequiredError,
  ForbiddenDataError,
  IdempotencyConflictError,
  parseHealthImportRecord,
  parseHealthImportSources,
  ValidationError,
  type HealthImportRecord,
} from '@flowwave/core';
import { CLOCK, type Clock } from '../common/clock.js';
import { ActivitySessionRepository } from '../importedRecords/activitySessionRepository.js';
import { HealthDataSourceRepository } from '../importedRecords/healthDataSourceRepository.js';
import { HealthSampleRepository } from '../importedRecords/healthSampleRepository.js';
import type { ImportResult } from '../importedRecords/idempotentImport.js';
import { requireUuid } from '../importedRecords/ownership.js';
import { SleepSessionRepository } from '../importedRecords/sleepSessionRepository.js';
import type { HealthImportBatchRequest, HealthImportBatchResponse, HealthImportRecordResult } from './healthImportDtos.js';

/**
 * Stores a batch of Health Connect records uploaded by the phone (decision
 * 0018). Records are independent: each is stored idempotently on its own, so
 * a batch interrupted half way is completed by sending it again.
 */
@Injectable()
export class HealthImportService {
  constructor(
    private readonly sources: HealthDataSourceRepository,
    private readonly samples: HealthSampleRepository,
    private readonly sleep: SleepSessionRepository,
    private readonly activities: ActivitySessionRepository,
    @Inject(CLOCK) private readonly clock: Clock,
  ) {}

  async importBatch(userId: string, body: HealthImportBatchRequest): Promise<HealthImportBatchResponse> {
    requireUuid('userId', userId);
    assertNoForbiddenFields(body);
    const sources = parseHealthImportSources(body.sources);
    const sourceIds = await this.sources.ensureHealthConnectSources(userId, sources);
    const sourceKeys = new Set(sourceIds.keys());
    const now = this.clock.now();

    const results: HealthImportRecordResult[] = [];
    for (const raw of body.records) {
      const idempotencyKey = typeof raw['idempotencyKey'] === 'string' ? raw['idempotencyKey'] : null;
      try {
        const record = parseHealthImportRecord(raw, sourceKeys, now);
        const dataSourceId = sourceIds.get(record.sourceKey);
        if (dataSourceId === undefined) throw new ValidationError('sourceKey', 'Not listed in the batch sources.');
        const result = await this.importRecord(userId, dataSourceId, record);
        results.push({ idempotencyKey, outcome: result?.outcome ?? 'unchanged' });
      } catch (error) {
        results.push(rejection(idempotencyKey, error));
      }
    }
    return { results };
  }

  private importRecord(userId: string, dataSourceId: string, record: HealthImportRecord): Promise<ImportResult | null> {
    const identity = {
      dataSourceId,
      sourceUpdatedAt: record.sourceUpdatedAt,
      idempotencyKey: record.idempotencyKey,
    };
    if (record.deleted) {
      const deletion = { idempotencyKey: record.idempotencyKey, sourceUpdatedAt: record.sourceUpdatedAt };
      switch (record.kind) {
        case 'steps':
        case 'heart_rate':
        case 'resting_heart_rate':
          return this.samples.deleteSample(userId, deletion);
        case 'sleep_session':
          return this.sleep.deleteSession(userId, deletion);
        case 'exercise_session':
          return this.activities.deleteSession(userId, deletion);
      }
    }
    switch (record.kind) {
      case 'steps':
        return this.samples.importSample(userId, {
          ...identity,
          metric: 'steps',
          start: record.start,
          end: record.end,
          value: { status: 'present', value: record.count },
          dataOrigins: record.dataOrigins,
        });
      case 'heart_rate':
        return this.samples.importSample(userId, {
          ...identity,
          metric: 'heart_rate',
          start: record.start,
          end: record.end,
          value: {
            status: 'present',
            value: record.avgBpm,
            minValue: record.minBpm,
            maxValue: record.maxBpm,
            sampleCount: record.sampleCount,
          },
          dataOrigins: record.dataOrigins,
        });
      case 'resting_heart_rate':
        return this.samples.importSample(userId, {
          ...identity,
          metric: 'resting_heart_rate',
          start: record.at,
          end: record.at,
          value: { status: 'present', value: record.bpm },
          ...(record.sourceRecordId === null ? {} : { sourceRecordId: record.sourceRecordId }),
        });
      case 'sleep_session':
        return this.sleep.importSession(userId, {
          ...identity,
          start: record.start,
          end: record.end,
          stages:
            record.stages.status === 'missing'
              ? record.stages
              : {
                  status: 'present',
                  ...(record.stages.deepMinutes === null ? {} : { deepSleepMinutes: record.stages.deepMinutes }),
                  ...(record.stages.lightMinutes === null ? {} : { lightSleepMinutes: record.stages.lightMinutes }),
                  ...(record.stages.remMinutes === null ? {} : { remSleepMinutes: record.stages.remMinutes }),
                  ...(record.stages.awakeMinutes === null ? {} : { awakeMinutes: record.stages.awakeMinutes }),
                },
          ...(record.sourceRecordId === null ? {} : { sourceRecordId: record.sourceRecordId }),
        });
      case 'exercise_session':
        return this.activities.importSession(userId, {
          ...identity,
          activityType: record.activityType,
          start: record.start,
          end: record.end,
          sourceRecordId: record.sourceRecordId ?? '',
        });
    }
  }
}

/** Domain errors reject one record; anything else (database down) fails the whole batch, which the phone retries. */
function rejection(idempotencyKey: string | null, error: unknown): HealthImportRecordResult {
  if (error instanceof ValidationError) {
    return { idempotencyKey, outcome: 'rejected', code: error.code, field: error.field };
  }
  if (error instanceof ConsentRequiredError || error instanceof IdempotencyConflictError || error instanceof ForbiddenDataError) {
    return { idempotencyKey, outcome: 'rejected', code: error.code };
  }
  throw error;
}
