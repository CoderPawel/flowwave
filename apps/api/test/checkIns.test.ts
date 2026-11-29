import assert from 'node:assert/strict';
import { randomUUID } from 'node:crypto';
import { after, before, describe, it } from 'node:test';
import type { INestApplication } from '@nestjs/common';
import { createZonedTimestamp } from '@flowwave/core';
import { DataExportService } from '../src/account/dataExportService.js';
import { CLOCK } from '../src/common/clock.js';
import { PrismaService } from '../src/prisma/prismaService.js';
import { apiClient, FakeClock, TEST_PASSWORD } from './support/apiClient.js';
import { startTestApp, TEST_CONFIG } from './support/testApp.js';

const databaseUrl = process.env['FLOWWAVE_TEST_DATABASE_URL'];
const ZONE = 'Europe/Warsaw';
const NOW = new Date('2026-11-29T10:00:00.000Z');

interface SavedBody {
  checkIn: {
    id: string;
    version: number;
    recordedAt: { utc: string; timeZone: string; utcOffsetMinutes: number };
    energy: number;
    focus: number;
    overload: number;
    mood: number | null;
    sleepiness: number | null;
    stress: number | null;
    note: string | null;
  };
  outcome: string;
}

interface ErrorBody {
  error: string;
  field?: string;
}

const minutesAfter = (start: Date, minutes: number) => new Date(start.getTime() + minutes * 60_000);

describe('check-in API against PostgreSQL', { skip: !databaseUrl }, () => {
  const config = { ...TEST_CONFIG, databaseUrl: databaseUrl! };
  const clock = new FakeClock(NOW);
  let app: INestApplication;
  let api: ReturnType<typeof apiClient>;
  let prisma: PrismaService;
  const userIds: string[] = [];

  async function user() {
    const { tokens } = await api.register();
    userIds.push(tokens.userId);
    return tokens;
  }

  /** A check-in recorded ten minutes before NOW, saved at the same moment. */
  function version(overrides: Record<string, unknown> = {}) {
    const recorded = minutesAfter(NOW, -10);
    return {
      version: 1,
      recordedAt: createZonedTimestamp(recorded, ZONE),
      changedAt: createZonedTimestamp(recorded, ZONE),
      energy: 7,
      focus: 5,
      overload: 3,
      ...overrides,
    };
  }

  function put<T = SavedBody>(token: string, id: string, body: unknown) {
    return api.call<T>('PUT', `/v1/check-ins/${id}`, { token, body });
  }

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

  it('saves a check-in with its time zone and skipped values marked as missing', async () => {
    const { accessToken, userId } = await user();
    const id = randomUUID();
    const response = await put(accessToken, id, version({ mood: 4, note: '  Długi dzień  ' }));

    assert.equal(response.status, 201);
    assert.equal(response.body.outcome, 'created');
    assert.deepEqual(response.body.checkIn, {
      id,
      version: 1,
      recordedAt: { utc: '2026-11-29T09:50:00.000Z', timeZone: ZONE, utcOffsetMinutes: 60 },
      energy: 7,
      focus: 5,
      overload: 3,
      mood: 4,
      sleepiness: null,
      stress: null,
      note: 'Długi dzień',
    });
    const row = await prisma.selfCheckIn.findUniqueOrThrow({ where: { id } });
    assert.equal(row.userId, userId);
    assert.equal(row.formVersion, 2);
    assert.equal(row.recordedTimeZone, ZONE);
    assert.equal(row.recordedUtcOffsetMinutes, 60);
    assert.equal(row.moodLevel, 4);
    assert.equal(row.moodMissingReason, null);
    assert.equal(row.sleepinessLevel, null);
    assert.equal(row.sleepinessMissingReason, 'user_skipped');
    assert.equal(row.stressMissingReason, 'user_skipped');
    assert.equal(row.selfReportedEnergy, null);
  });

  it('answers a retried request without saving a second check-in', async () => {
    const { accessToken, userId } = await user();
    const id = randomUUID();
    const body = version({ stress: 2 });
    assert.equal((await put(accessToken, id, body)).status, 201);

    const retry = await put(accessToken, id, body);
    assert.equal(retry.status, 200);
    assert.equal(retry.body.outcome, 'unchanged');
    assert.equal(retry.body.checkIn.stress, 2);
    assert.equal(await prisma.selfCheckIn.count({ where: { userId } }), 1);
  });

  it('saves concurrent duplicate submissions once', async () => {
    const { accessToken, userId } = await user();
    const id = randomUUID();
    const body = version();
    const responses = await Promise.all([1, 2, 3, 4].map(() => put(accessToken, id, body)));

    assert.deepEqual(responses.map((r) => r.status).sort(), [200, 200, 200, 201]);
    assert.equal(responses.filter((r) => r.body.outcome === 'created').length, 1);
    assert.equal(await prisma.selfCheckIn.count({ where: { userId } }), 1);
  });

  it('rejects the same version with different values', async () => {
    const { accessToken } = await user();
    const id = randomUUID();
    await put(accessToken, id, version());

    const conflict = await put<ErrorBody>(accessToken, id, version({ energy: 8 }));
    assert.equal(conflict.status, 409);
    assert.equal(conflict.body.error, 'idempotency_conflict');
    assert.equal((await prisma.selfCheckIn.findUniqueOrThrow({ where: { id } })).energyLevel, 7);
  });

  it('keeps the newest edit when versions arrive late or out of order', async () => {
    const { accessToken } = await user();
    const id = randomUUID();
    const edited = version({ version: 2, changedAt: createZonedTimestamp(minutesAfter(NOW, -5), ZONE), energy: 4, note: 'po edycji' });

    const first = await put(accessToken, id, edited);
    assert.equal(first.status, 201);
    const late = await put(accessToken, id, version());
    assert.equal(late.status, 200);
    assert.equal(late.body.outcome, 'superseded');
    assert.equal(late.body.checkIn.version, 2);
    assert.equal(late.body.checkIn.energy, 4);
    assert.equal(late.body.checkIn.note, 'po edycji');

    const row = await prisma.selfCheckIn.findUniqueOrThrow({ where: { id } });
    assert.equal(row.version, 2);
    assert.equal(row.energyLevel, 4);
  });

  it('applies an edit and can clear optional values and the note', async () => {
    const { accessToken } = await user();
    const id = randomUUID();
    await put(accessToken, id, version({ mood: 2, note: 'x' }));

    const edit = await put(accessToken, id, version({ version: 2, changedAt: createZonedTimestamp(minutesAfter(NOW, 0), ZONE), mood: null, note: '   ' }));
    assert.equal(edit.status, 200);
    assert.equal(edit.body.outcome, 'updated');
    const row = await prisma.selfCheckIn.findUniqueOrThrow({ where: { id } });
    assert.equal(row.version, 2);
    assert.equal(row.moodLevel, null);
    assert.equal(row.moodMissingReason, 'user_skipped');
    assert.equal(row.note, null);
  });

  it('accepts edits for 15 minutes after the check-in only', async () => {
    const { accessToken } = await user();
    const recorded = minutesAfter(NOW, -14);
    const id = randomUUID();
    const base = version({ recordedAt: createZonedTimestamp(recorded, ZONE), changedAt: createZonedTimestamp(recorded, ZONE) });
    await put(accessToken, id, base);

    const atLimit = await put(accessToken, id, { ...base, version: 2, energy: 1, changedAt: createZonedTimestamp(minutesAfter(recorded, 15), ZONE) });
    assert.equal(atLimit.body.outcome, 'updated');

    const tooLate = await put<ErrorBody>(accessToken, id, {
      ...base,
      version: 3,
      energy: 2,
      changedAt: createZonedTimestamp(new Date(minutesAfter(recorded, 15).getTime() + 1), ZONE),
    });
    assert.equal(tooLate.status, 400);
    assert.equal(tooLate.body.field, 'changedAt');
  });

  it('does not let an edit move the check-in in time', async () => {
    const { accessToken } = await user();
    const id = randomUUID();
    await put(accessToken, id, version());
    const moved = minutesAfter(NOW, -9);
    const response = await put<ErrorBody>(accessToken, id, version({
      version: 2,
      recordedAt: createZonedTimestamp(moved, ZONE),
      changedAt: createZonedTimestamp(moved, ZONE),
    }));
    assert.equal(response.status, 400);
    assert.equal(response.body.field, 'recordedAt');
  });

  it('rejects check-ins dated in the future beyond clock drift', async () => {
    const { accessToken } = await user();
    const future = minutesAfter(NOW, 6);
    const response = await put<ErrorBody>(accessToken, randomUUID(), version({
      recordedAt: createZonedTimestamp(future, ZONE),
      changedAt: createZonedTimestamp(future, ZONE),
    }));
    assert.equal(response.status, 400);
    assert.equal(response.body.field, 'recordedAt');
  });

  it('rejects an offset that does not match the time zone', async () => {
    const { accessToken } = await user();
    const body = version();
    const response = await put<ErrorBody>(accessToken, randomUUID(), { ...body, recordedAt: { ...body.recordedAt, utcOffsetMinutes: 120 } });
    assert.equal(response.status, 400);
    assert.equal(response.body.field, 'recordedAt');
  });

  it('validates scales and required values', async () => {
    const { accessToken } = await user();
    for (const patch of [{ energy: 0 }, { focus: 11 }, { overload: 2.5 }, { mood: 6 }, { stress: 0 }, { energy: undefined }]) {
      const response = await put(accessToken, randomUUID(), version(patch));
      assert.equal(response.status, 400, JSON.stringify(patch));
    }
  });

  it('counts note length in characters, so 280 emoji fit and 281 letters do not', async () => {
    const { accessToken } = await user();
    const emoji = await put(accessToken, randomUUID(), version({ note: '😀'.repeat(280) }));
    assert.equal(emoji.status, 201);
    assert.equal(emoji.body.checkIn.note, '😀'.repeat(280));

    const tooLong = await put<ErrorBody>(accessToken, randomUUID(), version({ note: 'a'.repeat(281) }));
    assert.equal(tooLong.status, 400);
    assert.equal(tooLong.body.field, 'note');
  });

  it('rejects fields that are not part of a check-in', async () => {
    const { accessToken } = await user();
    for (const extra of [{ url: 'https://example.org' }, { windowTitle: 'x' }, { formVersion: 1 }]) {
      const response = await put(accessToken, randomUUID(), version(extra));
      assert.equal(response.status, 400, JSON.stringify(extra));
    }
  });

  it("does not reveal or change another user's check-in", async () => {
    const owner = await user();
    const other = await user();
    const id = randomUUID();
    await put(owner.accessToken, id, version());

    const response = await put<ErrorBody>(other.accessToken, id, version());
    assert.equal(response.status, 409);
    assert.deepEqual([response.body.error, response.body.field], ['conflict', 'id']);
    assert.equal(JSON.stringify(response.body).includes('"energy"'), false);
    assert.equal((await prisma.selfCheckIn.findUniqueOrThrow({ where: { id } })).userId, owner.userId);
  });

  it('does not overwrite a check-in of the earlier form', async () => {
    const { accessToken, userId } = await user();
    const id = randomUUID();
    await prisma.selfCheckIn.create({
      data: {
        id,
        userId,
        recordedAtUtc: minutesAfter(NOW, -10),
        recordedTimeZone: ZONE,
        recordedUtcOffsetMinutes: 60,
        selfReportedEnergy: 3,
        sleepDurationMissingReason: 'not_recorded',
      },
    });
    const response = await put<ErrorBody>(accessToken, id, version());
    assert.equal(response.status, 409);
    assert.equal(response.body.field, 'id');
  });

  it('requires a signed-in user and a UUID', async () => {
    const unauthenticated = await api.call('PUT', `/v1/check-ins/${randomUUID()}`, { body: version() });
    assert.equal(unauthenticated.status, 401);
    const { accessToken } = await user();
    const badId = await put<ErrorBody>(accessToken, 'not-a-uuid', version());
    assert.equal(badId.status, 400);
    assert.equal(badId.body.field, 'id');
  });

  it('includes check-ins and notes in the export and removes them with the account', async () => {
    const { accessToken, userId } = await user();
    const id = randomUUID();
    await put(accessToken, id, version({ note: 'tylko dla mnie' }));

    const job = await api.call<{ id: string }>('POST', '/v1/account/exports', { token: accessToken });
    const exports = app.get(DataExportService);
    while ((await exports.processPending()) > 0);
    const download = await api.call<{ tables: Record<string, Array<Record<string, unknown>>> }>(
      'GET',
      `/v1/account/exports/${job.body.id}/download`,
      { token: accessToken },
    );
    const row = download.body.tables['check_ins']?.find((r) => r['id'] === id);
    assert.equal(row?.['note'], 'tylko dla mnie');
    assert.equal(row?.['form_version'], 2);

    const deleted = await api.call('DELETE', '/v1/account', { token: accessToken, body: { password: TEST_PASSWORD } });
    assert.equal(deleted.status, 200);
    assert.equal(await prisma.selfCheckIn.count({ where: { userId } }), 0);
  });
});
