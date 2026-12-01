import { Inject, Injectable } from '@nestjs/common';
import {
  assertNoForbiddenFields,
  ConsentRequiredError,
  ForbiddenDataError,
  IdempotencyConflictError,
  parseDeviceUsageBucket,
  ValidationError,
} from '@flowwave/core';
import { CLOCK, type Clock } from '../common/clock.js';
import { DeviceUsageBucketRepository } from '../importedRecords/deviceUsageBucketRepository.js';
import { requireUuid } from '../importedRecords/ownership.js';
import type { DeviceUsageBatchRequest, DeviceUsageBatchResponse, DeviceUsageBucketResult } from './deviceUsageDtos.js';

/**
 * Stores device usage buckets uploaded by the phone (decision 0019). The
 * device is the one the access token belongs to, and the import key is built
 * here from the device and the bucket start, so the phone never chooses which
 * device a bucket is stored for. Buckets are independent: a batch interrupted
 * half way is completed by sending it again.
 */
@Injectable()
export class DeviceUsageService {
  constructor(
    private readonly buckets: DeviceUsageBucketRepository,
    @Inject(CLOCK) private readonly clock: Clock,
  ) {}

  async importBatch(userId: string, deviceId: string, body: DeviceUsageBatchRequest): Promise<DeviceUsageBatchResponse> {
    requireUuid('userId', userId);
    requireUuid('deviceId', deviceId);
    assertNoForbiddenFields(body);
    const now = this.clock.now();

    const results: DeviceUsageBucketResult[] = [];
    for (const raw of body.buckets) {
      const start = raw['bucketStart'];
      const utc =
        typeof start === 'object' && start !== null && typeof (start as Record<string, unknown>)['utc'] === 'string'
          ? ((start as Record<string, unknown>)['utc'] as string)
          : null;
      try {
        const bucket = parseDeviceUsageBucket(raw, now);
        const result = await this.buckets.importBucket(userId, {
          deviceId,
          bucketStart: bucket.bucketStart,
          metrics: bucket.measurement,
          sourceUpdatedAt: bucket.computedAt,
          idempotencyKey: deviceUsageIdempotencyKey(deviceId, bucket.bucketStart.utc),
        });
        results.push({ bucketStart: bucket.bucketStart.utc, outcome: result.outcome === 'deleted' ? 'updated' : result.outcome });
      } catch (error) {
        results.push(rejection(utc, error));
      }
    }
    return { results };
  }
}

export function deviceUsageIdempotencyKey(deviceId: string, bucketStartUtc: string): string {
  return `device_usage:${deviceId}:${bucketStartUtc}`;
}

/** Domain errors reject one bucket; anything else (database down) fails the whole batch, which the phone retries. */
function rejection(bucketStart: string | null, error: unknown): DeviceUsageBucketResult {
  if (error instanceof ValidationError) {
    return { bucketStart, outcome: 'rejected', code: error.code, field: error.field };
  }
  if (error instanceof ConsentRequiredError || error instanceof IdempotencyConflictError || error instanceof ForbiddenDataError) {
    return { bucketStart, outcome: 'rejected', code: error.code };
  }
  throw error;
}
