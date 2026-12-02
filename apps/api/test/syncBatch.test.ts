import assert from 'node:assert/strict';
import { randomUUID } from 'node:crypto';
import { after, before, describe, it } from 'node:test';
import { gzipSync } from 'node:zlib';
import type { INestApplication } from '@nestjs/common';
import { createZonedTimestamp, CURRENT_CONSENT_POLICY_VERSIONS, ValidationError } from '@flowwave/core';
import { CLOCK } from '../src/common/clock.js';
import { PrismaService } from '../src/prisma/prismaService.js';
import { SyncBatchService } from '../src/sync/syncBatchService.js';
import type { CheckInService } from '../src/checkIns/checkInService.js';
import type { ConsentService } from '../src/consent/consentService.js';
import type { LifeEventService } from '../src/lifeEvents/lifeEventService.js';
import { apiClient, FakeClock } from './support/apiClient.js';
import { startTestApp, TEST_CONFIG } from './support/testApp.js';

const databaseUrl = process.env['FLOWWAVE_TEST_DATABASE_URL'];
const NOW = new Date('2026-12-02T10:00:00.000Z');
const ZONE = 'Europe/Warsaw';

interface Result {
  operationId: string;
  outcome: string;
  code?: string;
  field?: string;
}

interface BatchBody {
  results: Result[];
  error?: string;
  field?: string;
}

const at = (minutes: number) => createZonedTimestamp(new Date(NOW.getTime() + minutes * 60_000), ZONE);

function checkIn(overrides: Record<string, unknown> = {}) {
  return { version: 1, recordedAt: at(-10), changedAt: at(-10), energy: 7, focus: 5, overload: 3, ...overrides };
}

function coffee(overrides: Record<string, unknown> = {}) {
  return {
    version: 1,
    type: 'caffeine',
    startAt: at(-30),
    endAt: null,
    choice: 'coffee',
    amount: null,
    note: null,
    deleted: false,
    ...overrides,
  };
}

function consentDecision(id: string, overrides: Record<string, unknown> = {}) {
  return {
    id,
    type: 'notifications',
    state: 'granted',
    scopes: [],
    policyVersion: CURRENT_CONSENT_POLICY_VERSIONS.notifications,
    decidedAt: at(-20),
    ...overrides,
  };
}

describe('sync batch API against PostgreSQL', { skip: !databaseUrl }, () => {
  const config = { ...TEST_CONFIG, databaseUrl: databaseUrl! };
  const clock = new FakeClock(NOW);
  let app: INestApplication;
  let baseUrl: string;
  let api: ReturnType<typeof apiClient>;
  let prisma: PrismaService;
  const userIds: string[] = [];

  async function user() {
    const { tokens } = await api.register();
    userIds.push(tokens.userId);
    return tokens;
  }

  function batch(token: string, operations: unknown[]) {
    return api.call<BatchBody>('POST', '/v1/sync/batch', { token, body: { operations } });
  }

  before(async () => {
    const started = await startTestApp(config, [{ provide: CLOCK, useValue: clock }]);
    app = started.app;
    baseUrl = started.baseUrl;
    api = apiClient(baseUrl);
    prisma = new PrismaService(config);
  });

  after(async () => {
    await prisma.user.deleteMany({ where: { id: { in: userIds } } });
    await prisma.$disconnect();
    await app.close();
  });

  it('applies consent decisions, check-ins and lifestyle events in order', async () => {
    const tokens = await user();
    const decisionId = randomUUID();
    const checkInId = randomUUID();
    const eventId = randomUUID();

    const response = await batch(tokens.accessToken, [
      { operationId: decisionId, kind: 'consent_decision', payload: consentDecision(decisionId) },
      { operationId: checkInId, kind: 'check_in', payload: checkIn() },
      { operationId: eventId, kind: 'life_event', payload: coffee() },
    ]);

    assert.equal(response.status, 200);
    assert.deepEqual(response.body.results, [
      { operationId: decisionId, outcome: 'applied' },
      { operationId: checkInId, outcome: 'applied' },
      { operationId: eventId, outcome: 'applied' },
    ]);
    assert.equal(await prisma.consent.count({ where: { userId: tokens.userId, id: decisionId } }), 1);
    assert.equal((await prisma.selfCheckIn.findUniqueOrThrow({ where: { id: checkInId } })).energyLevel, 7);
    assert.equal(await prisma.caffeineEvent.count({ where: { userId: tokens.userId, id: eventId } }), 1);
  });

  it('replays a repeated batch, applies a newer version and ignores an older one', async () => {
    const tokens = await user();
    const decisionId = randomUUID();
    const checkInId = randomUUID();
    const operations = [
      { operationId: decisionId, kind: 'consent_decision', payload: consentDecision(decisionId) },
      { operationId: checkInId, kind: 'check_in', payload: checkIn() },
    ];
    await batch(tokens.accessToken, operations);

    const repeated = await batch(tokens.accessToken, operations);
    assert.deepEqual(
      repeated.body.results.map((result) => result.outcome),
      ['replayed', 'replayed'],
    );
    assert.equal(await prisma.consent.count({ where: { userId: tokens.userId } }), 1);

    const newer = await batch(tokens.accessToken, [
      { operationId: checkInId, kind: 'check_in', payload: checkIn({ version: 2, changedAt: at(-5), energy: 4 }) },
    ]);
    assert.equal(newer.body.results[0]?.outcome, 'applied');
    const older = await batch(tokens.accessToken, [{ operationId: checkInId, kind: 'check_in', payload: checkIn() }]);
    assert.equal(older.body.results[0]?.outcome, 'replayed');
    assert.equal((await prisma.selfCheckIn.findUniqueOrThrow({ where: { id: checkInId } })).energyLevel, 4);
  });

  it('rejects single operations with their code and applies the rest', async () => {
    const tokens = await user();
    const usedId = randomUUID();
    await batch(tokens.accessToken, [{ operationId: usedId, kind: 'check_in', payload: checkIn() }]);
    const invalid = randomUUID();
    const forbidden = randomUUID();
    const oldText = randomUUID();
    const fine = randomUUID();

    const response = await batch(tokens.accessToken, [
      { operationId: invalid, kind: 'check_in', payload: checkIn({ energy: 11 }) },
      { operationId: usedId, kind: 'check_in', payload: checkIn({ energy: 2 }) },
      { operationId: forbidden, kind: 'life_event', payload: coffee({ windowTitle: 'Inbox' }) },
      { operationId: oldText, kind: 'consent_decision', payload: consentDecision(oldText, { policyVersion: '2000-01-01' }) },
      { operationId: fine, kind: 'life_event', payload: coffee() },
    ]);

    assert.equal(response.status, 200);
    const [energy, conflict, privacy, policy, applied] = response.body.results;
    assert.deepEqual(energy, { operationId: invalid, outcome: 'rejected', code: 'validation_failed', field: 'energy' });
    assert.equal(conflict?.outcome, 'rejected');
    assert.equal(conflict?.code, 'idempotency_conflict');
    assert.deepEqual(privacy, { operationId: forbidden, outcome: 'rejected', code: 'forbidden_data' });
    assert.deepEqual(policy, { operationId: oldText, outcome: 'rejected', code: 'validation_failed', field: 'policyVersion' });
    assert.deepEqual(applied, { operationId: fine, outcome: 'applied' });
    assert.equal((await prisma.selfCheckIn.findUniqueOrThrow({ where: { id: usedId } })).energyLevel, 7);
  });

  it('validates a consent payload like the single endpoint', async () => {
    const tokens = await user();
    const id = randomUUID();
    const response = await batch(tokens.accessToken, [
      { operationId: id, kind: 'consent_decision', payload: consentDecision(id, { decidedAt: { utc: 'yesterday' } }) },
    ]);
    assert.equal(response.body.results[0]?.outcome, 'rejected');
    assert.equal(response.body.results[0]?.code, 'validation_failed');
    assert.match(response.body.results[0]?.field ?? '', /^decidedAt/);
  });

  it('refuses an invalid envelope as a whole', async () => {
    const tokens = await user();
    const id = randomUUID();
    const unknownKind = await batch(tokens.accessToken, [{ operationId: id, kind: 'health_upload', payload: {} }]);
    assert.equal(unknownKind.status, 400);
    assert.equal(unknownKind.body.field, 'operations[0].kind');

    const duplicate = await batch(tokens.accessToken, [
      { operationId: id, kind: 'check_in', payload: checkIn() },
      { operationId: id, kind: 'check_in', payload: checkIn() },
    ]);
    assert.equal(duplicate.status, 400);
    assert.equal(duplicate.body.field, 'operations[1].operationId');

    const tooMany = Array.from({ length: 101 }, () => ({ operationId: randomUUID(), kind: 'check_in', payload: checkIn() }));
    assert.equal((await batch(tokens.accessToken, tooMany)).status, 400);
    assert.equal((await batch(tokens.accessToken, [])).status, 400);
    assert.equal(
      (await api.call('POST', '/v1/sync/batch', { token: tokens.accessToken, body: { operations: [], deviceId: 'x' } })).status,
      400,
    );
    assert.equal(await prisma.selfCheckIn.count({ where: { userId: tokens.userId } }), 0);
  });

  it('requires a session', async () => {
    const response = await api.call('POST', '/v1/sync/batch', { body: { operations: [] } });
    assert.equal(response.status, 401);
  });

  it('accepts gzip bodies and applies the size limit after inflating', async () => {
    const tokens = await user();
    const id = randomUUID();
    const compressed = await fetch(`${baseUrl}/v1/sync/batch`, {
      method: 'POST',
      headers: {
        authorization: `Bearer ${tokens.accessToken}`,
        'content-type': 'application/json',
        'content-encoding': 'gzip',
      },
      body: gzipSync(JSON.stringify({ operations: [{ operationId: id, kind: 'check_in', payload: checkIn() }] })),
    });
    assert.equal(compressed.status, 200);
    assert.equal(((await compressed.json()) as BatchBody).results[0]?.outcome, 'applied');

    // About 160 KB of JSON that compresses to a few hundred bytes.
    const padding = 'x'.repeat(160 * 1024);
    const bomb = await fetch(`${baseUrl}/v1/sync/batch`, {
      method: 'POST',
      headers: {
        authorization: `Bearer ${tokens.accessToken}`,
        'content-type': 'application/json',
        'content-encoding': 'gzip',
      },
      body: gzipSync(JSON.stringify({ operations: [{ operationId: randomUUID(), kind: 'check_in', payload: { padding } }] })),
    });
    assert.equal(bomb.status, 413);
  });
});

describe('sync batch service', () => {
  function service(save: () => Promise<never>) {
    const unused = async () => {
      throw new Error('not used');
    };
    return new SyncBatchService(
      { record: unused } as unknown as ConsentService,
      { save } as unknown as CheckInService,
      { save: unused } as unknown as LifeEventService,
    );
  }

  it('reports an unexpected error of one operation as failed and goes on', async () => {
    let calls = 0;
    const batches = service(async () => {
      calls += 1;
      if (calls === 1) throw new Error('connection reset; value 7 for energy_level');
      throw new ValidationError('energy', 'Out of range.');
    });
    const first = randomUUID();
    const second = randomUUID();
    const response = await batches.apply(randomUUID(), {
      operations: [
        { operationId: first, kind: 'check_in', payload: {} },
        { operationId: second, kind: 'check_in', payload: {} },
      ],
    });
    assert.deepEqual(response.results, [
      { operationId: first, outcome: 'failed' },
      { operationId: second, outcome: 'rejected', code: 'validation_failed', field: 'energy' },
    ]);
  });
});
