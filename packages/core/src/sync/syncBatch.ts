import { ValidationError } from '../errors.js';
import { isUuid } from './syncOperation.js';

/**
 * Operation kinds accepted by `POST /v1/sync/batch` (decision 0021). Each is
 * applied by the same service as its single endpoint. Health Connect records
 * and usage buckets have their own batch endpoints.
 */
export const SYNC_BATCH_KINDS = ['consent_decision', 'check_in', 'life_event'] as const;
export type SyncBatchKind = (typeof SYNC_BATCH_KINDS)[number];

/**
 * - `applied`: stored or changed.
 * - `replayed`: already stored, or superseded by a newer version; nothing changed.
 * - `rejected`: refused for good, with an error code; retrying the same payload cannot succeed.
 * - `failed`: an unexpected server error for this operation; the client retries it later.
 */
export const SYNC_BATCH_OUTCOMES = ['applied', 'replayed', 'rejected', 'failed'] as const;
export type SyncBatchOutcome = (typeof SYNC_BATCH_OUTCOMES)[number];

export const SYNC_BATCH_LIMITS = {
  maxOperations: 100,
  /** The API's request size limit, checked after a gzip body is inflated. */
  maxRequestBytes: 100 * 1024,
} as const;

/**
 * One operation of a batch. `operationId` is the outbox operation ID: the
 * record ID of a check-in or lifestyle event, the decision ID of a consent
 * decision.
 */
export interface SyncBatchOperation {
  readonly operationId: string;
  readonly kind: SyncBatchKind;
  readonly payload: Readonly<Record<string, unknown>>;
}

function isPlainObject(value: unknown): value is Record<string, unknown> {
  return typeof value === 'object' && value !== null && !Array.isArray(value);
}

/**
 * Validates one operation's envelope. The payload itself is validated by the
 * service of its kind, so one invalid payload rejects only its operation.
 */
export function parseSyncBatchOperation(value: unknown, index: number): SyncBatchOperation {
  const at = `operations[${index}]`;
  if (!isPlainObject(value)) throw new ValidationError(at, 'Expected an object.');
  const extra = Object.keys(value).filter((key) => key !== 'operationId' && key !== 'kind' && key !== 'payload');
  if (extra.length > 0) throw new ValidationError(`${at}.${extra[0]}`, 'Unknown property.');
  if (!isUuid(value['operationId'])) throw new ValidationError(`${at}.operationId`, 'Expected a UUID.');
  const kind = value['kind'];
  if (typeof kind !== 'string' || !(SYNC_BATCH_KINDS as readonly string[]).includes(kind)) {
    throw new ValidationError(`${at}.kind`, `Expected one of ${SYNC_BATCH_KINDS.join(', ')}.`);
  }
  const payload = value['payload'];
  if (!isPlainObject(payload)) throw new ValidationError(`${at}.payload`, 'Expected an object.');
  if (kind === 'consent_decision' && payload['id'] !== value['operationId']) {
    throw new ValidationError(`${at}.payload.id`, 'Must equal operationId.');
  }
  return { operationId: value['operationId'], kind: kind as SyncBatchKind, payload };
}

/** Validates the whole envelope: 1 to 100 operations with unique operation IDs. */
export function parseSyncBatchRequest(value: unknown): readonly SyncBatchOperation[] {
  if (!isPlainObject(value)) throw new ValidationError('body', 'Expected an object.');
  const extra = Object.keys(value).filter((key) => key !== 'operations');
  if (extra.length > 0) throw new ValidationError(extra[0]!, 'Unknown property.');
  const operations = value['operations'];
  if (!Array.isArray(operations) || operations.length === 0) {
    throw new ValidationError('operations', 'Expected a non-empty array.');
  }
  if (operations.length > SYNC_BATCH_LIMITS.maxOperations) {
    throw new ValidationError('operations', `At most ${SYNC_BATCH_LIMITS.maxOperations} operations.`);
  }
  const parsed = operations.map((operation, index) => parseSyncBatchOperation(operation, index));
  const seen = new Set<string>();
  for (const [index, operation] of parsed.entries()) {
    if (seen.has(operation.operationId)) {
      throw new ValidationError(`operations[${index}].operationId`, 'Each operation ID may appear once per batch.');
    }
    seen.add(operation.operationId);
  }
  return parsed;
}
