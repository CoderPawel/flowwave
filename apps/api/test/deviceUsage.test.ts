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

interface Result {
  bucketStart: string | null;
  outcome: string;
  code?: string;
  field?: string;
}

interface BatchBody {
  results: Result[];
  error?: string;
  field?: string;
}

const categories = (overrides: Record<string, number> = {}) => ({
  work: 300,
  communication: 120,
  social: 60,
  video: 0,
  games: 0,
  browser: 90,
  productivity: 0,
  health: 0,
  navigation: 0,
  other: 30,
  ...overrides,
});

function present(startUtc: string, overrides: Record<string, unknown> = {}) {
  return {
    bucketStart: createZonedTimestamp(startUtc, ZONE),
    computedAt: '2026-11-30T09:10:00.000Z',
    status: 'present',
    screenOnSeconds: 900,
    unlockCount: 3,
    appSwitchCount: 7,
    categorySeconds: categories(),
    ...overrides,
  };
}

function missing(startUtc: string, reason = 'no_consent') {
  return { bucketStart: createZonedTimestamp(startUtc, ZONE), computedAt: '2026-11-30T09:10:00.000Z', status: 'missing', reason };
}

describe('device usage API against PostgreSQL', { skip: !databaseUrl }, () => {
  const config = { ...TEST_CONFIG, databaseUrl: databaseUrl! };
  const clock = new FakeClock(NOW);
  let app: INestApplication;
  let api: ReturnType<typeof apiClient>;
  let prisma: PrismaService;
  const userIds: string[] = [];
  let minute = 0;

  async function consent(token: string, state: 'granted' | 'revoked', extra: Record<string, unknown> = {}) {
    minute += 1;
    const response = await api.call('POST', '/v1/consents', {
      token,
      body: {
        id: randomUUID(),
        type: 'device_usage',
        state,
        scopes: [],
        policyVersion: CURRENT_CONSENT_POLICY_VERSIONS.device_usage,
        decidedAt: createZonedTimestamp(new Date(Date.UTC(2026, 10, 30, 8, minute)), ZONE),
        ...extra,
      },
    });
    assert.equal(response.status, 201);
  }

  async function user(withConsent = true) {
    const { tokens } = await api.register();
    userIds.push(tokens.userId);
    if (withConsent) await consent(tokens.accessToken, 'granted');
    return tokens;
  }

  function upload(token: string, buckets: unknown[]) {
    return api.call<BatchBody>('POST', '/v1/device-usage', { token, body: { buckets } });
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

  it('stores measured and missing buckets for the signed-in device with their time zone', async () => {
    const { accessToken, userId, deviceId } = await user();
    const response = await upload(accessToken, [present('2026-11-30T08:00:00.000Z'), missing('2026-11-30T08:30:00.000Z')]);

    assert.equal(response.status, 200);
    assert.deepEqual(response.body.results, [
      { bucketStart: '2026-11-30T08:00:00.000Z', outcome: 'inserted' },
      { bucketStart: '2026-11-30T08:30:00.000Z', outcome: 'inserted' },
    ]);
    const rows = await prisma.deviceUsageBucket.findMany({ where: { userId }, orderBy: { bucketStartAtUtc: 'asc' } });
    assert.equal(rows.length, 2);
    const [measured, gap] = rows;
    assert.equal(measured!.deviceId, deviceId);
    assert.equal(measured!.idempotencyKey, `device_usage:${deviceId}:2026-11-30T08:00:00.000Z`);
    assert.equal(measured!.bucketStartTimeZone, ZONE);
    assert.equal(measured!.bucketStartUtcOffsetMinutes, 60);
    assert.deepEqual(
      [measured!.screenOnSeconds, measured!.unlockCount, measured!.appSwitchCount, measured!.workSeconds, measured!.browserSeconds, measured!.otherSeconds],
      [900, 3, 7, 300, 90, 30],
    );
    assert.equal(measured!.sourceUpdatedAtUtc.toISOString(), '2026-11-30T09:10:00.000Z');
    assert.equal(gap!.missingReason, 'no_consent');
    assert.equal(gap!.screenOnSeconds, null, 'a missing bucket is not zero');
    assert.equal(gap!.workSeconds, null);
  });

  it('answers a repeated batch without changes and keeps the latest computation', async () => {
    const { accessToken, userId } = await user();
    const bucket = present('2026-11-30T07:00:00.000Z');
    assert.deepEqual(outcomes((await upload(accessToken, [bucket])).body), ['inserted']);
    assert.deepEqual(outcomes((await upload(accessToken, [bucket])).body), ['unchanged']);

    const later = present('2026-11-30T07:00:00.000Z', {
      computedAt: '2026-11-30T09:40:00.000Z',
      screenOnSeconds: 1200,
      categorySeconds: categories({ video: 300 }),
    });
    assert.deepEqual(outcomes((await upload(accessToken, [later])).body), ['updated']);
    const earlier = present('2026-11-30T07:00:00.000Z', { computedAt: '2026-11-30T09:00:00.000Z', screenOnSeconds: 100, categorySeconds: categories({ work: 0, communication: 0, social: 0, browser: 0, other: 0 }) });
    assert.deepEqual(outcomes((await upload(accessToken, [earlier])).body), ['stale']);

    const row = await prisma.deviceUsageBucket.findFirstOrThrow({ where: { userId } });
    assert.equal(row.screenOnSeconds, 1200);
    assert.equal(row.videoSeconds, 300);
    assert.equal(await prisma.deviceUsageBucket.count({ where: { userId } }), 1);
  });

  it('keeps the buckets of two phones of one user apart', async () => {
    const email = `${randomUUID()}@example.org`;
    const { tokens } = await api.register(email);
    userIds.push(tokens.userId);
    await consent(tokens.accessToken, 'granted');
    const { accessToken, userId } = tokens;
    const second = await api.login(email);
    assert.equal(second.status, 200);

    await upload(accessToken, [present('2026-11-30T06:00:00.000Z')]);
    const response = await upload(second.body.accessToken, [present('2026-11-30T06:00:00.000Z', { screenOnSeconds: 1000 })]);
    assert.deepEqual(outcomes(response.body), ['inserted']);
    assert.equal(await prisma.deviceUsageBucket.count({ where: { userId } }), 2);
  });

  it('rejects single buckets and stores the rest', async () => {
    const { accessToken, userId } = await user();
    const response = await upload(accessToken, [
      present('2026-11-30T05:00:00.000Z'),
      present('2026-11-30T05:30:00.000Z', { categorySeconds: categories({ other: 600 }) }),
      present('2026-11-30T06:10:00.000Z'),
      present('2026-11-30T06:30:00.000Z', { categorySeconds: { ...categories(), entertainment: 0 } }),
      { computedAt: '2026-11-30T09:10:00.000Z', status: 'missing', reason: 'no_consent' },
      missing('2026-11-30T10:00:00.000Z'),
      missing('2026-11-30T07:30:00.000Z', 'not_recorded'),
    ]);

    assert.equal(response.status, 200);
    assert.deepEqual(response.body.results, [
      { bucketStart: '2026-11-30T05:00:00.000Z', outcome: 'inserted' },
      { bucketStart: '2026-11-30T05:30:00.000Z', outcome: 'rejected', code: 'validation_failed', field: 'categorySeconds' },
      { bucketStart: '2026-11-30T06:10:00.000Z', outcome: 'rejected', code: 'validation_failed', field: 'bucketStart' },
      { bucketStart: '2026-11-30T06:30:00.000Z', outcome: 'rejected', code: 'validation_failed', field: 'categorySeconds' },
      { bucketStart: null, outcome: 'rejected', code: 'validation_failed', field: 'bucketStart' },
      { bucketStart: '2026-11-30T10:00:00.000Z', outcome: 'rejected', code: 'validation_failed', field: 'bucketStart' },
      { bucketStart: '2026-11-30T07:30:00.000Z', outcome: 'rejected', code: 'validation_failed', field: 'reason' },
    ]);
    assert.equal(await prisma.deviceUsageBucket.count({ where: { userId } }), 1);
  });

  it('refuses buckets without an active device usage consent', async () => {
    const tokens = await user(false);
    const refused = await upload(tokens.accessToken, [present('2026-11-30T08:00:00.000Z')]);
    assert.deepEqual(refused.body.results, [{ bucketStart: '2026-11-30T08:00:00.000Z', outcome: 'rejected', code: 'consent_required' }]);

    await consent(tokens.accessToken, 'granted');
    assert.deepEqual(outcomes((await upload(tokens.accessToken, [present('2026-11-30T08:00:00.000Z')])).body), ['inserted']);
    await consent(tokens.accessToken, 'revoked', { deleteCollectedData: true });
    assert.equal(await prisma.deviceUsageBucket.count({ where: { userId: tokens.userId } }), 0, 'withdrawal with deletion removes the buckets');
    const afterWithdrawal = await upload(tokens.accessToken, [present('2026-11-30T08:30:00.000Z')]);
    assert.equal(afterWithdrawal.body.results[0]!.code, 'consent_required');
  });

  it('validates the batch and never accepts app names', async () => {
    const { accessToken, userId } = await user();
    assert.equal((await upload(accessToken, [])).status, 400);
    const tooMany = Array.from({ length: 201 }, (_, i) => missing(new Date(Date.UTC(2026, 10, 25, 0, 30 * i)).toISOString()));
    assert.equal((await upload(accessToken, tooMany)).status, 400);

    const packageName = await upload(accessToken, [present('2026-11-30T08:00:00.000Z', { packageName: 'com.example.chat' })]);
    assert.equal(packageName.status, 422);
    assert.equal(packageName.body.error, 'forbidden_data');
    const appNames = await upload(accessToken, [present('2026-11-30T08:00:00.000Z', { apps: [{ appName: 'Chat', seconds: 60 }] })]);
    assert.equal(appNames.status, 422);
    assert.equal(await prisma.deviceUsageBucket.count({ where: { userId } }), 0, 'nothing from a refused batch is stored');

    const extraField = await api.call('POST', '/v1/device-usage', {
      token: accessToken,
      body: { buckets: [present('2026-11-30T08:00:00.000Z')], deviceId: randomUUID() },
    });
    assert.equal(extraField.status, 400, 'the device cannot be chosen by the phone');
  });

  it('requires a signed-in user', async () => {
    const response = await api.call('POST', '/v1/device-usage', { body: { buckets: [present('2026-11-30T08:00:00.000Z')] } });
    assert.equal(response.status, 401);
  });
});
