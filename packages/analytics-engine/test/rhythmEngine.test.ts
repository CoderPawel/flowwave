import assert from 'node:assert/strict';
import { describe, it } from 'node:test';
import { ENERGY_ESTIMATE_DISCLAIMER, ValidationError } from '@flowwave/core';
import {
  RHYTHM_CALCULATION_VERSION,
  RHYTHM_V1,
  analyzeRhythm,
  type RhythmAnalysis,
  type RhythmBucket,
  type RhythmDeviceUsage,
  type RhythmInputs,
  type RhythmRequest,
  type RhythmValue,
} from '../src/index.js';
import { ratingToPoints, round } from '../src/rhythm/stats.js';
import {
  SYNTHETIC_NOTICE,
  addLocalDays,
  at,
  categorySeconds,
  emptyInputs,
  local,
  localMs,
  syntheticCheckIns,
  syntheticPerson,
} from './fixtures/syntheticRhythm.js';

const ZONE = 'Europe/Warsaw';
const DATE = '2026-11-18';
const END_OF_DAY = '2026-11-18T23:00:00Z';
const request = (overrides: Partial<RhythmRequest> = {}): RhythmRequest => ({ localDate: DATE, timeZone: ZONE, asOf: END_OF_DAY, ...overrides });

function bucket(analysis: RhythmAnalysis, localTime: string, occurrence = 0): RhythmBucket {
  const found = analysis.buckets.filter((item) => item.localTime === localTime)[occurrence];
  assert.ok(found, `no bucket at ${localTime}`);
  return found;
}

function points(value: RhythmValue): number {
  assert.equal(value.status, 'computed', JSON.stringify(value));
  return value.status === 'computed' ? value.value : NaN;
}

function factorOf(value: RhythmValue, id: string) {
  return value.status === 'computed' ? value.factors.find((item) => item.id === id) : undefined;
}

/** 20 days of check-ins at 09:00 and 11:00 rating everything 7, unless a plan is given. */
function checkInHistory(plan = [{ time: '09:00', energy: 7 }, { time: '11:00', energy: 7 }], days = 20, skip: number[] = []): RhythmInputs {
  return { ...emptyInputs(), checkIns: syntheticCheckIns(DATE, days, plan, ZONE, skip) };
}

function nights(fromDaysBack: number, toDaysBack: number, start: string, end: string, durationOverride?: Record<number, [string, string]>): RhythmInputs['sleepSessions'] {
  const sessions: RhythmInputs['sleepSessions'][number][] = [];
  for (let back = fromDaysBack; back >= toDaysBack; back -= 1) {
    const date = addLocalDays(DATE, -back);
    const [from, until] = durationOverride?.[back] ?? [start, end];
    const startDate = from >= '12:00' ? addLocalDays(date, -1) : date;
    sessions.push({ start: local(startDate, from, ZONE), end: local(date, until, ZONE), awakeMinutes: null });
  }
  return sessions;
}

function usageDay(date: string, read: (localTime: string) => { screen: number; switches: number; video?: number }): RhythmDeviceUsage[] {
  const result: RhythmDeviceUsage[] = [];
  const start = localMs(date, 0, ZONE);
  const end = localMs(addLocalDays(date, 1), 0, ZONE);
  for (let ms = start; ms < end; ms += 1_800_000) {
    const stamp = at(ms, ZONE);
    const minutes = (((ms / 60_000 + stamp.utcOffsetMinutes) % 1440) + 1440) % 1440;
    const time = `${String(Math.floor(minutes / 60)).padStart(2, '0')}:${String(minutes % 60).padStart(2, '0')}`;
    const value = read(time);
    result.push({
      bucketStart: stamp,
      measurement: {
        status: 'present',
        screenOnSeconds: value.screen,
        unlockCount: 1,
        appSwitchCount: value.switches,
        categorySeconds: categorySeconds({ work: value.screen - (value.video ?? 0), video: value.video ?? 0 }),
      },
    });
  }
  return result;
}

function usageHistory(days: number, screen = 600, switches = 10): RhythmDeviceUsage[] {
  return Array.from({ length: days }, (_, offset) => usageDay(addLocalDays(DATE, offset - days), () => ({ screen, switches }))).flat();
}

describe('the synthetic fixture', () => {
  it('is marked as synthetic', () => {
    assert.match(SYNTHETIC_NOTICE, /SYNTHETIC/);
  });
});

describe('minimum data', () => {
  it('computes nothing with check-ins on fewer than 14 of the last 28 days, and says how many days are missing', () => {
    const analysis = analyzeRhythm(request(), checkInHistory(undefined, 13));
    assert.equal(analysis.status, 'insufficient_data');
    assert.equal(analysis.checkInDays, 13);
    assert.equal(analysis.checkInDaysNeeded, 1);
    for (const item of analysis.buckets) {
      for (const kind of ['energy', 'focus', 'overload'] as const) {
        assert.deepEqual(item[kind], { status: 'insufficient_data', reasons: ['too_few_check_in_days'] });
        assert.ok(!('value' in item[kind]), 'no value may be invented');
      }
      assert.equal(item.confidence, null);
      assert.equal(item.state, null);
    }
    assert.equal(analysis.confidence.score, null);
    assert.equal(analysis.confidence.level, null);
    assert.deepEqual(Object.values(analysis.windows).map((entry) => entry.windows.length), [0, 0, 0, 0]);
    assert.match(analysis.metadata.explanation, /1 more days are needed/);
    assert.equal(analysis.curves.energy.metadata.inputCoverage.present, 0);
  });

  it('starts computing at exactly 14 days with check-ins', () => {
    const analysis = analyzeRhythm(request(), checkInHistory(undefined, 14));
    assert.equal(analysis.status, 'computed');
    assert.equal(analysis.checkInDaysNeeded, 0);
  });

  it('only counts days before the analyzed day, inside the last 28 days', () => {
    const inputs = checkInHistory(undefined, 40, Array.from({ length: 27 }, (_, index) => index + 1));
    const analysis = analyzeRhythm(request(), inputs);
    assert.equal(analysis.checkInDays, 1);
  });

  it('leaves times of day without nearby check-ins empty instead of filling them in', () => {
    const analysis = analyzeRhythm(request(), checkInHistory());
    assert.deepEqual(bucket(analysis, '03:00').energy, { status: 'insufficient_data', reasons: ['too_few_check_ins_near_this_time'] });
    // 09:00 is slot 18 and 11:00 slot 22; with a 3-slot window, slots 15 to 25 have support.
    assert.equal(bucket(analysis, '07:00').energy.status, 'insufficient_data');
    assert.equal(bucket(analysis, '07:30').energy.status, 'computed');
    assert.equal(bucket(analysis, '12:30').energy.status, 'computed');
    assert.equal(bucket(analysis, '13:00').energy.status, 'insufficient_data');
  });

  it('needs check-ins from at least two days near a time of day', () => {
    const inputs = checkInHistory([{ time: '09:00', energy: 7 }], 20);
    const oneDay = syntheticCheckIns(DATE, 1, [{ time: '18:00', energy: 7 }], ZONE);
    oneDay.push(...syntheticCheckIns(DATE, 1, [{ time: '18:30', energy: 7 }, { time: '19:00', energy: 7 }], ZONE));
    const analysis = analyzeRhythm(request(), { ...inputs, checkIns: [...inputs.checkIns, ...oneDay] });
    assert.equal(bucket(analysis, '18:30').energy.status, 'insufficient_data');
  });

  it('reports a rating kind that was never given separately from too few check-ins', () => {
    const analysis = analyzeRhythm(request(), checkInHistory([{ time: '09:00', energy: 7, focus: null, overload: 4 } as never]));
    assert.deepEqual(bucket(analysis, '09:00').focus, { status: 'insufficient_data', reasons: ['no_rating_of_this_kind'] });
    assert.equal(bucket(analysis, '09:00').overload.status, 'computed');
    assert.match(analysis.curves.focus.metadata.explanation, /no ratings of this kind/);
  });
});

describe('energy curve', () => {
  it('is the weighted median of the person’s own ratings near that time of day', () => {
    const plan = [
      { time: '09:00', energy: 7 },
      { time: '10:00', energy: 3 },
    ];
    const analysis = analyzeRhythm(request(), checkInHistory(plan));
    // Slot 18 (09:00): 20 ratings of 7 with weight 4 against 20 ratings of 3 with weight 2.
    assert.equal(points(bucket(analysis, '09:00').energy), round(ratingToPoints(7), 1));
    // Slot 20 (10:00): ratings of 3 at distance 0 outweigh ratings of 7 at distance 2.
    assert.equal(points(bucket(analysis, '10:00').energy), round(ratingToPoints(3), 1));
    // Slot 19 (09:30): both at distance 1, equal weight, so the median is between them.
    assert.equal(points(bucket(analysis, '09:30').energy), round((ratingToPoints(7) + ratingToPoints(3)) / 2, 1));
    const rhythm = factorOf(bucket(analysis, '09:00').energy, 'personal_rhythm');
    assert.deepEqual(rhythm?.detail, { typical: 66.7, checkIns: 40, days: 20 });
    assert.equal(rhythm?.direction, 'neutral');
  });

  const sleepCases: [string, [string, string], number][] = [
    ['two hours shorter', ['23:00', '05:00'], -10],
    ['four hours shorter, capped', ['23:00', '03:00'], -15],
    ['three hours longer, capped', ['23:00', '10:00'], 5],
    ['one hour longer', ['23:00', '08:00'], 2.5],
  ];
  for (const [name, night, effect] of sleepCases) {
    it(`moves with last night's sleep compared with the 28-day median: ${name}`, () => {
      const inputs = { ...checkInHistory(), sleepSessions: nights(20, 0, '23:00', '07:00', { 0: night }) };
      const analysis = analyzeRhythm(request(), inputs);
      const factor = factorOf(bucket(analysis, '09:00').energy, 'sleep_duration');
      assert.equal(factor?.effect, effect);
      assert.equal(factor?.detail.usualMinutes, 480);
      assert.equal(points(bucket(analysis, '09:00').energy), round(ratingToPoints(7) + effect + (factorOf(bucket(analysis, '09:00').energy, 'sleep_timing')?.effect ?? 0), 1));
      assert.deepEqual(
        analysis.factors.map((item) => item.id),
        ['sleep_duration', 'sleep_timing'],
      );
    });
  }

  it('lowers energy when sleep timing moves more than an hour from the usual midpoint', () => {
    const inputs = { ...checkInHistory(), sleepSessions: nights(20, 0, '23:00', '07:00', { 0: ['02:00', '10:00'] }) };
    const analysis = analyzeRhythm(request(), inputs);
    const timing = factorOf(bucket(analysis, '09:00').energy, 'sleep_timing');
    // Midpoint 06:00 instead of 03:00: 180 minutes, 120 beyond the tolerance, 4 × 2.5 points.
    assert.equal(timing?.effect, -10);
    assert.equal(timing?.detail.midpointShiftMinutes, 180);
    assert.equal(factorOf(bucket(analysis, '09:00').energy, 'sleep_duration')?.effect, 0);
  });

  it('keeps the sleep baseline steady when one night is extreme', () => {
    const inputs = { ...checkInHistory(), sleepSessions: nights(20, 1, '23:00', '07:00', { 5: ['20:00', '10:00'] }) };
    const analysis = analyzeRhythm(request(), inputs);
    assert.equal(analysis.baselines.sleepDurationMinutes.median28, 480);
    assert.equal(analysis.baselines.sleepDurationMinutes.median7, 480);
    assert.equal(analysis.baselines.sleepDurationMinutes.count28, 20);
  });

  it('adds no sleep factor and lists sleep as missing when there is no sleep data', () => {
    const analysis = analyzeRhythm(request(), checkInHistory());
    assert.equal(factorOf(bucket(analysis, '09:00').energy, 'sleep_duration'), undefined);
    assert.deepEqual(analysis.factors, []);
    assert.ok(analysis.missingInputs.some((item) => item.input === 'sleepSessions' && item.reason === 'not_recorded'));
    assert.equal(analysis.baselines.sleepDurationMinutes.median28, null);
  });

  it("follows today's check-in and lets its pull halve every three hours", () => {
    const history = checkInHistory();
    const inputs = { ...history, checkIns: [...history.checkIns, { at: local(DATE, '09:00', ZONE), energy: 4, focus: 7, overload: 7 }] };
    const analysis = analyzeRhythm(request(), inputs);
    const typical = ratingToPoints(7);
    const residual = ratingToPoints(4) - typical;
    // Effects are rounded to 0.1 point before they are added, so the listed factors sum to the value.
    assert.equal(points(bucket(analysis, '09:00').energy), round(typical + round(residual * 0.5 ** (15 / 180), 1), 1));
    assert.equal(points(bucket(analysis, '10:30').energy), round(typical + round(residual * 0.5 ** (105 / 180), 1), 1));
    assert.equal(points(bucket(analysis, '08:30').energy), round(typical, 1), 'buckets before the check-in are unchanged');
    assert.equal(factorOf(bucket(analysis, '10:30').energy, 'todays_check_in')?.detail.rating, 4);
  });

  it('lists caffeine, meals and exercise as neutral context only', () => {
    const inputs = {
      ...checkInHistory(),
      caffeine: [{ at: local(DATE, '08:00', ZONE) }],
      meals: [{ at: local(DATE, '09:45', ZONE) }],
      exercise: [{ start: local(DATE, '07:00', ZONE), end: local(DATE, '07:30', ZONE) }],
    };
    const analysis = analyzeRhythm(request(), inputs);
    const value = bucket(analysis, '10:00').energy;
    for (const id of ['caffeine', 'meal', 'exercise']) {
      assert.deepEqual([factorOf(value, id)?.direction, factorOf(value, id)?.effect], ['neutral', 0], id);
    }
    assert.equal(points(value), round(ratingToPoints(7), 1));
    assert.equal(factorOf(bucket(analysis, '11:30').energy, 'caffeine'), undefined, 'more than three hours later');
  });
});

describe('focus curve', () => {
  it('rises at usual focus session times', () => {
    const sessions = (days: number) =>
      Array.from({ length: days }, (_, offset) => {
        const date = addLocalDays(DATE, -(offset + 1));
        return { start: local(date, '09:30', ZONE), end: local(date, '10:30', ZONE) };
      });
    const usual = analyzeRhythm(request(), { ...checkInHistory(), focusSessions: sessions(10) });
    assert.equal(factorOf(bucket(usual, '09:00').focus, 'usual_focus_time')?.effect, 5);
    assert.equal(points(bucket(usual, '09:00').focus), round(ratingToPoints(7) + 5, 1));
    assert.equal(factorOf(bucket(usual, '11:30').focus, 'usual_focus_time'), undefined);
    const rare = analyzeRhythm(request(), { ...checkInHistory(), focusSessions: sessions(6) });
    assert.equal(factorOf(bucket(rare, '09:00').focus, 'usual_focus_time'), undefined, '6 of 28 days is below a quarter');
  });

  it("rises during today's focus session and falls with unusual app switching and attention-heavy apps", () => {
    const today = usageDay(DATE, (time) =>
      time === '09:30' || time === '10:00' ? { screen: 1800, switches: 60, video: 1800 } : { screen: 600, switches: 10 },
    );
    const inputs = {
      ...checkInHistory(),
      deviceUsage: [...usageHistory(20), ...today],
      focusSessions: [{ start: local(DATE, '10:00', ZONE), end: local(DATE, '10:30', ZONE) }],
    };
    const analysis = analyzeRhythm(request(), inputs);
    const focus = bucket(analysis, '10:00').focus;
    assert.equal(factorOf(focus, 'focus_session')?.effect, 5);
    // 120 switches in the last hour against a usual 20 with no spread: score 3, so (3 − 1) × 5 points.
    assert.deepEqual([factorOf(focus, 'context_switching')?.effect, factorOf(focus, 'context_switching')?.detail.score], [-10, 3]);
    assert.equal(factorOf(focus, 'communication_social_video_games_share')?.effect, -5);
    assert.equal(points(focus), round(ratingToPoints(7) + 5 - 10 - 5, 1));
    assert.equal(factorOf(bucket(analysis, '11:30').focus, 'context_switching')?.effect, 0);
  });

  it('uses today’s data only for half hours that have already ended', () => {
    const inputs = { ...checkInHistory(), deviceUsage: [...usageHistory(20), ...usageDay(DATE, () => ({ screen: 1800, switches: 80 }))] };
    const analysis = analyzeRhythm(request({ asOf: '2026-11-18T09:00:00Z' }), inputs);
    assert.equal(bucket(analysis, '09:30').observed, true);
    assert.ok(factorOf(bucket(analysis, '09:30').focus, 'context_switching'));
    assert.equal(bucket(analysis, '10:00').observed, false);
    assert.equal(factorOf(bucket(analysis, '10:00').focus, 'context_switching'), undefined);
  });
});

describe('overload curve', () => {
  const plan = [
    { time: '09:00', energy: 7, overload: 3 },
    { time: '11:00', energy: 7, overload: 3 },
  ];

  function heartRate(date: string, from: number, until: number, bpm: number): RhythmInputs['heartRate'] {
    const records: RhythmInputs['heartRate'][number][] = [];
    for (let minutes = from; minutes < until; minutes += 5) {
      records.push({ start: at(localMs(date, minutes, ZONE), ZONE), end: at(localMs(date, minutes + 5, ZONE), ZONE), avgBpm: bpm, sampleCount: 5 });
    }
    return records;
  }

  function wearableHistory(): Pick<RhythmInputs, 'heartRate' | 'restingHeartRate'> {
    const heart: RhythmInputs['heartRate'][number][] = [];
    const resting: RhythmInputs['restingHeartRate'][number][] = [];
    for (let back = 20; back >= 1; back -= 1) {
      const date = addLocalDays(DATE, -back);
      heart.push(...heartRate(date, 420, 1320, 69));
      heart.push(...heartRate(date, 420, 1320, 71));
      resting.push({ at: local(date, '07:00', ZONE), bpm: 60 });
    }
    return { heartRate: heart, restingHeartRate: resting };
  }

  it('rises with screen time and app switching above the person’s usual at that time, and with a long stretch without a break', () => {
    const today = usageDay(DATE, (time) => (time >= '06:00' ? { screen: 1800, switches: 60 } : { screen: 0, switches: 0 }));
    const analysis = analyzeRhythm(request(), { ...checkInHistory(plan), deviceUsage: [...usageHistory(20), ...today] });
    const value = bucket(analysis, '10:00').overload;
    assert.equal(factorOf(value, 'screen_time')?.effect, 7.5);
    assert.equal(factorOf(value, 'context_switching')?.effect, 7.5);
    assert.deepEqual(factorOf(value, 'time_since_break')?.detail, { minutes: 240, atLeast: 'yes' });
    assert.equal(factorOf(value, 'time_since_break')?.effect, 15);
    assert.equal(points(value), round(ratingToPoints(3) + 30, 1));
  });

  it('resets the time since the last break after a rest, meal or a quiet half hour', () => {
    const today = usageDay(DATE, (time) => (time >= '06:00' ? { screen: 1800, switches: 60 } : { screen: 0, switches: 0 }));
    const analysis = analyzeRhythm(request(), {
      ...checkInHistory(plan),
      deviceUsage: [...usageHistory(20), ...today],
      rest: [{ start: local(DATE, '09:30', ZONE), end: local(DATE, '09:45', ZONE) }],
    });
    assert.deepEqual(factorOf(bucket(analysis, '10:00').overload, 'time_since_break')?.detail, { minutes: 30, atLeast: 'no' });
    assert.equal(factorOf(bucket(analysis, '10:00').overload, 'time_since_break')?.effect, 0);
  });

  it('does not guess the time since a break when phone usage is missing', () => {
    const analysis = analyzeRhythm(request(), checkInHistory(plan));
    assert.equal(factorOf(bucket(analysis, '10:00').overload, 'time_since_break'), undefined);
  });

  it('reads heart rate above the resting baseline as load, except while exercising or walking', () => {
    const base = { ...checkInHistory(plan), ...wearableHistory() };
    const calm = analyzeRhythm(request(), { ...base, heartRate: [...base.heartRate, ...heartRate(DATE, 540, 660, 95)] });
    const heart = factorOf(bucket(calm, '10:00').overload, 'heart_rate_vs_resting');
    assert.equal(heart?.direction, 'raised');
    assert.equal(heart?.detail.restingBpm, 60);
    assert.equal(heart?.detail.percentAboveResting, 58);

    const exercising = analyzeRhythm(request(), {
      ...base,
      heartRate: [...base.heartRate, ...heartRate(DATE, 540, 660, 95)],
      exercise: [{ start: local(DATE, '10:00', ZONE), end: local(DATE, '10:30', ZONE) }],
    });
    assert.equal(factorOf(bucket(exercising, '10:00').overload, 'heart_rate_vs_resting'), undefined);
    assert.equal(factorOf(bucket(exercising, '10:30').overload, 'heart_rate_vs_resting'), undefined, 'the half hour after exercise too');

    const walking = analyzeRhythm(request(), {
      ...base,
      heartRate: [...base.heartRate, ...heartRate(DATE, 540, 660, 95)],
      steps: [{ start: local(DATE, '10:00', ZONE), end: local(DATE, '11:00', ZONE), count: 4000 }],
    });
    assert.equal(factorOf(bucket(walking, '10:00').overload, 'heart_rate_vs_resting'), undefined);
  });

  it('needs resting heart rate on at least three days before comparing with it', () => {
    const base = { ...checkInHistory(plan), ...wearableHistory() };
    const analysis = analyzeRhythm(request(), { ...base, restingHeartRate: base.restingHeartRate.slice(0, 2) });
    assert.equal(factorOf(bucket(analysis, '10:00').overload, 'heart_rate_vs_resting'), undefined);
  });

  it('reports phone usage withdrawn by the user as missing with its reason, without screen factors', () => {
    const missing: RhythmDeviceUsage[] = usageHistory(21).map((item) => ({ bucketStart: item.bucketStart, measurement: { status: 'missing', reason: 'no_consent' } }));
    const analysis = analyzeRhythm(request(), { ...checkInHistory(plan), deviceUsage: missing });
    assert.equal(factorOf(bucket(analysis, '10:00').overload, 'screen_time'), undefined);
    assert.deepEqual(analysis.missingInputs.find((item) => item.input === 'deviceUsage'), { input: 'deviceUsage', reason: 'no_consent' });
    assert.ok(analysis.curves.overload.metadata.limitations.includes('No phone usage data (no consent).'));
  });
});

describe('windows on a synthetic person', () => {
  const person = syntheticPerson({ localDate: DATE });
  const morning = analyzeRhythm(request({ asOf: '2026-11-18T11:00:00Z' }), person);

  const localRange = (window: { start: { utc: string }; end: { utc: string } }): string =>
    `${bucketTime(morning, window.start.utc)}–${bucketTime(morning, window.end.utc, true)}`;

  it('finds READY and FLOW in the morning, when this person rates energy and focus highest', () => {
    assert.ok(morning.windows.ready.windows.length > 0);
    const flow = morning.windows.flow.windows.find((window) => window.start.utc <= '2026-11-18T08:00:00.000Z' && window.end.utc > '2026-11-18T08:00:00.000Z');
    assert.ok(flow, `no FLOW window around 09:00: ${morning.windows.flow.windows.map(localRange).join(', ')}`);
    assert.equal(flow.basis, 'observed');
    assert.equal(bucket(morning, '09:00').state, 'flow');
  });

  it('finds a typical recovery window in the afternoon low, after the calculation time', () => {
    const recovery = morning.windows.recovery.windows.find((window) => window.start.utc >= '2026-11-18T12:30:00.000Z');
    assert.ok(recovery, `no afternoon recovery window: ${morning.windows.recovery.windows.map(localRange).join(', ')}`);
    assert.equal(recovery.basis, 'typical');
    assert.ok(recovery.confidence >= RHYTHM_V1.windows.minConfidence);
  });

  it('finds no OVERDRIVE on an ordinary day, but does on a day of unusual load', () => {
    assert.equal(morning.windows.overdrive.windows.length, 0);
    const heavy: RhythmInputs = {
      ...person,
      deviceUsage: [
        ...person.deviceUsage.filter((item) => Date.parse(item.bucketStart.utc) < localMs(DATE, 0, ZONE)),
        ...usageDay(DATE, (time) => (time >= '07:00' ? { screen: 1800, switches: 90, video: 900 } : { screen: 0, switches: 0 })),
      ],
      checkIns: [...person.checkIns, { at: local(DATE, '10:00', ZONE), energy: 4, focus: 3, overload: 10 }],
      rest: person.rest.filter((item) => Date.parse(item.start.utc) < localMs(DATE, 0, ZONE)),
      meals: person.meals.filter((item) => Date.parse(item.at.utc) < localMs(DATE, 0, ZONE)),
    };
    const analysis = analyzeRhythm(request({ asOf: '2026-11-18T13:00:00Z' }), heavy);
    const [overdrive] = analysis.windows.overdrive.windows;
    assert.ok(overdrive, 'expected an OVERDRIVE period');
    assert.ok(overdrive.durationMinutes >= 90);
    assert.ok(overdrive.factors.some((item) => item.id === 'todays_check_in' && item.direction === 'raised'));
    assert.match(analysis.windows.overdrive.metadata.limitations.join(' '), /not your health/);
  });

  it('has high confidence with complete data and lower confidence without a wearable or phone usage', () => {
    assert.equal(morning.confidence.level, 'high');
    const sparse = analyzeRhythm(request({ asOf: '2026-11-18T11:00:00Z' }), syntheticPerson({ localDate: DATE, wearable: false, phoneUsage: false }));
    assert.ok((sparse.confidence.score as number) < (morning.confidence.score as number));
    assert.equal(sparse.confidence.components.history, morning.confidence.components.history);
    const { checkInSupport, history, todaySignals } = morning.confidence.components;
    const weights = RHYTHM_V1.confidence.weights;
    const expected = weights.checkInSupport * (checkInSupport as number) + weights.history * history + weights.todaySignals * (todaySignals as number);
    assert.ok(Math.abs((morning.confidence.score as number) - expected) <= 0.011);
  });
});

function bucketTime(analysis: RhythmAnalysis, utc: string, end = false): string {
  const found = analysis.buckets.find((item) => (end ? item.end.utc : item.start.utc) === utc);
  return found ? (end ? `${found.localTime}+30` : found.localTime) : utc;
}

describe('time zones and daylight saving', () => {
  it('analyzes the 23-hour day when clocks go forward, with the usual rhythm at the same local times', () => {
    const date = '2026-03-29';
    const analysis = analyzeRhythm(
      { localDate: date, timeZone: ZONE, asOf: '2026-03-29T22:00:00Z' },
      syntheticPerson({ localDate: date, includeToday: false }),
    );
    assert.equal(analysis.buckets.length, 46);
    assert.equal(analysis.day.lengthMinutes, 1380);
    assert.equal(analysis.day.offsetChanged, true);
    assert.ok(points(bucket(analysis, '09:00').energy) > 60, 'morning energy stays in the morning after the change');
    assert.ok(analysis.metadata.limitations.some((text) => text.includes('23 hours')));
    assert.equal(analysis.buckets.find((item) => item.localTime === '02:00'), undefined);
  });

  it('analyzes the 25-hour day when clocks go back and estimates both repeated half hours', () => {
    const date = '2026-10-25';
    const analysis = analyzeRhythm(
      { localDate: date, timeZone: ZONE, asOf: '2026-10-25T23:00:00Z' },
      syntheticPerson({ localDate: date, includeToday: false }),
    );
    assert.equal(analysis.buckets.length, 50);
    assert.equal(analysis.day.lengthMinutes, 1500);
    assert.deepEqual(bucket(analysis, '02:00', 0).energy, bucket(analysis, '02:00', 1).energy);
    assert.notEqual(bucket(analysis, '02:00', 0).start.utc, bucket(analysis, '02:00', 1).start.utc);
  });

  it('keeps the rhythm on local time after travel and labels every half hour where the person was', () => {
    const inputs = syntheticPerson({ localDate: DATE, includeToday: false });
    const analysis = analyzeRhythm(
      {
        localDate: DATE,
        timeZone: 'America/New_York',
        timeZoneChanges: [{ untilUtc: '2026-11-18T10:00:00Z', timeZone: ZONE }],
        asOf: '2026-11-19T05:00:00Z',
      },
      inputs,
    );
    assert.equal(analysis.day.timeZoneChanged, true);
    assert.equal(analysis.buckets.length, 60);
    const newYorkMorning = analysis.buckets.find((item) => item.start.timeZone === 'America/New_York' && item.localTime === '09:00');
    assert.ok(newYorkMorning);
    assert.equal(newYorkMorning.start.utc, '2026-11-18T14:00:00.000Z');
    assert.ok(points(newYorkMorning.energy) > 60);
    assert.ok(analysis.metadata.limitations.some((text) => text.includes('time zone changed')));
  });

  it('returns an explained empty result for a day skipped by a zone change', () => {
    const analysis = analyzeRhythm({ localDate: '2011-12-30', timeZone: 'Pacific/Apia', asOf: '2012-01-01T00:00:00Z' }, emptyInputs());
    assert.equal(analysis.buckets.length, 0);
    assert.equal(analysis.status, 'insufficient_data');
    assert.match(analysis.curves.energy.metadata.explanation, /did not exist in local time/);
    assert.deepEqual(analysis.curves.energy.metadata.inputCoverage, { expected: 1, present: 0, ratio: 0 });
  });
});

describe('purity and boundaries', () => {
  const person = syntheticPerson({ localDate: DATE });
  const req = request({ asOf: '2026-11-18T12:00:00Z' });

  it('gives the same result for the same inputs, in any order', () => {
    const first = analyzeRhythm(req, person);
    assert.deepEqual(analyzeRhythm(req, person), first);
    const reversed = Object.fromEntries(Object.entries(person).map(([key, values]) => [key, [...(values as unknown[])].reverse()])) as unknown as RhythmInputs;
    assert.deepEqual(analyzeRhythm(req, reversed), first);
  });

  it('ignores everything after the calculation time', () => {
    const later = {
      ...person,
      checkIns: [...person.checkIns, { at: local(DATE, '20:00', ZONE), energy: 1, focus: 1, overload: 10 }],
      sleepSessions: [...person.sleepSessions, { start: local(DATE, '22:00', ZONE), end: local(addLocalDays(DATE, 1), '06:00', ZONE), awakeMinutes: null }],
    };
    assert.deepEqual(analyzeRhythm(req, later), analyzeRhythm(req, person));
  });

  it('never lets the analyzed day shape its own baselines', () => {
    const changed = {
      ...person,
      sleepSessions: person.sleepSessions.map((session) =>
        session.end.utc.startsWith(DATE) ? { ...session, end: local(DATE, '11:00', ZONE) } : session,
      ),
    };
    assert.deepEqual(analyzeRhythm(req, changed).baselines, analyzeRhythm(req, person).baselines);
  });

  it('does not change its inputs', () => {
    const copy = JSON.parse(JSON.stringify(person)) as RhythmInputs;
    analyzeRhythm(req, person);
    assert.deepEqual(person, copy);
  });

  it('reports why empty inputs are missing, using the caller’s reason when given', () => {
    const analysis = analyzeRhythm(request({ unavailable: { heartRate: 'no_consent', steps: 'no_consent' } }), {
      ...checkInHistory(),
      steps: [{ start: local(DATE, '08:00', ZONE), end: local(DATE, '09:00', ZONE), count: 100 }],
    });
    assert.deepEqual(analysis.missingInputs.find((item) => item.input === 'heartRate'), { input: 'heartRate', reason: 'no_consent' });
    assert.equal(analysis.missingInputs.find((item) => item.input === 'steps'), undefined, 'present data wins over the reason');
    assert.equal(analysis.missingInputs.find((item) => item.input === 'caffeine')?.reason, 'not_recorded');
  });

  it('rejects malformed requests', () => {
    assert.throws(() => analyzeRhythm(request({ asOf: '2026-11-18T12:00:00' }), emptyInputs()), ValidationError);
    assert.throws(() => analyzeRhythm(request({ localDate: '2026-13-01' }), emptyInputs()), ValidationError);
    assert.throws(() => analyzeRhythm(request({ timeZone: 'Europe/Atlantis' }), emptyInputs()), ValidationError);
    assert.throws(() => analyzeRhythm(request({ unavailable: { pulse: 'no_consent' } as never }), emptyInputs()), ValidationError);
  });
});

describe('every output explains itself', () => {
  const analyses = [
    analyzeRhythm(request({ asOf: '2026-11-18T11:00:00Z' }), syntheticPerson({ localDate: DATE })),
    analyzeRhythm(request(), checkInHistory(undefined, 5)),
    analyzeRhythm(request(), emptyInputs()),
  ];
  const outputs = (analysis: RhythmAnalysis) => [
    ['analysis', analysis.metadata],
    ['energy curve', analysis.curves.energy.metadata],
    ['focus curve', analysis.curves.focus.metadata],
    ['overload curve', analysis.curves.overload.metadata],
    ['READY windows', analysis.windows.ready.metadata],
    ['FLOW windows', analysis.windows.flow.metadata],
    ['recovery windows', analysis.windows.recovery.metadata],
    ['OVERDRIVE periods', analysis.windows.overdrive.metadata],
    ['confidence', analysis.confidence.metadata],
  ] as const;

  it('includes input coverage, calculation version, explanation and limitations', () => {
    for (const analysis of analyses) {
      for (const [name, metadata] of outputs(analysis)) {
        assert.equal(metadata.calculationVersion, RHYTHM_CALCULATION_VERSION, name);
        assert.ok(metadata.inputCoverage.expected >= 1, name);
        assert.ok(metadata.inputCoverage.present <= metadata.inputCoverage.expected, name);
        assert.ok(metadata.explanation.trim().length > 0, name);
        assert.ok(metadata.limitations.length > 0, name);
      }
      assert.equal(analysis.disclaimer, ENERGY_ESTIMATE_DISCLAIMER);
    }
  });

  it('counts computed half hours as the coverage of each curve', () => {
    const [analysis] = analyses as [RhythmAnalysis];
    const computed = analysis.buckets.filter((item) => item.energy.status === 'computed').length;
    assert.deepEqual(analysis.curves.energy.metadata.inputCoverage, { expected: analysis.buckets.length, present: computed, ratio: computed / analysis.buckets.length });
    assert.deepEqual(analysis.confidence.metadata.inputCoverage, { expected: 11, present: 11, ratio: 1 });
  });

  it('never uses diagnostic or clinical wording', () => {
    const forbidden = /diagnos|symptom|disorder|treatment|therapy|abnormal|deficit|dysfunction|disease|patient/i;
    for (const analysis of analyses) {
      for (const [name, metadata] of outputs(analysis)) {
        for (const text of [metadata.explanation, ...metadata.limitations]) {
          assert.doesNotMatch(text, forbidden, `${name}: ${text}`);
        }
      }
    }
  });

  it('lists factors that add up to every value', () => {
    for (const analysis of analyses) {
      for (const item of analysis.buckets) {
        for (const kind of ['energy', 'focus', 'overload'] as const) {
          const value = item[kind];
          if (value.status !== 'computed') continue;
          const rhythm = value.factors.find((entry) => entry.id === 'personal_rhythm');
          assert.ok(rhythm, 'every value starts from the personal rhythm');
          const total = value.factors.reduce((sum, entry) => sum + entry.effect, rhythm.detail.typical as number);
          assert.equal(value.value, round(Math.min(100, Math.max(0, total)), 1), `${item.localTime} ${kind}`);
        }
      }
    }
  });

  it('lists a cause for every half hour without an estimate', () => {
    for (const analysis of analyses) {
      for (const item of analysis.buckets) {
        for (const kind of ['energy', 'focus', 'overload'] as const) {
          const value = item[kind];
          if (value.status === 'insufficient_data') assert.ok(value.reasons.length > 0);
          else assert.ok(value.value >= 0 && value.value <= 100);
        }
      }
    }
  });
});
