import { Injectable, Logger } from '@nestjs/common';
import { plainToInstance } from 'class-transformer';
import { validateSync, type ValidationError as ClassValidationError } from 'class-validator';
import {
  assertNoForbiddenFields,
  AuthenticationError,
  ConflictError,
  FlowWaveError,
  parseSyncBatchRequest,
  RateLimitedError,
  ValidationError,
  type SyncBatchOperation,
} from '@flowwave/core';
import { CheckInService } from '../checkIns/checkInService.js';
import { RecordConsentRequest } from '../consent/consentDtos.js';
import { ConsentService } from '../consent/consentService.js';
import { requireUuid } from '../importedRecords/ownership.js';
import { LifeEventService } from '../lifeEvents/lifeEventService.js';
import type { SyncBatchOperationResult, SyncBatchRequest, SyncBatchResponse } from './syncBatchDtos.js';

/**
 * Applies a batch of queued phone operations (decision 0021). Each operation
 * goes through the service and validation of its single endpoint, in its own
 * transaction, so the idempotency of those endpoints applies unchanged and a
 * batch interrupted half way is completed by sending it again.
 */
@Injectable()
export class SyncBatchService {
  private readonly logger = new Logger(SyncBatchService.name);

  constructor(
    private readonly consents: ConsentService,
    private readonly checkIns: CheckInService,
    private readonly lifeEvents: LifeEventService,
  ) {}

  async apply(userId: string, body: SyncBatchRequest): Promise<SyncBatchResponse> {
    requireUuid('userId', userId);
    const operations = parseSyncBatchRequest({ operations: body.operations });
    const results: SyncBatchOperationResult[] = [];
    for (const operation of operations) {
      results.push(await this.applyOne(userId, operation));
    }
    return { results };
  }

  private async applyOne(userId: string, operation: SyncBatchOperation): Promise<SyncBatchOperationResult> {
    const { operationId } = operation;
    try {
      assertNoForbiddenFields(operation.payload);
      switch (operation.kind) {
        case 'check_in': {
          const result = await this.checkIns.save(userId, operationId, operation.payload);
          return { operationId, outcome: versionedOutcome(result.outcome) };
        }
        case 'life_event': {
          const result = await this.lifeEvents.save(userId, operationId, operation.payload);
          return { operationId, outcome: versionedOutcome(result.outcome) };
        }
        case 'consent_decision': {
          const recorded = await this.consents.record(userId, consentInput(operation.payload));
          return { operationId, outcome: recorded.replayed ? 'replayed' : 'applied' };
        }
      }
    } catch (error) {
      return this.failure(operationId, operation.kind, error);
    }
  }

  private failure(operationId: string, kind: string, error: unknown): SyncBatchOperationResult {
    if (error instanceof FlowWaveError && !(error instanceof AuthenticationError) && !(error instanceof RateLimitedError)) {
      const field = error instanceof ValidationError || error instanceof ConflictError ? error.field : undefined;
      return field === undefined
        ? { operationId, outcome: 'rejected', code: error.code }
        : { operationId, outcome: 'rejected', code: error.code, field };
    }
    // Only the kind and the error class: messages of database errors can contain values.
    this.logger.error(`Sync batch operation of kind ${kind} failed with ${errorName(error)}`);
    return { operationId, outcome: 'failed' };
  }
}

function versionedOutcome(outcome: 'created' | 'updated' | 'unchanged' | 'superseded'): 'applied' | 'replayed' {
  return outcome === 'created' || outcome === 'updated' ? 'applied' : 'replayed';
}

function errorName(error: unknown): string {
  return error instanceof Error ? error.constructor.name : typeof error;
}

/** The same validation as `POST /v1/consents`, which the global ValidationPipe applies there. */
function consentInput(payload: Readonly<Record<string, unknown>>): RecordConsentRequest {
  const request = plainToInstance(RecordConsentRequest, payload);
  const errors = validateSync(request, { whitelist: true, forbidNonWhitelisted: true });
  const first = errors[0];
  if (first !== undefined) throw new ValidationError(fieldPath(first), 'Invalid value.');
  return request;
}

function fieldPath(error: ClassValidationError, parent = ''): string {
  const path = parent === '' ? error.property : `${parent}.${error.property}`;
  const child = error.children?.[0];
  return child === undefined ? path : fieldPath(child, path);
}
