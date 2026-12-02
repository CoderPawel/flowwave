import { ENERGY_ESTIMATE_DISCLAIMER, ValidationError, createZonedTimestamp, type MissingReason, type ZonedTimestamp } from '@flowwave/core';
import { calculationMetadata, inputCoverage, type CalculationMetadata } from '../calculationMetadata.js';
import { buildHistory, type History } from './baselines.js';
import { RHYTHM_CALCULATION_VERSION, RHYTHM_V1 } from './config.js';
import { estimateDay, sleepFactors, type BucketEstimate } from './curves.js';
import { buildFeatureGrid, prepareInputs, type PreparedInputs } from './features.js';
import { addDays, buildLocalDay, parseLocalDate, parseUtcInstant, zoneTimeline, type LocalDay } from './localDay.js';
import { round } from './stats.js';
import {
  RHYTHM_INPUT_KINDS,
  type RhythmAnalysis,
  type RhythmBaseline,
  type RhythmBaselineId,
  type RhythmBucket,
  type RhythmCurve,
  type RhythmInputKind,
  type RhythmInputs,
  type RhythmInsufficientReason,
  type RhythmMissingInput,
  type RhythmRequest,
  type RhythmWindowKind,
  type RhythmWindows,
} from './types.js';
import { bucketStates, detectWindows, type DetectedWindow } from './windows.js';

const INPUT_LABELS: Readonly<Record<RhythmInputKind, string>> = {
  checkIns: 'check-in',
  sleepSessions: 'sleep',
  steps: 'step',
  heartRate: 'heart rate',
  restingHeartRate: 'resting heart rate',
  exercise: 'exercise',
  focusSessions: 'focus session',
  rest: 'rest',
  meals: 'meal',
  caffeine: 'caffeine',
  deviceUsage: 'phone usage',
};

const REASON_TEXT: Readonly<Record<RhythmInsufficientReason, string>> = {
  too_few_check_in_days: `fewer than ${RHYTHM_V1.minCheckInDays} of the last ${RHYTHM_V1.baselineDays.long} days have check-ins`,
  too_few_check_ins_near_this_time: 'too few check-ins near these times of day',
  no_rating_of_this_kind: 'no ratings of this kind in the last 28 days',
  day_skipped_by_time_zone_change: 'the day did not exist in local time because of a time zone change',
};

const COMMON_LIMITATIONS = [
  'Estimates are personal and based only on the inputs listed; they are not medical measurements.',
  'Version 1 uses fixed rules. Caffeine, meals and exercise are listed as context and do not change any value.',
  'Half hours with too few check-ins in the last 28 days have no estimate; no value is filled in.',
];

const CURVE_TEXT = {
  energy: {
    label: 'Energy',
    basis: 'your own energy ratings',
    adjustments: "last night's sleep compared with your usual, and today's check-ins",
    limitation: 'Sleep is compared with your own 28-day median, not with a recommended amount.',
  },
  focus: {
    label: 'Focus',
    basis: 'your own focus ratings',
    adjustments: "your usual focus session times, today's focus sessions, app switching and the kind of apps used, and today's check-ins",
    limitation: 'Focus sessions show when you planned to focus, not how focused you were.',
  },
  overload: {
    label: 'Overload',
    basis: 'your own overload ratings',
    adjustments: "screen time, app switches and heart rate compared with your usual at the same time of day, time since your last break, and today's check-ins",
    limitation:
      'Screen time, app switches and heart rate are compared with your own usual values at the same time of day; a high value can also mean a busy time you enjoy.',
  },
} as const;

const WINDOW_TEXT: Readonly<Record<RhythmWindowKind, string>> = {
  ready: `READY windows: at least ${RHYTHM_V1.windows.ready.minBuckets * 30} minutes with estimated energy of at least ${RHYTHM_V1.windows.ready.minEnergy} and overload of at most ${RHYTHM_V1.windows.ready.maxOverload}`,
  flow: `FLOW windows: at least ${RHYTHM_V1.windows.flow.minBuckets * 30} minutes with estimated focus of at least ${RHYTHM_V1.windows.flow.minFocus}, energy of at least ${RHYTHM_V1.windows.flow.minEnergy} and overload of at most ${RHYTHM_V1.windows.flow.maxOverload}`,
  recovery: `Recovery windows: half hours with estimated energy of at most ${RHYTHM_V1.windows.recovery.maxEnergy}, and the hour after an OVERDRIVE period`,
  overdrive: `OVERDRIVE periods: at least ${RHYTHM_V1.windows.overdrive.minBuckets * 30} minutes with estimated overload of at least ${RHYTHM_V1.windows.overdrive.minOverload}`,
};

const WINDOW_LIMITATION: Readonly<Record<RhythmWindowKind, string>> = {
  ready: 'READY windows are probable times based on your usual pattern; they help planning and are not predictions.',
  flow: 'FLOW windows are probable times based on your usual pattern; they help planning and are not predictions.',
  recovery: 'Recovery windows mark times of lower estimated energy; they are not a sign that anything is wrong.',
  overdrive: 'OVERDRIVE marks possible periods of higher load than your usual; it describes your data, not your health.',
};

function metadata(coverage: { present: number; expected: number }, explanation: string, limitations: readonly string[]): CalculationMetadata {
  return calculationMetadata({
    calculationVersion: RHYTHM_CALCULATION_VERSION,
    inputCoverage: inputCoverage(coverage.present, Math.max(1, coverage.expected)),
    explanation,
    limitations,
  });
}

function presentKinds(prepared: PreparedInputs, fromMs: number, untilMs: number): Set<RhythmInputKind> {
  const inRange = (ms: number): boolean => ms >= fromMs && ms < untilMs;
  const spans = (values: readonly { startMs: number; endMs: number }[]): boolean =>
    values.some((value) => value.endMs > fromMs && value.startMs < untilMs);
  const kinds = new Set<RhythmInputKind>();
  const add = (kind: RhythmInputKind, present: boolean): void => {
    if (present) kinds.add(kind);
  };
  add('checkIns', prepared.checkIns.some((value) => inRange(value.ms)));
  add('sleepSessions', spans(prepared.sleep));
  add('steps', spans(prepared.steps));
  add('heartRate', spans(prepared.heartRate));
  add('restingHeartRate', prepared.resting.some((value) => inRange(value.ms)));
  add('exercise', spans(prepared.exercise));
  add('focusSessions', spans(prepared.focusSessions));
  add('rest', spans(prepared.rest));
  add('meals', prepared.meals.some(inRange));
  add('caffeine', prepared.caffeine.some(inRange));
  add('deviceUsage', prepared.usage.some((value) => value.status === 'present' && value.endMs > fromMs && value.startMs < untilMs));
  return kinds;
}

function missingInputs(
  present: Set<RhythmInputKind>,
  prepared: PreparedInputs,
  unavailable: RhythmRequest['unavailable'],
): RhythmMissingInput[] {
  return RHYTHM_INPUT_KINDS.filter((kind) => !present.has(kind)).map((kind) => {
    let reason: MissingReason = unavailable?.[kind] ?? 'not_recorded';
    if (kind === 'deviceUsage' && unavailable?.deviceUsage === undefined) {
      const reported = prepared.usage.find((value) => value.status === 'missing');
      if (reported && reported.status === 'missing') reason = reported.reason;
    }
    return { input: kind, reason };
  });
}

function roundBaseline(value: RhythmBaseline): RhythmBaseline {
  return {
    median7: value.median7 === null ? null : round(value.median7, 1),
    count7: value.count7,
    median28: value.median28 === null ? null : round(value.median28, 1),
    count28: value.count28,
  };
}

function localTimeOf(ms: number, day: LocalDay): string {
  const zone = day.buckets.find((bucket) => bucket.startMs <= ms && ms < bucket.endMs)?.timeZone ?? day.timeZone;
  const stamp = createZonedTimestamp(new Date(ms), zone);
  const localMinutes = Math.floor(((Date.parse(stamp.utc) / 60_000 + stamp.utcOffsetMinutes) % 1440 + 1440) % 1440);
  return `${String(Math.floor(localMinutes / 60)).padStart(2, '0')}:${String(localMinutes % 60).padStart(2, '0')}`;
}

/**
 * Rhythm engine version 1: energy, focus and overload curves for one local day in 30-minute
 * buckets, the READY, FLOW, recovery and OVERDRIVE windows found in them, and a confidence
 * score. Pure and deterministic: the same request and inputs always give the same result.
 * `inputs` should cover at least the 28 days before `request.localDate`; older data is ignored.
 */
export function analyzeRhythm(request: RhythmRequest, inputs: RhythmInputs): RhythmAnalysis {
  parseLocalDate(request.localDate);
  const asOfMs = parseUtcInstant(request.asOf, 'asOf');
  for (const [kind, reason] of Object.entries(request.unavailable ?? {})) {
    if (!(RHYTHM_INPUT_KINDS as readonly string[]).includes(kind)) {
      throw new ValidationError(`unavailable.${kind}`, 'Unknown input kind.');
    }
    if (typeof reason !== 'string') {
      throw new ValidationError(`unavailable.${kind}`, 'Expected a missing reason.');
    }
  }
  const timeline = zoneTimeline(request.timeZone, request.timeZoneChanges ?? []);
  const historyLength = RHYTHM_V1.baselineDays.long;
  const days = Array.from({ length: historyLength + 1 }, (_, offset) =>
    buildLocalDay(addDays(request.localDate, offset - historyLength), timeline),
  );
  const target = days[historyLength] as LocalDay;
  const prepared = prepareInputs(inputs, asOfMs);
  const grid = buildFeatureGrid(days, prepared, timeline);
  const history: History = buildHistory(grid, historyLength);
  const estimates: BucketEstimate[] = estimateDay(grid, history, asOfMs);
  const skipped = target.buckets.length === 0;

  const windowBuckets = estimates.map((estimate) => ({
    startMs: estimate.bucket.startMs,
    endMs: estimate.bucket.endMs,
    observed: estimate.observed,
    energy: estimate.energy,
    focus: estimate.focus,
    overload: estimate.overload,
    confidence: estimate.confidence?.score ?? null,
  }));
  const detected = detectWindows(windowBuckets);
  const states = bucketStates(estimates.length, detected);

  const buckets: RhythmBucket[] = estimates.map((estimate, position) => {
    const dayBucket = target.buckets[position] as LocalDay['buckets'][number];
    return {
      start: { utc: new Date(dayBucket.startMs).toISOString(), timeZone: dayBucket.timeZone, utcOffsetMinutes: dayBucket.utcOffsetMinutes },
      end: createZonedTimestamp(new Date(dayBucket.endMs), dayBucket.timeZone),
      localTime: dayBucket.localTime,
      slot: dayBucket.slot,
      durationMinutes: Math.round((dayBucket.endMs - dayBucket.startMs) / 60_000),
      observed: estimate.observed,
      energy: estimate.energy,
      focus: estimate.focus,
      overload: estimate.overload,
      confidence: estimate.confidence?.score ?? null,
      state: states[position] ?? null,
    };
  });

  const present = presentKinds(prepared, (days[0] as LocalDay).startMs, target.endMs);
  const missing = missingInputs(present, prepared, request.unavailable);
  const dayLimitations: string[] = [];
  if (skipped) {
    dayLimitations.push('This day did not exist in local time because of a time zone change, so it has no half hours.');
  } else if (target.timeZoneChanged) {
    dayLimitations.push('The time zone changed on this day; each half hour uses the local time where you were.');
  } else if (target.offsetChanged) {
    dayLimitations.push(
      `This day has ${round((target.endMs - target.startMs) / 3_600_000, 1)} hours because of a daylight-saving change; clock times that did not exist are skipped and repeated ones are estimated separately.`,
    );
  }
  if (asOfMs < target.endMs && !skipped) {
    dayLimitations.push(
      `Half hours after ${localTimeOf(Math.max(asOfMs, target.startMs), target)} use your typical rhythm only, because the day's own data is not available yet.`,
    );
  }
  const missingLimitations = missing.map((item) => `No ${INPUT_LABELS[item.input]} data (${item.reason.replaceAll('_', ' ')}).`);
  const total = buckets.length;

  const curve = (kind: 'energy' | 'focus' | 'overload'): RhythmCurve => {
    const computed = buckets.filter((bucket) => bucket[kind].status === 'computed').length;
    const reasons = new Set<RhythmInsufficientReason>(skipped ? ['day_skipped_by_time_zone_change'] : []);
    for (const bucket of buckets) {
      const value = bucket[kind];
      if (value.status === 'insufficient_data') value.reasons.forEach((reason) => reasons.add(reason));
    }
    const text = CURVE_TEXT[kind];
    const explanation =
      computed > 0
        ? `${text.label} estimates for ${computed} of ${total} half hours, from ${text.basis} in the last 28 days (${history.checkInDays} days with check-ins), adjusted for ${text.adjustments}.${reasons.size > 0 ? ` No estimate for the other half hours: ${[...reasons].map((reason) => REASON_TEXT[reason]).join('; ')}.` : ''}`
        : `No ${text.label.toLowerCase()} estimates: ${[...reasons].map((reason) => REASON_TEXT[reason]).join('; ')}.`;
    return {
      kind,
      points: buckets.map((bucket) => ({ start: bucket.start, localTime: bucket.localTime, value: bucket[kind] })),
      metadata: metadata({ present: computed, expected: total }, explanation, [...COMMON_LIMITATIONS, text.limitation, ...dayLimitations, ...missingLimitations]),
    };
  };

  const eligible = buckets.filter((bucket) => bucket.confidence !== null && bucket.confidence >= RHYTHM_V1.windows.minConfidence).length;
  const windowsOf = (kind: RhythmWindowKind): RhythmWindows => {
    const found = detected[kind];
    const toWindow = (window: DetectedWindow): RhythmWindows['windows'][number] => {
      const first = buckets[window.first] as RhythmBucket;
      const last = buckets[window.last] as RhythmBucket;
      return {
        kind,
        start: first.start,
        end: last.end,
        durationMinutes: Math.round((Date.parse(last.end.utc) - Date.parse(first.start.utc)) / 60_000),
        confidence: window.confidence,
        basis: window.basis,
        factors: window.factors,
      };
    };
    const explanation = `${WINDOW_TEXT[kind]}, in half hours with at least medium confidence (${eligible} of ${total}). Found ${found.length}.`;
    return {
      kind,
      windows: found.map(toWindow),
      metadata: metadata({ present: eligible, expected: total }, explanation, [...COMMON_LIMITATIONS, WINDOW_LIMITATION[kind], ...dayLimitations]),
    };
  };

  const parts = estimates.map((estimate) => estimate.confidence).filter((value) => value !== null);
  const average = (read: (part: (typeof parts)[number]) => number): number | null =>
    parts.length > 0 ? round(parts.reduce((sum, part) => sum + read(part), 0) / parts.length, 2) : null;
  const score = average((part) => part.score);
  const level = score === null ? null : score >= RHYTHM_V1.confidence.levels.high ? 'high' : score >= RHYTHM_V1.confidence.levels.medium ? 'medium' : 'low';
  const historyShare = round(Math.min(1, history.checkInDays / RHYTHM_V1.baselineDays.long), 2);
  const components = { checkInSupport: average((part) => part.checkInSupport), history: historyShare, todaySignals: average((part) => part.todaySignals) };
  const weights = RHYTHM_V1.confidence.weights;
  const confidenceExplanation =
    score === null
      ? 'No confidence score, because no estimate was computed for this day.'
      : `Confidence ${score} (${level}) = ${weights.checkInSupport} × check-ins near each time (${components.checkInSupport}) + ${weights.history} × share of the last 28 days with check-ins (${components.history}) + ${weights.todaySignals} × share of today's inputs present (${components.todaySignals}), averaged over the half hours with an estimate.`;
  const kindsCoverage = { present: present.size, expected: RHYTHM_INPUT_KINDS.length };

  const checkInDaysNeeded = Math.max(0, RHYTHM_V1.minCheckInDays - history.checkInDays);
  const computedAny = buckets.some((bucket) => bucket.confidence !== null);
  const counts = (Object.keys(detected) as RhythmWindowKind[]).map((kind) => `${detected[kind].length} ${kind}`).join(', ');
  const overall = computedAny
    ? `Rhythm for ${request.localDate} from ${present.size} of ${RHYTHM_INPUT_KINDS.length} input kinds and ${history.checkInDays} days with check-ins in the last 28 days. Windows found: ${counts}.`
    : checkInDaysNeeded > 0
      ? `No rhythm yet: ${history.checkInDays} of the last 28 days have check-ins; ${checkInDaysNeeded} more days are needed.`
      : 'No rhythm for this day: there are too few check-ins near its times of day.';

  const baselines = Object.fromEntries(
    (Object.entries(history.baselines) as [RhythmBaselineId, RhythmBaseline][]).map(([id, value]) => [id, roundBaseline(value)]),
  ) as Record<RhythmBaselineId, RhythmBaseline>;
  const dayStart: ZonedTimestamp = createZonedTimestamp(new Date(target.startMs), target.timeZone);
  const dayEnd: ZonedTimestamp = createZonedTimestamp(new Date(target.endMs), timeline.zoneAt(target.endMs));

  return {
    localDate: request.localDate,
    timeZone: target.timeZone,
    asOf: new Date(asOfMs).toISOString(),
    status: computedAny ? 'computed' : 'insufficient_data',
    day: {
      start: dayStart,
      end: dayEnd,
      lengthMinutes: Math.round((target.endMs - target.startMs) / 60_000),
      timeZoneChanged: target.timeZoneChanged,
      offsetChanged: target.offsetChanged,
    },
    checkInDays: history.checkInDays,
    checkInDaysNeeded,
    buckets,
    curves: { energy: curve('energy'), focus: curve('focus'), overload: curve('overload') },
    windows: { ready: windowsOf('ready'), flow: windowsOf('flow'), recovery: windowsOf('recovery'), overdrive: windowsOf('overdrive') },
    confidence: {
      score,
      level,
      components,
      metadata: metadata(kindsCoverage, confidenceExplanation, [
        'Confidence describes how much data is available, not how accurate an estimate is.',
        ...dayLimitations,
        ...missingLimitations,
      ]),
    },
    baselines,
    factors: grid.dayFeatures[historyLength] ? sleepFactors(grid.dayFeatures[historyLength], history) : [],
    missingInputs: missing,
    disclaimer: ENERGY_ESTIMATE_DISCLAIMER,
    metadata: metadata(kindsCoverage, overall, [...COMMON_LIMITATIONS, ...dayLimitations, ...missingLimitations]),
  };
}
