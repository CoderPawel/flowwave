import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { describe, it } from 'node:test';
import {
  HEALTH_ACTIVITY_TYPES,
  HEALTH_CONNECT_AGGREGATE_SOURCE_KEY,
  HEALTH_IMPORT_LIMITS,
  HEALTH_IMPORT_RECORD_KINDS,
  ValidationError,
  parseHealthImportRecord,
  parseHealthImportSources,
  selectDailyValues,
  selectSessions,
  type DailyValueCandidate,
  type SessionCandidate,
} from '../src/index.js';

type Body = Record<string, unknown>;

interface ParseCase {
  readonly name: string;
  readonly base: string;
  readonly patch?: Body;
  readonly remove?: string[];
  readonly valid: boolean;
  readonly field?: string;
}

interface HealthImportVectors {
  readonly constants: {
    readonly kinds: string[];
    readonly activityTypes: string[];
    readonly aggregateSourceKey: string;
    readonly maxRecords: number;
    readonly stepsPerHourMax: number;
    readonly heartRate: [number, number];
    readonly sessionMaxMinutes: number;
    readonly bucketMinutes: Record<string, number>;
    readonly maxClockSkewSeconds: number;
  };
  readonly now: string;
  readonly sources: Body[];
  readonly base: Record<string, Body>;
  readonly parse: ParseCase[];
  readonly sourceCases: { name: string; sources: Body[]; valid: boolean; field?: string }[];
  readonly selectSessions: { name: string; sessions: SessionCandidate[]; expected: string[] }[];
  readonly selectDailyValues: { name: string; values: DailyValueCandidate[]; expected: string[] }[];
}

// Compiled tests run from dist/test; the vectors stay next to the sources.
const vectors = JSON.parse(
  readFileSync(new URL('../../test-vectors/health-import.json', import.meta.url), 'utf8'),
) as HealthImportVectors;

function bodyFor(testCase: ParseCase): Body {
  const body: Body = { ...vectors.base[testCase.base], ...testCase.patch };
  for (const key of testCase.remove ?? []) delete body[key];
  return body;
}

describe('health import vectors', () => {
  it('match the constants in code', () => {
    const c = vectors.constants;
    assert.deepEqual(c.kinds, [...HEALTH_IMPORT_RECORD_KINDS]);
    assert.deepEqual(c.activityTypes, [...HEALTH_ACTIVITY_TYPES]);
    assert.equal(c.aggregateSourceKey, HEALTH_CONNECT_AGGREGATE_SOURCE_KEY);
    assert.equal(c.maxRecords, HEALTH_IMPORT_LIMITS.maxRecords);
    assert.equal(c.stepsPerHourMax, HEALTH_IMPORT_LIMITS.stepsPerHourMax);
    assert.deepEqual(c.heartRate, [HEALTH_IMPORT_LIMITS.heartRateMin, HEALTH_IMPORT_LIMITS.heartRateMax]);
    assert.equal(c.sessionMaxMinutes, HEALTH_IMPORT_LIMITS.sessionMaxMinutes);
    assert.deepEqual(c.bucketMinutes, HEALTH_IMPORT_LIMITS.bucketMinutes);
    assert.equal(c.maxClockSkewSeconds, HEALTH_IMPORT_LIMITS.maxClockSkewSeconds);
  });

  const sourceKeys = new Set(parseHealthImportSources(vectors.sources).map((s) => s.sourceKey));
  const now = new Date(vectors.now);

  for (const testCase of vectors.parse) {
    it(`record: ${testCase.name}`, () => {
      const body = bodyFor(testCase);
      if (testCase.valid) {
        const record = parseHealthImportRecord(body, sourceKeys, now);
        assert.equal(record.kind, body['kind']);
        assert.equal(record.idempotencyKey, body['idempotencyKey']);
        assert.equal(record.deleted, body['deleted']);
        return;
      }
      assert.throws(
        () => parseHealthImportRecord(body, sourceKeys, now),
        (error: unknown) => error instanceof ValidationError && error.field === testCase.field,
      );
    });
  }

  for (const testCase of vectors.sourceCases) {
    it(`sources: ${testCase.name}`, () => {
      if (testCase.valid) {
        assert.equal(parseHealthImportSources(testCase.sources).length, testCase.sources.length);
        return;
      }
      assert.throws(
        () => parseHealthImportSources(testCase.sources),
        (error: unknown) => error instanceof ValidationError && error.field === testCase.field,
      );
    });
  }

  for (const testCase of vectors.selectSessions) {
    it(`selectSessions: ${testCase.name}`, () => {
      assert.deepEqual(
        selectSessions(testCase.sessions).map((s) => s.id),
        testCase.expected,
      );
      assert.deepEqual(
        selectSessions([...testCase.sessions].reverse()).map((s) => s.id),
        testCase.expected,
        'the input order does not matter',
      );
    });
  }

  for (const testCase of vectors.selectDailyValues) {
    it(`selectDailyValues: ${testCase.name}`, () => {
      assert.deepEqual(
        selectDailyValues(testCase.values).map((v) => v.id),
        testCase.expected,
      );
      assert.deepEqual(
        selectDailyValues([...testCase.values].reverse()).map((v) => v.id),
        testCase.expected,
      );
    });
  }
});

describe('parseHealthImportRecord', () => {
  const sourceKeys = new Set([HEALTH_CONNECT_AGGREGATE_SOURCE_KEY, 'health_connect:com.xiaomi.wearable']);
  const now = new Date(vectors.now);

  it('sorts and de-duplicates data origins', () => {
    const record = parseHealthImportRecord(
      { ...vectors.base['steps'], dataOrigins: ['com.b', 'com.a', 'com.b'] },
      sourceKeys,
      now,
    );
    assert.ok(record.kind === 'steps' && !record.deleted);
    assert.deepEqual(record.dataOrigins, ['com.a', 'com.b']);
  });

  it('keeps missing sleep stages as missing, never zero', () => {
    const record = parseHealthImportRecord(
      { ...vectors.base['sleep_session'], stages: { status: 'present', deepMinutes: 60 } },
      sourceKeys,
      now,
    );
    assert.ok(record.kind === 'sleep_session' && !record.deleted);
    assert.deepEqual(record.stages, {
      status: 'present',
      deepMinutes: 60,
      lightMinutes: null,
      remMinutes: null,
      awakeMinutes: null,
    });
  });
});
