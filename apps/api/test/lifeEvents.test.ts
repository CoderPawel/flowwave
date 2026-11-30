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
const NOW = new Date('2026-11-30T10:00:00.000Z');

interface Zoned {
  utc: string;
  timeZone: string;
  utcOffsetMinutes: number;
}

interface SavedBody {
  event: {
    id: string;
    version: number;
    type: string;
    startAt: Zoned;
    endAt: Zoned | null;
    choice: string | null;
    amount: string | null;
    note: string | null;
    deleted: boolean;
  };
  outcome: string;
}

interface ErrorBody {
  error: string;
  field?: string;
}

const minutesAfter = (start: Date, minutes: number) => new Date(start.getTime() + minutes * 60_000);
const at = (minutesFromNow: number) => createZonedTimestamp(minutesAfter(NOW, minutesFromNow), ZONE);

describe('lifestyle event API against PostgreSQL', { skip: !databaseUrl }, () => {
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

  /** A coffee logged half an hour before NOW. */
  function event(overrides: Record<string, unknown> = {}) {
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

  function put<T = SavedBody>(token: string, id: string, body: unknown) {
    return api.call<T>('PUT', `/v1/life-events/${id}`, { token, body });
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

  it('saves a meal with its size, time zone and the meal type marked as not recorded', async () => {
    const { accessToken, userId } = await user();
    const id = randomUUID();
    const response = await put(accessToken, id, event({ type: 'meal', choice: 'large', note: '  Obiad u mamy  ' }));

    assert.equal(response.status, 201);
    assert.equal(response.body.outcome, 'created');
    assert.deepEqual(response.body.event, {
      id,
      version: 1,
      type: 'meal',
      startAt: { utc: '2026-11-30T09:30:00.000Z', timeZone: ZONE, utcOffsetMinutes: 60 },
      endAt: null,
      choice: 'large',
      amount: null,
      note: 'Obiad u mamy',
      deleted: false,
    });
    const row = await prisma.mealEvent.findUniqueOrThrow({ where: { id } });
    assert.equal(row.userId, userId);
    assert.equal(row.size, 'large');
    assert.equal(row.mealType, null);
    assert.equal(row.mealTypeMissingReason, 'not_recorded');
    assert.equal(row.eatenTimeZone, ZONE);
    assert.equal(row.eatenUtcOffsetMinutes, 60);
    assert.equal(row.note, 'Obiad u mamy');
  });

  it('saves caffeine with the drink, and a skipped amount as missing', async () => {
    const { accessToken } = await user();
    const skipped = randomUUID();
    await put(accessToken, skipped, event({ choice: 'energy_drink' }));
    const skippedRow = await prisma.caffeineEvent.findUniqueOrThrow({ where: { id: skipped } });
    assert.equal(skippedRow.drink, 'energy_drink');
    assert.equal(skippedRow.amount, null);
    assert.equal(skippedRow.amountMissingReason, 'user_skipped');

    const withAmount = randomUUID();
    const response = await put(accessToken, withAmount, event({ choice: 'tea', amount: 'large' }));
    assert.equal(response.body.event.amount, 'large');
    const row = await prisma.caffeineEvent.findUniqueOrThrow({ where: { id: withAmount } });
    assert.equal(row.amount, 'large');
    assert.equal(row.amountMissingReason, null);
  });

  it('saves exercise as a manual activity session with intensity and duration', async () => {
    const { accessToken, userId } = await user();
    const first = randomUUID();
    const second = randomUUID();
    const response = await put(accessToken, first, event({ type: 'exercise', choice: 'hard', startAt: at(-40), endAt: at(-10) }));
    assert.equal(response.status, 201);
    await put(accessToken, second, event({ type: 'exercise', choice: 'light', startAt: at(-120), endAt: at(-100) }));

    const sources = await prisma.healthDataSource.findMany({ where: { userId } });
    assert.deepEqual(
      sources.map((s) => [s.kind, s.sourceKey]),
      [['manual_entry', 'manual_entry']],
    );
    const row = await prisma.activitySession.findUniqueOrThrow({ where: { id: first } });
    assert.equal(row.dataSourceId, sources[0]!.id);
    assert.equal(row.intensity, 'hard');
    assert.equal(row.activityType, null);
    assert.equal(row.activityTypeMissingReason, 'not_recorded');
    assert.equal(row.idempotencyKey, `manual_entry:${first}`);
    assert.equal(row.sourceRecordId, null);
    assert.equal(row.endAtUtc.getTime() - row.startAtUtc.getTime(), 30 * 60_000);
    assert.equal(row.endTimeZone, ZONE);
  });

  it('saves rest of the new kinds with start and end', async () => {
    const { accessToken } = await user();
    for (const choice of ['short_break', 'walk', 'nap', 'screen_free']) {
      const id = randomUUID();
      const response = await put(accessToken, id, event({ type: 'rest', choice, startAt: at(-25), endAt: at(-5) }));
      assert.equal(response.status, 201, choice);
      const row = await prisma.restEvent.findUniqueOrThrow({ where: { id } });
      assert.equal(row.restType, choice);
      assert.equal(row.endAtUtc?.toISOString(), '2026-11-30T09:55:00.000Z');
    }
    const older = await put<ErrorBody>(accessToken, randomUUID(), event({ type: 'rest', choice: 'relaxation', startAt: at(-25), endAt: at(-5) }));
    assert.equal(older.status, 400);
    assert.equal(older.body.field, 'choice');
  });

  it('saves sleep entered by hand as a manual sleep session without stages', async () => {
    const { accessToken, userId } = await user();
    const id = randomUUID();
    const night = event({ type: 'sleep', choice: null, startAt: at(-705), endAt: at(-240), note: 'Obudziłem się raz' });
    const response = await put(accessToken, id, night);
    assert.equal(response.status, 201);
    assert.equal(response.body.event.type, 'sleep');

    const row = await prisma.sleepSession.findUniqueOrThrow({ where: { id }, include: { dataSource: true } });
    assert.equal(row.userId, userId);
    assert.equal(row.dataSource.sourceKey, 'manual_entry');
    assert.equal(row.idempotencyKey, `manual_entry:${id}`);
    assert.equal(row.sourceRecordId, null);
    assert.equal(row.stagesMissingReason, 'not_recorded');
    assert.equal(row.deepSleepMinutes, null);
    assert.equal(row.note, 'Obudziłem się raz');
    assert.equal(row.endAtUtc.getTime() - row.startAtUtc.getTime(), 465 * 60_000);

    const edited = await put(accessToken, id, { ...night, version: 2, endAt: at(-210) });
    assert.equal(edited.body.outcome, 'updated');
    assert.equal((await prisma.sleepSession.findUniqueOrThrow({ where: { id } })).version, 2);
    const deleted = await put(accessToken, id, { ...night, version: 3, endAt: at(-210), deleted: true });
    assert.equal(deleted.body.outcome, 'updated');
    assert.ok((await prisma.sleepSession.findUniqueOrThrow({ where: { id } })).deletedAtUtc);

    const short = await put<ErrorBody>(accessToken, randomUUID(), event({ type: 'sleep', choice: null, startAt: at(-20), endAt: at(-5) }));
    assert.equal(short.status, 400);
    assert.equal(short.body.field, 'endAt');
  });

  it('starts a focus session and completes it when it is stopped', async () => {
    const { accessToken } = await user();
    const id = randomUUID();
    const started = await put(accessToken, id, event({ type: 'focus', choice: null, startAt: at(-50) }));
    assert.equal(started.status, 201);
    const running = await prisma.focusSession.findUniqueOrThrow({ where: { id } });
    assert.equal(running.endAtUtc, null);
    assert.equal(running.outcome, null);
    assert.equal(running.selfRatedFocusMissingReason, null);

    const stopped = await put(accessToken, id, event({ version: 2, type: 'focus', choice: null, startAt: at(-50), endAt: at(0) }));
    assert.equal(stopped.status, 200);
    assert.equal(stopped.body.outcome, 'updated');
    const row = await prisma.focusSession.findUniqueOrThrow({ where: { id } });
    assert.equal(row.version, 2);
    assert.equal(row.outcome, 'completed');
    assert.equal(row.selfRatedFocus, null);
    assert.equal(row.selfRatedFocusMissingReason, 'not_recorded');
    assert.equal(row.endAtUtc?.toISOString(), NOW.toISOString());
  });

  it('answers retried and concurrent duplicate requests without saving a second event', async () => {
    const { accessToken, userId } = await user();
    const id = randomUUID();
    const body = event({ type: 'exercise', choice: 'moderate', startAt: at(-30), endAt: at(0) });
    const responses = await Promise.all([1, 2, 3, 4].map(() => put(accessToken, id, body)));

    assert.deepEqual(responses.map((r) => r.status).sort(), [200, 200, 200, 201]);
    assert.equal(responses.filter((r) => r.body.outcome === 'created').length, 1);
    const retried = await put(accessToken, id, body);
    assert.equal(retried.status, 200);
    assert.equal(retried.body.outcome, 'unchanged');
    assert.equal(await prisma.activitySession.count({ where: { userId } }), 1);
    assert.equal(await prisma.healthDataSource.count({ where: { userId } }), 1);
  });

  it('rejects the same version with different values', async () => {
    const { accessToken } = await user();
    const id = randomUUID();
    await put(accessToken, id, event());
    const response = await put<ErrorBody>(accessToken, id, event({ choice: 'tea' }));
    assert.equal(response.status, 409);
    assert.equal(response.body.error, 'idempotency_conflict');
  });

  it('keeps the newest edit when versions arrive late or out of order', async () => {
    const { accessToken } = await user();
    const id = randomUUID();
    await put(accessToken, id, event());
    await put(accessToken, id, event({ version: 3, choice: 'tea', amount: 'small' }));

    const late = await put(accessToken, id, event({ version: 2, choice: 'other' }));
    assert.equal(late.status, 200);
    assert.equal(late.body.outcome, 'superseded');
    assert.equal(late.body.event.version, 3);
    assert.equal(late.body.event.choice, 'tea');
    const row = await prisma.caffeineEvent.findUniqueOrThrow({ where: { id } });
    assert.equal(row.drink, 'tea');
    assert.equal(row.version, 3);
  });

  it('lets any field be edited later, including the time, and clears the note', async () => {
    const { accessToken } = await user();
    const id = randomUUID();
    const twoDaysAgo = -2 * 24 * 60;
    await put(accessToken, id, event({ type: 'rest', choice: 'walk', startAt: at(twoDaysAgo), endAt: at(twoDaysAgo + 20), note: 'park' }));
    const edited = await put(accessToken, id, event({ version: 2, type: 'rest', choice: 'nap', startAt: at(-90), endAt: at(-60), note: '  ' }));
    assert.equal(edited.status, 200);
    assert.equal(edited.body.outcome, 'updated');
    assert.equal(edited.body.event.note, null);
    const row = await prisma.restEvent.findUniqueOrThrow({ where: { id } });
    assert.equal(row.restType, 'nap');
    assert.equal(row.startAtUtc.toISOString(), '2026-11-30T08:30:00.000Z');
    assert.equal(row.note, null);
  });

  it('deletes an event with a version and restores it with a later one', async () => {
    const { accessToken } = await user();
    const id = randomUUID();
    await put(accessToken, id, event({ type: 'meal', choice: 'small' }));

    const deleted = await put(accessToken, id, event({ version: 2, type: 'meal', choice: 'small', deleted: true }));
    assert.equal(deleted.status, 200);
    assert.equal(deleted.body.event.deleted, true);
    const tombstone = await prisma.mealEvent.findUniqueOrThrow({ where: { id } });
    assert.equal(tombstone.deletedAtUtc?.toISOString(), NOW.toISOString());

    const restored = await put(accessToken, id, event({ version: 3, type: 'meal', choice: 'small', deleted: false }));
    assert.equal(restored.body.event.deleted, false);
    assert.equal((await prisma.mealEvent.findUniqueOrThrow({ where: { id } })).deletedAtUtc, null);
  });

  it('never changes the type of an event', async () => {
    const { accessToken } = await user();
    const id = randomUUID();
    await put(accessToken, id, event());
    const response = await put<ErrorBody>(accessToken, id, event({ version: 2, type: 'meal', choice: 'small' }));
    assert.equal(response.status, 409);
    assert.deepEqual([response.body.error, response.body.field], ['conflict', 'id']);
    assert.equal(await prisma.mealEvent.count({ where: { id } }), 0);
  });

  it('validates choices, durations and times for each type', async () => {
    const { accessToken } = await user();
    const cases: Array<[Record<string, unknown>, string]> = [
      [{ choice: 'espresso' }, 'choice'],
      [{ type: 'meal', choice: 'heavy' }, 'choice'],
      [{ type: 'meal', choice: 'small', amount: 'small' }, 'amount'],
      [{ type: 'exercise', choice: 'hard', startAt: at(-30) }, 'endAt'],
      [{ type: 'exercise', choice: 'hard', startAt: at(-700), endAt: at(-60) }, 'endAt'],
      [{ type: 'rest', choice: 'nap', startAt: at(-10), endAt: at(-20) }, 'endAt'],
      [{ type: 'focus', choice: null, startAt: at(-30), endAt: at(-30) }, 'endAt'],
      [{ endAt: at(-10) }, 'endAt'],
      [{ startAt: at(6) }, 'startAt'],
    ];
    for (const [patch, field] of cases) {
      const response = await put<ErrorBody>(accessToken, randomUUID(), event(patch));
      assert.equal(response.status, 400, JSON.stringify(patch));
      assert.equal(response.body.field, field, JSON.stringify(patch));
    }
    const missingDeleted: Record<string, unknown> = event();
    delete missingDeleted['deleted'];
    for (const body of [event({ version: 0 }), event({ deleted: 'yes' }), event({ type: 'sleep' }), missingDeleted]) {
      assert.equal((await put(accessToken, randomUUID(), body)).status, 400, JSON.stringify(body));
    }
  });

  it('rejects an offset that does not match the time zone', async () => {
    const { accessToken } = await user();
    const response = await put<ErrorBody>(accessToken, randomUUID(), event({ startAt: { ...at(-30), utcOffsetMinutes: 120 } }));
    assert.equal(response.status, 400);
    assert.equal(response.body.field, 'startAt');
  });

  it('counts note length in characters, so 280 emoji fit and 281 letters do not', async () => {
    const { accessToken } = await user();
    const emoji = await put(accessToken, randomUUID(), event({ note: '😀'.repeat(280) }));
    assert.equal(emoji.status, 201);
    assert.equal(emoji.body.event.note, '😀'.repeat(280));

    const tooLong = await put<ErrorBody>(accessToken, randomUUID(), event({ note: 'a'.repeat(281) }));
    assert.equal(tooLong.status, 400);
    assert.equal(tooLong.body.field, 'note');
  });

  it('rejects fields that are not part of an event', async () => {
    const { accessToken } = await user();
    for (const extra of [{ url: 'https://example.org' }, { windowTitle: 'x' }, { mealType: 'lunch' }]) {
      const response = await put(accessToken, randomUUID(), event(extra));
      assert.equal(response.status, 400, JSON.stringify(extra));
    }
  });

  it("does not reveal or change another user's event", async () => {
    const owner = await user();
    const other = await user();
    const id = randomUUID();
    await put(owner.accessToken, id, event({ note: 'prywatne' }));

    const response = await put<ErrorBody>(other.accessToken, id, event());
    assert.equal(response.status, 409);
    assert.deepEqual([response.body.error, response.body.field], ['conflict', 'id']);
    assert.equal(JSON.stringify(response.body).includes('prywatne'), false);
    assert.equal((await prisma.caffeineEvent.findUniqueOrThrow({ where: { id } })).userId, owner.userId);
  });

  it('does not overwrite events that were not logged with this endpoint', async () => {
    const { accessToken, userId } = await user();
    const meal = randomUUID();
    await prisma.mealEvent.create({
      data: { id: meal, userId, eatenAtUtc: minutesAfter(NOW, -30), eatenTimeZone: ZONE, eatenUtcOffsetMinutes: 60, mealType: 'lunch', size: 'small' },
    });
    const source = await prisma.healthDataSource.create({ data: { userId, kind: 'health_connect', sourceKey: 'health_connect' } });
    const imported = randomUUID();
    await prisma.activitySession.create({
      data: {
        id: imported,
        userId,
        dataSourceId: source.id,
        idempotencyKey: `health_connect:${imported}`,
        activityType: 'walking',
        intensity: 'light',
        startAtUtc: minutesAfter(NOW, -40),
        startTimeZone: ZONE,
        startUtcOffsetMinutes: 60,
        endAtUtc: minutesAfter(NOW, -10),
        endTimeZone: ZONE,
        endUtcOffsetMinutes: 60,
        sourceUpdatedAtUtc: NOW,
      },
    });

    const mealResponse = await put<ErrorBody>(accessToken, meal, event({ type: 'meal', choice: 'small' }));
    assert.equal(mealResponse.status, 409);
    const importedResponse = await put<ErrorBody>(accessToken, imported, event({ type: 'exercise', choice: 'light', startAt: at(-40), endAt: at(-10) }));
    assert.equal(importedResponse.status, 409);
    assert.equal(importedResponse.body.field, 'id');
    assert.equal((await prisma.activitySession.findUniqueOrThrow({ where: { id: imported } })).activityType, 'walking');
  });

  it('requires a signed-in user and a UUID', async () => {
    const unauthenticated = await api.call('PUT', `/v1/life-events/${randomUUID()}`, { body: event() });
    assert.equal(unauthenticated.status, 401);
    const { accessToken } = await user();
    const badId = await put<ErrorBody>(accessToken, 'not-a-uuid', event());
    assert.equal(badId.status, 400);
    assert.equal(badId.body.field, 'id');
  });

  it('includes events and notes in the export and removes them with the account', async () => {
    const { accessToken, userId } = await user();
    const coffee = randomUUID();
    const walk = randomUUID();
    await put(accessToken, coffee, event({ note: 'po spacerze' }));
    await put(accessToken, walk, event({ type: 'exercise', choice: 'light', startAt: at(-60), endAt: at(-30) }));

    const job = await api.call<{ id: string }>('POST', '/v1/account/exports', { token: accessToken });
    const exports = app.get(DataExportService);
    while ((await exports.processPending()) > 0);
    const download = await api.call<{ tables: Record<string, Array<Record<string, unknown>>> }>(
      'GET',
      `/v1/account/exports/${job.body.id}/download`,
      { token: accessToken },
    );
    const coffeeRow = download.body.tables['caffeine_events']?.find((r) => r['id'] === coffee);
    assert.equal(coffeeRow?.['note'], 'po spacerze');
    assert.equal(coffeeRow?.['drink'], 'coffee');
    assert.ok(download.body.tables['activity_sessions']?.some((r) => r['id'] === walk));

    const deleted = await api.call('DELETE', '/v1/account', { token: accessToken, body: { password: TEST_PASSWORD } });
    assert.equal(deleted.status, 200);
    assert.equal(await prisma.caffeineEvent.count({ where: { userId } }), 0);
    assert.equal(await prisma.activitySession.count({ where: { userId } }), 0);
    assert.equal(await prisma.healthDataSource.count({ where: { userId } }), 0);
  });
});
