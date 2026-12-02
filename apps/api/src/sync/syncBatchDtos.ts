import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { ArrayMaxSize, ArrayMinSize, IsArray, IsObject } from 'class-validator';
import { SYNC_BATCH_KINDS, SYNC_BATCH_LIMITS, SYNC_BATCH_OUTCOMES, type SyncBatchOutcome } from '@flowwave/core';

const OPERATION_DESCRIPTION = [
  `Each operation is {operationId, kind, payload}. kind is one of ${SYNC_BATCH_KINDS.join(', ')}.`,
  'operationId is the record ID of a check-in or lifestyle event (the {id} of its PUT endpoint) or the decision ID of a consent decision (equal to payload.id).',
  'payload is the request body of the single endpoint: PUT /v1/check-ins/{id}, PUT /v1/life-events/{id} or POST /v1/consents.',
  'Each operation ID may appear once per batch. Operations are applied in order.',
].join(' ');

export class SyncBatchRequest {
  @ApiProperty({
    type: 'array',
    items: { type: 'object', additionalProperties: true },
    minItems: 1,
    maxItems: SYNC_BATCH_LIMITS.maxOperations,
    description: OPERATION_DESCRIPTION,
  })
  @IsArray()
  @ArrayMinSize(1)
  @ArrayMaxSize(SYNC_BATCH_LIMITS.maxOperations)
  @IsObject({ each: true })
  readonly operations!: Record<string, unknown>[];
}

export class SyncBatchOperationResult {
  @ApiProperty({ format: 'uuid' })
  readonly operationId!: string;

  @ApiProperty({
    enum: SYNC_BATCH_OUTCOMES,
    description:
      'applied: stored or changed. replayed: already stored or superseded by a newer version; nothing changed. rejected: refused for good, see code; sending the same payload again cannot succeed. failed: unexpected server error for this operation; send it again later.',
  })
  readonly outcome!: SyncBatchOutcome;

  @ApiPropertyOptional({
    enum: ['validation_failed', 'consent_required', 'forbidden_data', 'idempotency_conflict', 'conflict', 'not_found'],
    description: 'Why an operation was rejected.',
  })
  readonly code?: string;

  @ApiPropertyOptional({ description: 'The invalid or conflicting field, for validation_failed and conflict.' })
  readonly field?: string;
}

export class SyncBatchResponse {
  @ApiProperty({ type: [SyncBatchOperationResult], description: 'One result per operation, in request order.' })
  readonly results!: SyncBatchOperationResult[];
}
