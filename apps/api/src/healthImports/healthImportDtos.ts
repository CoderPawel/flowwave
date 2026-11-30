import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { Type } from 'class-transformer';
import { ArrayMaxSize, ArrayMinSize, IsArray, IsObject, IsOptional, IsString, MaxLength, ValidateNested } from 'class-validator';
import { HEALTH_ACTIVITY_TYPES, HEALTH_CONNECT_AGGREGATE_SOURCE_KEY, HEALTH_IMPORT_LIMITS, HEALTH_IMPORT_RECORD_KINDS } from '@flowwave/core';

export const HEALTH_IMPORT_RESULT_OUTCOMES = ['inserted', 'unchanged', 'updated', 'stale', 'deleted', 'rejected'] as const;
export type HealthImportResultOutcome = (typeof HEALTH_IMPORT_RESULT_OUTCOMES)[number];

export class HealthImportSourceDto {
  @ApiProperty({
    maxLength: HEALTH_IMPORT_LIMITS.maxKeyLength,
    description: `"${HEALTH_CONNECT_AGGREGATE_SOURCE_KEY}" for buckets Health Connect aggregated, or "health_connect:<package>" for the app that wrote a record.`,
  })
  @IsString()
  @MaxLength(HEALTH_IMPORT_LIMITS.maxKeyLength)
  readonly sourceKey!: string;

  @ApiPropertyOptional({
    type: String,
    nullable: true,
    maxLength: HEALTH_IMPORT_LIMITS.maxPackageLength,
    description: 'Package of the app that wrote the data into Health Connect; null for the aggregate source.',
  })
  @IsOptional()
  @IsString()
  @MaxLength(HEALTH_IMPORT_LIMITS.maxPackageLength)
  readonly providerPackage?: string | null;
}

const RECORD_DESCRIPTION = [
  `One of: ${HEALTH_IMPORT_RECORD_KINDS.join(', ')}.`,
  'Every record has kind, sourceKey, idempotencyKey, sourceUpdatedAt (UTC) and deleted; records from one app also have sourceRecordId (the Health Connect record ID).',
  'A deletion (deleted=true) needs nothing else.',
  'steps: start, end (one whole UTC hour), count, dataOrigins.',
  'heart_rate: start, end (5 minutes on a 5-minute UTC boundary), minBpm, avgBpm, maxBpm, sampleCount, dataOrigins.',
  'resting_heart_rate: at, bpm.',
  'sleep_session: start, end, stages ({status: "present", deepMinutes, lightMinutes, remMinutes, awakeMinutes} with omitted stages null, or {status: "missing", reason}).',
  `exercise_session: start, end, activityType (${HEALTH_ACTIVITY_TYPES.join(', ')}).`,
  'Times are zoned timestamps {utc, timeZone, utcOffsetMinutes}. Missing values are left out, never sent as zero.',
].join(' ');

export class HealthImportBatchRequest {
  @ApiProperty({ type: [HealthImportSourceDto], maxItems: HEALTH_IMPORT_LIMITS.maxSources })
  @IsArray()
  @ArrayMaxSize(HEALTH_IMPORT_LIMITS.maxSources)
  @ValidateNested({ each: true })
  @Type(() => HealthImportSourceDto)
  readonly sources!: HealthImportSourceDto[];

  @ApiProperty({
    type: 'array',
    items: { type: 'object', additionalProperties: true },
    minItems: 1,
    maxItems: HEALTH_IMPORT_LIMITS.maxRecords,
    description: RECORD_DESCRIPTION,
  })
  @IsArray()
  @ArrayMinSize(1)
  @ArrayMaxSize(HEALTH_IMPORT_LIMITS.maxRecords)
  @IsObject({ each: true })
  readonly records!: Record<string, unknown>[];
}

export class HealthImportRecordResult {
  @ApiProperty({ type: String, nullable: true, description: 'The record’s idempotency key; null when the record had none.' })
  readonly idempotencyKey!: string | null;

  @ApiProperty({
    enum: HEALTH_IMPORT_RESULT_OUTCOMES,
    description:
      'inserted: new. unchanged: already stored, or a deletion found nothing to delete. updated: a newer version replaced the stored one. stale: a newer version is already stored. deleted: now a tombstone. rejected: not stored; see code.',
  })
  readonly outcome!: HealthImportResultOutcome;

  @ApiPropertyOptional({
    enum: ['validation_failed', 'consent_required', 'idempotency_conflict', 'forbidden_data'],
    description: 'Why a record was rejected. Rejected records are not retried by the app.',
  })
  readonly code?: string;

  @ApiPropertyOptional({ description: 'The invalid field, for validation_failed.' })
  readonly field?: string;
}

export class HealthImportBatchResponse {
  @ApiProperty({ type: [HealthImportRecordResult], description: 'One result per record, in request order.' })
  readonly results!: HealthImportRecordResult[];
}
