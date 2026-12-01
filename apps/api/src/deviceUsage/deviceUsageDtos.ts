import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { ArrayMaxSize, ArrayMinSize, IsArray, IsObject } from 'class-validator';
import { DEVICE_USAGE_CATEGORIES, DEVICE_USAGE_LIMITS, DEVICE_USAGE_MISSING_REASONS } from '@flowwave/core';

export const DEVICE_USAGE_RESULT_OUTCOMES = ['inserted', 'unchanged', 'updated', 'stale', 'rejected'] as const;
export type DeviceUsageResultOutcome = (typeof DEVICE_USAGE_RESULT_OUTCOMES)[number];

const BUCKET_DESCRIPTION = [
  'Every bucket has bucketStart (a zoned timestamp {utc, timeZone, utcOffsetMinutes} on a :00 or :30 UTC boundary, ended by now), computedAt (UTC) and status.',
  `status "present": screenOnSeconds (0–${DEVICE_USAGE_LIMITS.bucketSeconds}), unlockCount, appSwitchCount and categorySeconds with exactly these keys: ${DEVICE_USAGE_CATEGORIES.join(', ')}; category seconds together are at most screenOnSeconds.`,
  `status "missing": reason (${DEVICE_USAGE_MISSING_REASONS.join(', ')}) and nothing else.`,
  'Any other field is rejected. App package names and app names are never accepted.',
].join(' ');

export class DeviceUsageBatchRequest {
  @ApiProperty({
    type: 'array',
    items: { type: 'object', additionalProperties: true },
    minItems: 1,
    maxItems: DEVICE_USAGE_LIMITS.maxBuckets,
    description: BUCKET_DESCRIPTION,
  })
  @IsArray()
  @ArrayMinSize(1)
  @ArrayMaxSize(DEVICE_USAGE_LIMITS.maxBuckets)
  @IsObject({ each: true })
  readonly buckets!: Record<string, unknown>[];
}

export class DeviceUsageBucketResult {
  @ApiProperty({ type: String, nullable: true, description: 'The bucket start (UTC) as sent; null when it was unreadable.' })
  readonly bucketStart!: string | null;

  @ApiProperty({
    enum: DEVICE_USAGE_RESULT_OUTCOMES,
    description:
      'inserted: new. unchanged: already stored. updated: a later computation replaced the stored one. stale: a later computation is already stored. rejected: not stored; see code.',
  })
  readonly outcome!: DeviceUsageResultOutcome;

  @ApiPropertyOptional({
    enum: ['validation_failed', 'consent_required', 'idempotency_conflict', 'forbidden_data'],
    description: 'Why a bucket was rejected. Rejected buckets are not retried by the app.',
  })
  readonly code?: string;

  @ApiPropertyOptional({ description: 'The invalid field, for validation_failed.' })
  readonly field?: string;
}

export class DeviceUsageBatchResponse {
  @ApiProperty({ type: [DeviceUsageBucketResult], description: 'One result per bucket, in request order.' })
  readonly results!: DeviceUsageBucketResult[];
}
