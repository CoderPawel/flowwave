import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { describe, it } from 'node:test';
import {
  DEVICE_USAGE_CATEGORIES,
  DEVICE_USAGE_LIMITS,
  DEVICE_USAGE_MISSING_REASONS,
  ForbiddenDataError,
  parseDeviceUsageBucket,
  ValidationError,
} from '../src/index.js';

type Body = Record<string, unknown>;

interface ParseCase {
  readonly name: string;
  readonly base: string;
  readonly valid: boolean;
  readonly patch?: Body;
  readonly remove?: string[];
  readonly field?: string;
  readonly error?: string;
}

interface DeviceUsageVectors {
  readonly constants: {
    readonly categories: string[];
    readonly missingReasons: string[];
    readonly maxBuckets: number;
    readonly bucketMinutes: number;
    readonly maxCountPerBucket: number;
    readonly maxClockSkewSeconds: number;
  };
  readonly now: string;
  readonly base: Record<string, Body>;
  readonly parse: ParseCase[];
}

// Compiled tests run from dist/test; the vectors stay next to the sources.
const vectors = JSON.parse(
  readFileSync(new URL('../../test-vectors/device-usage.json', import.meta.url), 'utf8'),
) as DeviceUsageVectors;

function bodyFor(testCase: ParseCase): Body {
  const body: Body = { ...vectors.base[testCase.base], ...testCase.patch };
  for (const key of testCase.remove ?? []) delete body[key];
  return body;
}

describe('device usage vectors', () => {
  it('match the constants in code', () => {
    const c = vectors.constants;
    assert.deepEqual(c.categories, [...DEVICE_USAGE_CATEGORIES]);
    assert.deepEqual(c.missingReasons, [...DEVICE_USAGE_MISSING_REASONS]);
    assert.equal(c.maxBuckets, DEVICE_USAGE_LIMITS.maxBuckets);
    assert.equal(c.bucketMinutes, DEVICE_USAGE_LIMITS.bucketMinutes);
    assert.equal(c.maxCountPerBucket, DEVICE_USAGE_LIMITS.maxCountPerBucket);
    assert.equal(c.maxClockSkewSeconds, DEVICE_USAGE_LIMITS.maxClockSkewSeconds);
  });

  const now = new Date(vectors.now);

  for (const testCase of vectors.parse) {
    it(testCase.name, () => {
      const body = bodyFor(testCase);
      if (testCase.valid) {
        const bucket = parseDeviceUsageBucket(body, now);
        assert.equal(bucket.bucketStart.utc, (body['bucketStart'] as Body)['utc']);
        assert.equal(bucket.measurement.status, body['status']);
        return;
      }
      assert.throws(
        () => parseDeviceUsageBucket(body, now),
        (error: unknown) =>
          testCase.error === undefined
            ? error instanceof ValidationError && error.field === testCase.field
            : error instanceof ForbiddenDataError && error.code === testCase.error,
      );
    });
  }

  it('never echoes unknown keys, which could be app names', () => {
    const body = { ...vectors.base['present'], categorySeconds: { ...(vectors.base['present']!['categorySeconds'] as Body), 'com.example.chat': 1 } };
    assert.throws(
      () => parseDeviceUsageBucket(body, now),
      (error: unknown) => error instanceof ValidationError && !error.message.includes('com.example'),
    );
  });
});
