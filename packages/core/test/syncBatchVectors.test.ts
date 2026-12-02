import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { describe, it } from 'node:test';
import {
  parseSyncBatchRequest,
  SYNC_BATCH_KINDS,
  SYNC_BATCH_LIMITS,
  SYNC_BATCH_OUTCOMES,
  ValidationError,
} from '../src/index.js';

type Operation = Record<string, unknown>;

interface BatchCase {
  readonly name: string;
  readonly valid: boolean;
  readonly operations?: Operation[];
  readonly operationsCount?: number;
  readonly patch?: Operation;
  readonly field?: string;
}

interface SyncBatchVectors {
  readonly constants: {
    readonly kinds: string[];
    readonly outcomes: string[];
    readonly maxOperations: number;
    readonly maxRequestBytes: number;
  };
  readonly base: { readonly operations: Operation[] };
  readonly cases: BatchCase[];
}

// Compiled tests run from dist/test; the vectors stay next to the sources.
const vectors = JSON.parse(
  readFileSync(new URL('../../test-vectors/sync-batch.json', import.meta.url), 'utf8'),
) as SyncBatchVectors;

function operationsFor(testCase: BatchCase): Operation[] {
  if (testCase.operationsCount !== undefined) {
    return Array.from({ length: testCase.operationsCount }, (_, index) => ({
      operationId: `00000000-0000-4000-8000-${index.toString().padStart(12, '0')}`,
      kind: 'check_in',
      payload: {},
    }));
  }
  const operations = (testCase.operations ?? vectors.base.operations).map((operation) => ({ ...operation }));
  if (testCase.patch !== undefined && operations.length > 0) operations[0] = { ...operations[0], ...testCase.patch };
  return operations;
}

describe('sync batch vectors', () => {
  it('match the constants in code', () => {
    const c = vectors.constants;
    assert.deepEqual(c.kinds, [...SYNC_BATCH_KINDS]);
    assert.deepEqual(c.outcomes, [...SYNC_BATCH_OUTCOMES]);
    assert.equal(c.maxOperations, SYNC_BATCH_LIMITS.maxOperations);
    assert.equal(c.maxRequestBytes, SYNC_BATCH_LIMITS.maxRequestBytes);
  });

  for (const testCase of vectors.cases) {
    it(testCase.name, () => {
      const body = { operations: operationsFor(testCase) };
      if (testCase.valid) {
        assert.equal(parseSyncBatchRequest(body).length, body.operations.length);
        return;
      }
      assert.throws(
        () => parseSyncBatchRequest(body),
        (error: unknown) => error instanceof ValidationError && error.field === testCase.field,
      );
    });
  }

  it('refuses properties beside operations', () => {
    assert.throws(
      () => parseSyncBatchRequest({ ...vectors.base, deviceId: 'x' }),
      (error: unknown) => error instanceof ValidationError && error.field === 'deviceId',
    );
  });
});
