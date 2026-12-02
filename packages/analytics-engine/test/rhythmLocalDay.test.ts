import assert from 'node:assert/strict';
import { describe, it } from 'node:test';
import { ValidationError, createZonedTimestamp } from '@flowwave/core';
import { buildLocalDay, startOfLocalDay, timeZoneChangesFrom, zoneTimeline } from '../src/index.js';
import { addDays } from '../src/rhythm/localDay.js';

const iso = (ms: number): string => new Date(ms).toISOString();

describe('buildLocalDay', () => {
  it('splits an ordinary day into 48 half hours from local midnight', () => {
    const day = buildLocalDay('2026-11-18', zoneTimeline('Europe/Warsaw'));
    assert.equal(day.buckets.length, 48);
    assert.equal(iso(day.startMs), '2026-11-17T23:00:00.000Z');
    assert.equal(iso(day.endMs), '2026-11-18T23:00:00.000Z');
    assert.deepEqual(day.buckets.map((bucket) => bucket.slot), Array.from({ length: 48 }, (_, slot) => slot));
    assert.equal(day.buckets[19]?.localTime, '09:30');
    assert.equal(day.offsetChanged, false);
    assert.equal(day.timeZoneChanged, false);
  });

  it('has 46 half hours when clocks go forward and skips the missing clock times', () => {
    const day = buildLocalDay('2026-03-29', zoneTimeline('Europe/Warsaw'));
    assert.equal(day.buckets.length, 46);
    assert.equal(day.endMs - day.startMs, 23 * 3_600_000);
    assert.deepEqual(day.buckets.slice(2, 6).map((bucket) => bucket.localTime), ['01:00', '01:30', '03:00', '03:30']);
    assert.ok(!day.buckets.some((bucket) => bucket.slot === 4 || bucket.slot === 5));
    assert.equal(day.offsetChanged, true);
    assert.deepEqual([day.buckets[3]?.utcOffsetMinutes, day.buckets[4]?.utcOffsetMinutes], [60, 120]);
  });

  it('has 50 half hours when clocks go back and labels the repeated hour twice', () => {
    const day = buildLocalDay('2026-10-25', zoneTimeline('Europe/Warsaw'));
    assert.equal(day.buckets.length, 50);
    assert.deepEqual(day.buckets.slice(4, 8).map((bucket) => `${bucket.localTime}${bucket.utcOffsetMinutes}`), [
      '02:00120',
      '02:30120',
      '02:0060',
      '02:3060',
    ]);
    assert.equal(day.buckets.filter((bucket) => bucket.slot === 4).length, 2);
    assert.equal(day.offsetChanged, true);
  });

  it('handles a half-hour daylight-saving change (Lord Howe Island)', () => {
    const day = buildLocalDay('2026-04-05', zoneTimeline('Australia/Lord_Howe'));
    assert.equal(day.buckets.length, 49);
    assert.equal(day.offsetChanged, true);
  });

  it('starts at the first local minute when midnight itself is skipped (Santiago)', () => {
    const day = buildLocalDay('2026-09-06', zoneTimeline('America/Santiago'));
    assert.equal(day.buckets[0]?.localTime, '01:00');
    assert.equal(day.buckets.length, 46);
  });

  it('keeps half hours on local time in zones with a 45-minute offset', () => {
    const day = buildLocalDay('2026-11-18', zoneTimeline('Asia/Kathmandu'));
    assert.equal(iso(day.startMs), '2026-11-17T18:15:00.000Z');
    assert.equal(day.buckets.length, 48);
    assert.equal(day.buckets[1]?.localTime, '00:30');
  });

  it('makes a day of westward travel longer and labels each half hour in the zone where the person was', () => {
    const timeline = zoneTimeline('America/New_York', [{ untilUtc: '2026-11-18T10:00:00Z', timeZone: 'Europe/Warsaw' }]);
    const day = buildLocalDay('2026-11-18', timeline);
    assert.equal(day.timeZone, 'Europe/Warsaw');
    assert.equal(iso(day.startMs), '2026-11-17T23:00:00.000Z');
    assert.equal(iso(day.endMs), '2026-11-19T05:00:00.000Z');
    assert.equal(day.buckets.length, 60);
    const afterArrival = day.buckets.find((bucket) => bucket.startMs === Date.parse('2026-11-18T10:00:00Z'));
    assert.deepEqual([afterArrival?.timeZone, afterArrival?.localTime], ['America/New_York', '05:00']);
    assert.equal(day.timeZoneChanged, true);
    assert.equal(day.offsetChanged, false);
  });

  it('makes a day of eastward travel shorter', () => {
    const timeline = zoneTimeline('Asia/Tokyo', [{ untilUtc: '2026-11-18T12:00:00Z', timeZone: 'Europe/Warsaw' }]);
    const day = buildLocalDay('2026-11-18', timeline);
    assert.equal(iso(day.endMs), '2026-11-18T15:00:00.000Z');
    assert.equal(day.buckets.length, 32);
    assert.equal(buildLocalDay('2026-11-19', timeline).startMs, day.endMs);
  });

  it('returns no half hours for a day skipped by a zone change (Samoa, 30 December 2011)', () => {
    const day = buildLocalDay('2011-12-30', zoneTimeline('Pacific/Apia'));
    assert.equal(day.buckets.length, 0);
    assert.equal(day.endMs, day.startMs);
  });

  it('places consecutive days back to back, without gaps or overlaps', () => {
    const timeline = zoneTimeline('Europe/Warsaw');
    let date = '2026-03-27';
    for (let index = 0; index < 5; index += 1) {
      const next = addDays(date, 1);
      assert.equal(buildLocalDay(date, timeline).endMs, buildLocalDay(next, timeline).startMs);
      date = next;
    }
  });
});

describe('startOfLocalDay', () => {
  it('finds local midnight east and west of Greenwich', () => {
    assert.equal(iso(startOfLocalDay('2026-11-18', 'Pacific/Kiritimati')), '2026-11-17T10:00:00.000Z');
    assert.equal(iso(startOfLocalDay('2026-11-18', 'Pacific/Pago_Pago')), '2026-11-18T11:00:00.000Z');
  });
});

describe('zoneTimeline', () => {
  it('applies each earlier zone until its instant, then the current zone', () => {
    const timeline = zoneTimeline('Asia/Tokyo', [
      { untilUtc: '2026-11-01T00:00:00Z', timeZone: 'Europe/Warsaw' },
      { untilUtc: '2026-11-10T00:00:00Z', timeZone: 'America/New_York' },
    ]);
    assert.equal(timeline.zoneAt(Date.parse('2026-10-31T23:59:00Z')), 'Europe/Warsaw');
    assert.equal(timeline.zoneAt(Date.parse('2026-11-01T00:00:00Z')), 'America/New_York');
    assert.equal(timeline.zoneAt(Date.parse('2026-11-10T00:00:00Z')), 'Asia/Tokyo');
    assert.equal(timeline.hasChanges, true);
  });

  it('rejects invalid zones, instants without "Z" and unordered changes', () => {
    assert.throws(() => zoneTimeline('Mars/Base'), ValidationError);
    assert.throws(() => zoneTimeline('UTC', [{ untilUtc: '2026-11-01T00:00:00+01:00', timeZone: 'UTC' }]), ValidationError);
    assert.throws(() => zoneTimeline('UTC', [{ untilUtc: '2026-11-01T00:00:00Z', timeZone: 'Nowhere/City' }]), ValidationError);
    assert.throws(
      () =>
        zoneTimeline('UTC', [
          { untilUtc: '2026-11-02T00:00:00Z', timeZone: 'Europe/Warsaw' },
          { untilUtc: '2026-11-01T00:00:00Z', timeZone: 'Europe/Paris' },
        ]),
      ValidationError,
    );
  });

  it('rejects dates that do not exist', () => {
    assert.throws(() => buildLocalDay('2026-02-30', zoneTimeline('UTC')), ValidationError);
    assert.throws(() => buildLocalDay('18.11.2026', zoneTimeline('UTC')), ValidationError);
  });
});

describe('timeZoneChangesFrom', () => {
  it('derives the zone history from the zones recorded with events', () => {
    const stamps = [
      createZonedTimestamp('2026-11-12T08:00:00Z', 'America/New_York'),
      createZonedTimestamp('2026-11-01T08:00:00Z', 'Europe/Warsaw'),
      createZonedTimestamp('2026-11-05T08:00:00Z', 'Europe/Warsaw'),
      createZonedTimestamp('2026-11-10T08:00:00Z', 'America/New_York'),
    ];
    assert.deepEqual(timeZoneChangesFrom(stamps), {
      timeZone: 'America/New_York',
      timeZoneChanges: [{ untilUtc: '2026-11-10T08:00:00.000Z', timeZone: 'Europe/Warsaw' }],
    });
    assert.deepEqual(timeZoneChangesFrom([]), { timeZone: null, timeZoneChanges: [] });
  });

  it('keeps one change when two zones are recorded at the same instant, so the result stays valid', () => {
    const result = timeZoneChangesFrom([
      createZonedTimestamp('2026-11-01T08:00:00Z', 'Europe/Warsaw'),
      createZonedTimestamp('2026-11-02T08:00:00Z', 'Europe/Paris'),
      createZonedTimestamp('2026-11-02T08:00:00Z', 'Europe/Berlin'),
    ]);
    assert.equal(result.timeZoneChanges.length, 1);
    assert.doesNotThrow(() => zoneTimeline(result.timeZone as string, result.timeZoneChanges));
  });
});
