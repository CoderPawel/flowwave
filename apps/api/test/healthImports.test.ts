import assert from 'node:assert/strict';
import { randomUUID } from 'node:crypto';
import { after, before, describe, it } from 'node:test';
import type { INestApplication } from '@nestjs/common';
import { createZonedTimestamp, CURRENT_CONSENT_POLICY_VERSIONS } from '@flowwave/core';
import { CLOCK } from '../src/common/clock.js';
import { PrismaService } from '../src/prisma/prismaService.js';
import { apiClient, FakeClock } from './support/apiClient.js';
import { startTestApp, TEST_CONFIG } from './support/testApp.js';

const databaseUrl = process.env['FLOWWAVE_TEST_DATABASE_URL'];
const NOW = new Date('2026-11-30T10:00:00.000Z');
const ZONE = 'Europe/Warsaw';
const AGG = 'health_connect:aggregate';
const MI_PACKAGE = 'com.xiaomi.wearable';
const MI = `health_connect:${MI_PACKAGE}`;
const ALL_SCOPES = ['exercise_sessions', 'heart_rate', 'resting_heart_rate', 'sleep_duration', 'steps'];

interface Result {
  idempotencyKey: string | null;
  outcome: string;
  code?: string;
  field?: string;
}

interface BatchBody {
  results: Result[];
  error?: string;
  field?: string;
}

const zoned = (iso: string, zone = ZONE) => createZonedTimestamp(iso, zone);
const sources = [
  { sourceKey: AGG, providerPackage: null },
  { sourceKey: MI, providerPackage: MI_PACKAGE },
];

function steps(overrides: Record<string, unknown> = {}) {
  return {
    kind: 'steps',
    sourceKey: AGG,
    idempotencyKey: 'hc:steps:2026-11-30T08:00:00.000Z',
    sourceUpdatedAt: '2026-11-30T09:05:00.000Z',
    deleted: false,
    start: zoned('2026-11-30T08:00:00.000Z'),
    end: zoned('2026-11-30T09:00:00.000Z'),
    count: 1234,
    dataOrigins: [MI_PACKAGE, 'android'],
    ...overrides,
  };
}

function heartRate(overrides: Record<string, unknown> = {}) {
  return {
    kind: 'heart_rate',
    sourceKey: AGG,
    idempotencyKey: 'hc:heart_rate:2026-11-30T08:05:00.000Z',
    sourceUpdatedAt: '2026-11-30T09:05:00.000Z',
    deleted: false,
    start: zoned('2026-11-30T08:05:00.000Z'),
    end: zoned('2026-11-30T08:10:00.000Z'),
    minBpm: 61,
    avgBpm: 66.5,
    maxBpm: 74,
    sampleCount: 5,
    dataOrigins: [MI_PACKAGE],
    ...overrides,
  };
}

function restingHeartRate(overrides: Record<string, unknown> = {}) {
  return {
    kind: 'resting_heart_rate',
    sourceKey: MI,
    idempotencyKey: 'hc:resting_heart_rate:rhr-1',
    sourceRecordId: 'rhr-1',
    sourceUpdatedAt: '2026-11-30T07:00:00.000Z',
    deleted: false,
    at: zoned('2026-11-30T06:30:00.000Z'),
    bpm: 56,
    ...overrides,
  };
}

function sleep(overrides: Record<string, unknown> = {}) {
  return {
    kind: 'sleep_session',
    sourceKey: MI,
    idempotencyKey: 'hc:sleep:night-1',
    sourceRecordId: 'night-1',
    sourceUpdatedAt: '2026-11-30T07:00:00.000Z',
    deleted: false,
    start: zoned('2026-11-29T22:00:00.000Z'),
    end: zoned('2026-11-30T06:00:00.000Z'),
    stages: { status: 'present', deepMinutes: 90, lightMinutes: 250, remMinutes: 100, awakeMinutes: 20 },
    ...overrides,
  };
}

function exercise(overrides: Record<string, unknown> = {}) {
  return {
    kind: 'exercise_session',
    sourceKey: MI,
    idempotencyKey: 'hc:exercise:run-1',
    sourceRecordId: 'run-1',
    sourceUpdatedAt: '2026-11-30T07:50:00.000Z',
    deleted: false,
    start: zoned('2026-11-30T07:00:00.000Z'),
    end: zoned('2026-11-30T07:40:00.000Z'),
    activityType: 'running',
    ...overrides,
  };
}

describe('Health Connect import API against PostgreSQL', { skip: !databaseUrl }, () => {
  const config = { ...TEST_CONFIG, databaseUrl: databaseUrl! };
  const clock = new FakeClock(NOW);
  let app: INestApplication;
  let api: ReturnType<typeof apiClient>;
  let prisma: PrismaService;
  const userIds: string[] = [];
  let minute = 0;

  async function user(scopes: string[] | null = ALL_SCOPES) {
    const { tokens } = await api.register();
    userIds.push(tokens.userId);
    if (scopes !== null) await consent(tokens.accessToken, 'granted', scopes);
    return tokens;
  }

  async function consent(token: string, state: 'granted' | 'revoked', scopes: string[], extra: Record<string, unknown> = {}) {
    minute += 1;
    const response = await api.call('POST', '/v1/consents', {
      token,
      body: {
        id: randomUUID(),
        type: 'health_data',
        sourceId: 'health_connect',
        state,
        scopes,
        policyVersion: CURRENT_CONSENT_POLICY_VERSIONS.health_data,
        decidedAt: createZonedTimestamp(new Date(Date.UTC(2026, 10, 30, 8, minute)), ZONE),
        ...extra,
      },
    });
    assert.equal(response.status, 201);
  }

  function upload(token: string, records: unknown[], batchSources: unknown[] = sources) {
    return api.call<BatchBody>('POST', '/v1/health-imports', { token, body: { sources: batchSources, records } });
  }

  const outcomes = (body: BatchBody) => body.results.map((r) => r.outcome);

  before(async () => {
    const started = await startTestApp(config, [{ provide: CLOCK, useValue: clock }]);
    app = started.app;
    api = apiClient(started.baseUrl);
    prisma = new PrismaService(config);
  });

  after(async () => {
    await prisma.user.deleteMany({ where: { id: { in: userIds } } });
    await prisma.$disconnect();
    await app.close();
  });

  it('stores every kind with its source, origins, time zone and missing values', async () => {
    const { accessToken, userId } = await user();
    const response = await upload(accessToken, [
      steps(),
      heartRate(),
      restingHeartRate(),
      sleep(),
      sleep({
        idempotencyKey: 'hc:sleep:nap-1',
        sourceRecordId: 'nap-1',
        start: zoned('2026-11-29T13:00:00.000Z'),
        end: zoned('2026-11-29T13:40:00.000Z'),
        stages: { status: 'missing', reason: 'source_unavailable' },
      }),
      exercise(),
    ]);
    assert.equal(response.status, 200);
    assert.deepEqual(outcomes(response.body), ['inserted', 'inserted', 'inserted', 'inserted', 'inserted', 'inserted']);
    assert.deepEqual(
      response.body.results.map((r) => r.idempotencyKey),
      ['hc:steps:2026-11-30T08:00:00.000Z', 'hc:heart_rate:2026-11-30T08:05:00.000Z', 'hc:resting_heart_rate:rhr-1', 'hc:sleep:night-1', 'hc:sleep:nap-1', 'hc:exercise:run-1'],
    );

    const stored = await prisma.healthDataSource.findMany({ where: { userId }, orderBy: { sourceKey: 'asc' } });
    assert.deepEqual(
      stored.map((s) => [s.kind, s.sourceKey, s.providerPackage]),
      [
        ['health_connect', AGG, null],
        ['health_connect', MI, MI_PACKAGE],
      ],
    );
    const stepRow = await prisma.healthSample.findFirstOrThrow({ where: { userId, metric: 'steps' } });
    assert.equal(stepRow.value, 1234);
    assert.deepEqual(stepRow.dataOrigins, ['android', MI_PACKAGE], 'origins are sorted');
    assert.equal(stepRow.sourceRecordId, null);
    assert.equal(stepRow.startTimeZone, ZONE);
    assert.equal(stepRow.startUtcOffsetMinutes, 60);
    const hrRow = await prisma.healthSample.findFirstOrThrow({ where: { userId, metric: 'heart_rate' } });
    assert.deepEqual([hrRow.minValue, hrRow.value, hrRow.maxValue, hrRow.sampleCount], [61, 66.5, 74, 5]);
    const rhrRow = await prisma.healthSample.findFirstOrThrow({ where: { userId, metric: 'resting_heart_rate' } });
    assert.equal(rhrRow.startAtUtc.getTime(), rhrRow.endAtUtc.getTime(), 'a single measurement');
    assert.equal(rhrRow.sourceRecordId, 'rhr-1');
    assert.equal(rhrRow.dataSourceId, stored[1]!.id);
    const night = await prisma.sleepSession.findFirstOrThrow({ where: { userId, sourceRecordId: 'night-1' } });
    assert.deepEqual([night.deepSleepMinutes, night.lightSleepMinutes, night.remSleepMinutes, night.awakeMinutes], [90, 250, 100, 20]);
    const nap = await prisma.sleepSession.findFirstOrThrow({ where: { userId, sourceRecordId: 'nap-1' } });
    assert.equal(nap.deepSleepMinutes, null, 'missing stages are not zero');
    assert.equal(nap.stagesMissingReason, 'source_unavailable');
    const run = await prisma.activitySession.findFirstOrThrow({ where: { userId } });
    assert.equal(run.activityType, 'running');
    assert.equal(run.intensity, null);
    assert.equal(run.intensityMissingReason, 'source_unavailable');
  });

  it('answers a repeated batch without changes, applies newer versions and ignores older ones', async () => {
    const { accessToken, userId } = await user();
    assert.deepEqual(outcomes((await upload(accessToken, [steps(), sleep()])).body), ['inserted', 'inserted']);
    assert.deepEqual(outcomes((await upload(accessToken, [steps(), sleep()])).body), ['unchanged', 'unchanged']);

    const newer = await upload(accessToken, [
      steps({ count: 1500, sourceUpdatedAt: '2026-11-30T09:30:00.000Z' }),
      sleep({ end: zoned('2026-11-30T06:30:00.000Z'), sourceUpdatedAt: '2026-11-30T07:30:00.000Z' }),
    ]);
    assert.deepEqual(outcomes(newer.body), ['updated', 'updated']);
    const older = await upload(accessToken, [steps({ count: 900, sourceUpdatedAt: '2026-11-30T09:00:00.000Z' })]);
    assert.deepEqual(outcomes(older.body), ['stale']);
    assert.equal((await prisma.healthSample.findFirstOrThrow({ where: { userId } })).value, 1500);
    assert.equal(await prisma.healthSample.count({ where: { userId } }), 1);
  });

  it('turns deletions into tombstones and brings a record back with a newer version', async () => {
    const { accessToken, userId } = await user();
    await upload(accessToken, [steps(), exercise()]);
    const deletion = (record: Record<string, unknown>, at: string) => ({
      kind: record['kind'],
      sourceKey: record['sourceKey'],
      idempotencyKey: record['idempotencyKey'],
      ...(record['sourceRecordId'] === undefined ? {} : { sourceRecordId: record['sourceRecordId'] }),
      sourceUpdatedAt: at,
      deleted: true,
    });
    const deleted = await upload(accessToken, [
      deletion(steps(), '2026-11-30T09:40:00.000Z'),
      deletion(exercise(), '2026-11-30T09:40:00.000Z'),
      deletion(sleep(), '2026-11-30T09:40:00.000Z'),
    ]);
    assert.deepEqual(outcomes(deleted.body), ['deleted', 'deleted', 'unchanged']);
    assert.ok((await prisma.healthSample.findFirstOrThrow({ where: { userId } })).deletedAtUtc);
    assert.ok((await prisma.activitySession.findFirstOrThrow({ where: { userId } })).deletedAtUtc);

    const again = await upload(accessToken, [deletion(steps(), '2026-11-30T09:40:00.000Z')]);
    assert.deepEqual(outcomes(again.body), ['unchanged']);

    const restored = await upload(accessToken, [steps({ count: 40, sourceUpdatedAt: '2026-11-30T09:50:00.000Z' })]);
    assert.deepEqual(outcomes(restored.body), ['updated']);
    const row = await prisma.healthSample.findFirstOrThrow({ where: { userId } });
    assert.equal(row.deletedAtUtc, null);
    assert.equal(row.value, 40);
  });

  it('rejects single records and stores the rest', async () => {
    const { accessToken, userId } = await user(['steps', 'heart_rate']);
    const response = await upload(accessToken, [
      steps(),
      heartRate({ avgBpm: 300, maxBpm: 300 }),
      sleep(),
      steps({ idempotencyKey: 'hc:steps:2026-11-30T07:00:00.000Z', start: zoned('2026-11-30T07:00:00.000Z'), end: zoned('2026-11-30T08:00:00.000Z'), count: 10 }),
    ]);
    assert.equal(response.status, 200);
    assert.deepEqual(response.body.results, [
      { idempotencyKey: 'hc:steps:2026-11-30T08:00:00.000Z', outcome: 'inserted' },
      { idempotencyKey: 'hc:heart_rate:2026-11-30T08:05:00.000Z', outcome: 'rejected', code: 'validation_failed', field: 'avgBpm' },
      { idempotencyKey: 'hc:sleep:night-1', outcome: 'rejected', code: 'consent_required' },
      { idempotencyKey: 'hc:steps:2026-11-30T07:00:00.000Z', outcome: 'inserted' },
    ]);
    assert.equal(await prisma.healthSample.count({ where: { userId } }), 2);
    assert.equal(await prisma.sleepSession.count({ where: { userId } }), 0);
  });

  it('rejects the same version of a record with different content', async () => {
    const { accessToken } = await user();
    await upload(accessToken, [steps()]);
    const response = await upload(accessToken, [steps({ count: 99 })]);
    assert.deepEqual(response.body.results, [
      { idempotencyKey: 'hc:steps:2026-11-30T08:00:00.000Z', outcome: 'rejected', code: 'idempotency_conflict' },
    ]);
  });

  it('refuses the whole batch without a Health Connect consent', async () => {
    const { accessToken, userId } = await user(null);
    const response = await upload(accessToken, [steps()]);
    assert.equal(response.status, 403);
    assert.equal(response.body.error, 'consent_required');
    assert.equal(await prisma.healthDataSource.count({ where: { userId } }), 0);
  });

  it('deletes imported data with the withdrawal and reconnects the source after a new grant', async () => {
    const { accessToken, userId } = await user();
    await upload(accessToken, [steps(), sleep()]);
    await consent(accessToken, 'revoked', [], { deleteCollectedData: true });
    assert.equal(await prisma.healthSample.count({ where: { userId } }), 0);
    assert.equal(await prisma.sleepSession.count({ where: { userId } }), 0);
    assert.equal((await upload(accessToken, [steps()])).status, 403, 'nothing is stored after the withdrawal');

    await consent(accessToken, 'granted', ['steps']);
    const response = await upload(accessToken, [steps()]);
    assert.deepEqual(outcomes(response.body), ['inserted']);
    const source = await prisma.healthDataSource.findFirstOrThrow({ where: { userId, sourceKey: AGG } });
    assert.equal(source.deletedAtUtc, null);
  });

  it('keeps users apart', async () => {
    const first = await user();
    const second = await user();
    assert.deepEqual(outcomes((await upload(first.accessToken, [steps(), sleep()])).body), ['inserted', 'inserted']);
    assert.deepEqual(outcomes((await upload(second.accessToken, [steps(), sleep()])).body), ['inserted', 'inserted']);
    const firstSources = await prisma.healthDataSource.findMany({ where: { userId: first.userId } });
    const secondSources = await prisma.healthDataSource.findMany({ where: { userId: second.userId } });
    assert.equal(firstSources.length, 2);
    assert.ok(firstSources.every((s) => !secondSources.some((t) => t.id === s.id)));
  });

  it('validates the batch', async () => {
    const { accessToken } = await user();
    const empty = await upload(accessToken, []);
    assert.equal(empty.status, 400);
    const tooMany = await upload(
      accessToken,
      Array.from({ length: 201 }, (_, i) => steps({ idempotencyKey: `k${i}` })),
    );
    assert.equal(tooMany.status, 400);
    const badSource = await upload(accessToken, [steps()], [{ sourceKey: 'health_connect:com.other', providerPackage: MI_PACKAGE }]);
    assert.equal(badSource.status, 400);
    assert.equal(badSource.body.field, 'sources[0].sourceKey');
    const forbidden = await upload(accessToken, [steps({ windowTitle: 'Inbox' })]);
    assert.equal(forbidden.status, 422);
    assert.equal(forbidden.body.error, 'forbidden_data');
    const extraField = await api.call<BatchBody>('POST', '/v1/health-imports', {
      token: accessToken,
      body: { sources, records: [steps()], device: 'x' },
    });
    assert.equal(extraField.status, 400);
  });

  it('requires a signed-in user', async () => {
    const response = await api.call('POST', '/v1/health-imports', { body: { sources, records: [steps()] } });
    assert.equal(response.status, 401);
  });
});
