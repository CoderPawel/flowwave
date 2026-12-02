import assert from 'node:assert/strict';
import { describe, it } from 'node:test';
import { ValidationError } from '@flowwave/core';
import { buildLocalDay, zoneTimeline, type RhythmInputs } from '../src/index.js';
import { buildFeatureGrid, prepareInputs } from '../src/rhythm/features.js';
import { categorySeconds, emptyInputs, local } from './fixtures/syntheticRhythm.js';

const ZONE = 'Europe/Warsaw';
const AS_OF = Date.parse('2026-11-19T00:00:00Z');

function grid(inputs: RhythmInputs, zone = ZONE, date = '2026-11-18', asOf = AS_OF) {
  const timeline = zoneTimeline(zone);
  return buildFeatureGrid([buildLocalDay(date, timeline)], prepareInputs(inputs, asOf), timeline);
}

function bucketAt(result: ReturnType<typeof grid>, localTime: string) {
  const index = result.days[0]?.buckets.findIndex((bucket) => bucket.localTime === localTime) ?? -1;
  return result.features[index];
}

describe('input validation', () => {
  const at = local('2026-11-18', '09:00', ZONE);
  const cases: [string, Partial<RhythmInputs>][] = [
    ['rating below 1', { checkIns: [{ at, energy: 0, focus: null, overload: null }] }],
    ['rating above 10', { checkIns: [{ at, energy: 11, focus: null, overload: null }] }],
    ['fractional rating', { checkIns: [{ at, energy: 5.5, focus: null, overload: null }] }],
    ['naive timestamp', { checkIns: [{ at: { ...at, utc: '2026-11-18T09:00:00' }, energy: 5, focus: null, overload: null }] }],
    ['sleep ending before it starts', { sleepSessions: [{ start: at, end: local('2026-11-18', '08:00', ZONE), awakeMinutes: null }] }],
    ['empty sleep session', { sleepSessions: [{ start: at, end: at, awakeMinutes: null }] }],
    ['negative awake minutes', { sleepSessions: [{ start: local('2026-11-18', '01:00', ZONE), end: at, awakeMinutes: -1 }] }],
    ['negative steps', { steps: [{ start: at, end: local('2026-11-18', '10:00', ZONE), count: -1 }] }],
    ['heart rate out of range', { heartRate: [{ start: at, end: local('2026-11-18', '09:05', ZONE), avgBpm: 300, sampleCount: 3 }] }],
    ['heart rate without samples', { heartRate: [{ start: at, end: local('2026-11-18', '09:05', ZONE), avgBpm: 70, sampleCount: 0 }] }],
    ['resting heart rate out of range', { restingHeartRate: [{ at, bpm: 10 }] }],
    ['focus session ending before it starts', { focusSessions: [{ start: at, end: local('2026-11-18', '08:00', ZONE) }] }],
    [
      'negative screen time',
      {
        deviceUsage: [
          {
            bucketStart: at,
            measurement: { status: 'present', screenOnSeconds: -1, unlockCount: 0, appSwitchCount: 0, categorySeconds: categorySeconds({}) },
          },
        ],
      },
    ],
  ];
  for (const [name, partial] of cases) {
    it(`rejects ${name}`, () => {
      assert.throws(() => prepareInputs({ ...emptyInputs(), ...partial }, AS_OF), ValidationError);
    });
  }

  it('drops events after the calculation time and cuts intervals still running', () => {
    const prepared = prepareInputs(
      {
        ...emptyInputs(),
        checkIns: [
          { at: local('2026-11-18', '09:00', ZONE), energy: 5, focus: 5, overload: 5 },
          { at: local('2026-11-18', '13:00', ZONE), energy: 9, focus: 9, overload: 9 },
        ],
        focusSessions: [{ start: local('2026-11-18', '11:00', ZONE), end: local('2026-11-18', '13:00', ZONE) }],
        rest: [{ start: local('2026-11-18', '12:30', ZONE), end: local('2026-11-18', '13:00', ZONE) }],
        steps: [{ start: local('2026-11-18', '11:00', ZONE), end: local('2026-11-18', '13:00', ZONE), count: 100 }],
      },
      Date.parse('2026-11-18T11:00:00Z'),
    );
    assert.equal(prepared.checkIns.length, 1);
    assert.equal(new Date(prepared.focusSessions[0]?.endMs ?? 0).toISOString(), '2026-11-18T11:00:00.000Z');
    assert.equal(prepared.rest.length, 0);
    assert.equal(prepared.steps.length, 0);
  });
});

describe('bucket features', () => {
  it('splits intervals across buckets by overlap and assigns moments to their bucket', () => {
    const result = grid({
      ...emptyInputs(),
      focusSessions: [{ start: local('2026-11-18', '09:15', ZONE), end: local('2026-11-18', '10:00', ZONE) }],
      meals: [{ at: local('2026-11-18', '12:59', ZONE) }],
      caffeine: [{ at: local('2026-11-18', '13:00', ZONE) }],
    });
    assert.equal(bucketAt(result, '09:00')?.focusMinutes, 15);
    assert.equal(bucketAt(result, '09:30')?.focusMinutes, 30);
    assert.equal(bucketAt(result, '12:30')?.meals, 1);
    assert.equal(bucketAt(result, '13:00')?.caffeine, 1);
  });

  it('reports heart rate only for buckets with at least 10 measured minutes, weighted by samples', () => {
    const result = grid({
      ...emptyInputs(),
      heartRate: [
        { start: local('2026-11-18', '09:00', ZONE), end: local('2026-11-18', '09:05', ZONE), avgBpm: 60, sampleCount: 1 },
        { start: local('2026-11-18', '09:05', ZONE), end: local('2026-11-18', '09:10', ZONE), avgBpm: 90, sampleCount: 2 },
        { start: local('2026-11-18', '10:00', ZONE), end: local('2026-11-18', '10:05', ZONE), avgBpm: 70, sampleCount: 5 },
      ],
    });
    assert.equal(bucketAt(result, '09:00')?.heartRate, 80);
    assert.equal(bucketAt(result, '10:00')?.heartRate, null);
  });

  it('reports steps as an hourly rate over the covered time, never as invented zeros', () => {
    const result = grid({
      ...emptyInputs(),
      steps: [{ start: local('2026-11-18', '08:00', ZONE), end: local('2026-11-18', '09:00', ZONE), count: 1200 }],
    });
    assert.equal(bucketAt(result, '08:30')?.stepsPerHour, 1200);
    assert.equal(bucketAt(result, '09:00')?.stepsPerHour, null);
    assert.equal(result.dayFeatures[0]?.steps, 1200);
  });

  it('needs every second of a bucket measured before using phone usage, also across misaligned buckets', () => {
    const measured = (start: string) => ({
      bucketStart: local('2026-11-18', start, 'UTC'),
      measurement: { status: 'present' as const, screenOnSeconds: 600, unlockCount: 1, appSwitchCount: 10, categorySeconds: categorySeconds({ video: 600 }) },
    });
    // Kathmandu is UTC+05:45, so each local half hour overlaps two UTC-aligned usage buckets.
    const both = grid({ ...emptyInputs(), deviceUsage: [measured('04:00'), measured('04:30')] }, 'Asia/Kathmandu');
    const usage = bucketAt(both, '10:00')?.usage;
    assert.deepEqual(usage, { screenOnSeconds: 600, appSwitchCount: 10, attentionSeconds: 600 });

    const half = grid(
      {
        ...emptyInputs(),
        deviceUsage: [measured('04:00'), { bucketStart: local('2026-11-18', '04:30', 'UTC'), measurement: { status: 'missing', reason: 'no_consent' } }],
      },
      'Asia/Kathmandu',
    );
    assert.equal(bucketAt(half, '10:00')?.usage, null);
    assert.equal(bucketAt(half, '10:00')?.usageMissingReason, 'no_consent');
    assert.equal(half.dayFeatures[0]?.screenOnMinutes, null);
  });
});

describe('main sleep of a day', () => {
  it('merges sessions less than an hour apart and subtracts awake minutes', () => {
    const result = grid({
      ...emptyInputs(),
      sleepSessions: [
        { start: local('2026-11-17', '23:00', ZONE), end: local('2026-11-18', '03:00', ZONE), awakeMinutes: 20 },
        { start: local('2026-11-18', '03:45', ZONE), end: local('2026-11-18', '07:00', ZONE), awakeMinutes: null },
        { start: local('2026-11-18', '14:00', ZONE), end: local('2026-11-18', '14:30', ZONE), awakeMinutes: null },
      ],
    });
    const sleep = result.dayFeatures[0]?.sleep;
    assert.equal(sleep?.durationMinutes, 220 + 195);
    // Midpoint of 23:00–07:00 is 03:00 local.
    assert.equal(sleep?.midpointMinutes, 180);
  });

  it('counts a midpoint before midnight as negative minutes', () => {
    const result = grid({
      ...emptyInputs(),
      sleepSessions: [{ start: local('2026-11-17', '20:00', ZONE), end: local('2026-11-17', '23:00', ZONE), awakeMinutes: null }],
    });
    assert.equal(result.dayFeatures[0]?.sleep?.midpointMinutes, -150);
  });

  it('keeps the longer block when a long nap and a short night compete', () => {
    const result = grid({
      ...emptyInputs(),
      sleepSessions: [
        { start: local('2026-11-18', '02:00', ZONE), end: local('2026-11-18', '04:00', ZONE), awakeMinutes: null },
        { start: local('2026-11-18', '13:00', ZONE), end: local('2026-11-18', '16:00', ZONE), awakeMinutes: null },
      ],
    });
    assert.equal(result.dayFeatures[0]?.sleep?.durationMinutes, 180);
  });

  it('has no main sleep when nothing ended in the window, rather than a zero', () => {
    const result = grid({
      ...emptyInputs(),
      sleepSessions: [{ start: local('2026-11-18', '19:00', ZONE), end: local('2026-11-18', '20:00', ZONE), awakeMinutes: null }],
    });
    assert.equal(result.dayFeatures[0]?.sleep, null);
  });
});
