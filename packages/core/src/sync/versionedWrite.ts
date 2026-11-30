import { IdempotencyConflictError } from '../errors.js';

/**
 * Whole-record writes with a version per saved change (decisions 0016 and
 * 0017): the phone sends the full record each time, 1 when created plus one
 * per change.
 */
export type VersionedWriteOutcome = 'created' | 'updated' | 'unchanged' | 'superseded';

/**
 * Decides what a received version does to the stored record. Versions can
 * arrive in any order and any number of times: the highest one wins, and a
 * repeated version must have the same content.
 */
export function resolveVersionedWrite<T extends { readonly version: number }>(
  recordId: string,
  stored: T | null,
  incoming: T,
  sameContent: (stored: T, incoming: T) => boolean,
): VersionedWriteOutcome {
  if (stored === null) return 'created';
  if (incoming.version < stored.version) return 'superseded';
  if (incoming.version === stored.version) {
    if (sameContent(stored, incoming)) return 'unchanged';
    throw new IdempotencyConflictError(`${recordId}@${incoming.version}`);
  }
  return 'updated';
}
