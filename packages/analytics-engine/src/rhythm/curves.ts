import { RHYTHM_V1 } from './config.js';
import { loadSignals, type History, type RatingKind } from './baselines.js';
import type { BucketFeatures, DayFeatures, FeatureGrid, GridBucket } from './features.js';
import { MINUTE_MS } from './localDay.js';
import { clamp, ratingToPoints, robustScore, round } from './stats.js';
import type { RhythmFactor, RhythmInsufficientReason, RhythmValue } from './types.js';

export interface BucketEstimate {
  readonly index: number;
  readonly bucket: GridBucket;
  readonly observed: boolean;
  readonly energy: RhythmValue;
  readonly focus: RhythmValue;
  readonly overload: RhythmValue;
  readonly confidence: ConfidenceParts | null;
}

export interface ConfidenceParts {
  readonly score: number;
  readonly checkInSupport: number;
  readonly history: number;
  readonly todaySignals: number;
}

interface Draft {
  base: number | null;
  reasons: RhythmInsufficientReason[];
  factors: RhythmFactor[];
}

function factor(id: RhythmFactor['id'], effect: number, detail: RhythmFactor['detail']): RhythmFactor {
  const rounded = round(effect, 1);
  return { id, effect: rounded, direction: rounded > 0 ? 'raised' : rounded < 0 ? 'lowered' : 'neutral', detail };
}

/** Last night's sleep compared with the person's own 28-day medians; applies to the whole day's energy. */
export function sleepFactors(day: DayFeatures, history: History): RhythmFactor[] {
  const factors: RhythmFactor[] = [];
  const sleep = day.sleep;
  const usualDuration = history.baselines.sleepDurationMinutes;
  if (sleep && usualDuration.median28 !== null) {
    const hours = (sleep.durationMinutes - usualDuration.median28) / 60;
    const config = RHYTHM_V1.sleep;
    const effect =
      hours < 0 ? Math.max(-config.maxPenalty, hours * config.pointsPerHourShorter) : Math.min(config.maxBonus, hours * config.pointsPerHourLonger);
    factors.push(
      factor('sleep_duration', effect, {
        minutes: round(sleep.durationMinutes, 0),
        usualMinutes: round(usualDuration.median28, 0),
        nights: usualDuration.count28,
      }),
    );
  }
  const usualMidpoint = history.baselines.sleepMidpointMinutes;
  if (sleep && usualMidpoint.median28 !== null) {
    const shift = Math.abs(sleep.midpointMinutes - usualMidpoint.median28);
    const config = RHYTHM_V1.sleep;
    const effect =
      shift > config.midpointToleranceMinutes
        ? -Math.min(config.midpointMaxPenalty, ((shift - config.midpointToleranceMinutes) / 30) * config.midpointPointsPer30Minutes)
        : 0;
    factors.push(
      factor('sleep_timing', effect, {
        midpointShiftMinutes: round(shift, 0),
        usualMidpointMinutes: round(usualMidpoint.median28, 0),
        regularityMinutes: usualMidpoint.median7 === null ? 'unknown' : round(Math.abs(sleep.midpointMinutes - usualMidpoint.median7), 0),
        nights: usualMidpoint.count28,
      }),
    );
  }
  return factors;
}

function contextFactors(grid: FeatureGrid, index: number, dayStartIndex: number): RhythmFactor[] {
  const bucket = grid.buckets[index] as GridBucket;
  const factors: RhythmFactor[] = [];
  let caffeine = 0;
  let meals = 0;
  let exerciseMinutes = 0;
  for (let cursor = index; cursor >= 0; cursor -= 1) {
    const other = grid.buckets[cursor] as GridBucket;
    const features = grid.features[cursor] as BucketFeatures;
    const minutesBefore = (bucket.endMs - other.endMs) / MINUTE_MS;
    if (minutesBefore < RHYTHM_V1.context.caffeineLookbackMinutes) caffeine += features.caffeine;
    if (minutesBefore < RHYTHM_V1.context.mealLookbackMinutes) meals += features.meals;
    if (cursor >= dayStartIndex) exerciseMinutes += features.exerciseMinutes;
    if (cursor < dayStartIndex && minutesBefore >= RHYTHM_V1.context.caffeineLookbackMinutes) break;
  }
  if (caffeine > 0) factors.push(factor('caffeine', 0, { count: caffeine, withinMinutes: RHYTHM_V1.context.caffeineLookbackMinutes }));
  if (meals > 0) factors.push(factor('meal', 0, { count: meals, withinMinutes: RHYTHM_V1.context.mealLookbackMinutes }));
  if (exerciseMinutes > 0) factors.push(factor('exercise', 0, { minutesToday: round(exerciseMinutes, 0) }));
  return factors;
}

function rhythmDraft(history: History, kind: RatingKind, slot: number): Draft {
  if (history.checkInDays < RHYTHM_V1.minCheckInDays) {
    return { base: null, reasons: ['too_few_check_in_days'], factors: [] };
  }
  const rhythm = history.rhythm[kind][slot];
  if (!rhythm || rhythm.value === null) {
    const anyRating = history.rhythm[kind].some((entry) => entry.samples > 0);
    return { base: null, reasons: [anyRating ? 'too_few_check_ins_near_this_time' : 'no_rating_of_this_kind'], factors: [] };
  }
  return {
    base: rhythm.value,
    reasons: [],
    factors: [factor('personal_rhythm', 0, { typical: round(rhythm.value, 1), checkIns: rhythm.samples, days: rhythm.days })],
  };
}

/** Minutes since the last break, or `null` when the data cannot tell. */
function minutesSinceBreak(grid: FeatureGrid, index: number): number | null {
  const config = RHYTHM_V1.overload;
  const lookback = config.breakFullMinutes / RHYTHM_V1.bucketMinutes;
  for (let step = 0; step < lookback; step += 1) {
    const features = grid.features[index - step];
    if (!features) return null;
    const eventBreak = features.asleepMinutes > 0 || features.restMinutes > 0 || features.exerciseMinutes > 0 || features.meals > 0;
    if (eventBreak || (features.usage !== null && features.usage.screenOnSeconds <= config.breakScreenOnMaxSeconds)) {
      return step * RHYTHM_V1.bucketMinutes;
    }
    if (features.usage === null) return null;
  }
  return config.breakFullMinutes;
}

function observedFocus(grid: FeatureGrid, index: number, history: History, slot: number): RhythmFactor[] {
  const features = grid.features[index] as BucketFeatures;
  const config = RHYTHM_V1.focus;
  const factors: RhythmFactor[] = [];
  if (features.focusMinutes >= config.sessionInBucketMinutes) {
    factors.push(factor('focus_session', config.sessionInBucketPoints, { minutes: round(features.focusMinutes, 0) }));
  }
  const switch60 = loadSignals(grid, index, null).switch60;
  const reference = history.references.switch60[slot] ?? [];
  if (switch60 !== null && reference.length >= RHYTHM_V1.overload.minSlotBaselineValues) {
    const z = robustScore(switch60, reference, RHYTHM_V1.robust.minScale.appSwitches) ?? 0;
    const effect = z > config.switchFreeZ ? -Math.min(config.switchMaxPenalty, (z - config.switchFreeZ) * config.switchPointsPerZ) : 0;
    factors.push(factor('context_switching', effect, { appSwitchesLastHour: round(switch60, 0), score: round(z, 2) }));
  }
  if (features.usage && features.usage.screenOnSeconds >= config.attentionAppsMinScreenSeconds) {
    const share = features.usage.attentionSeconds / features.usage.screenOnSeconds;
    factors.push(
      factor('communication_social_video_games_share', share > config.attentionAppsShare ? -config.attentionAppsPoints : 0, {
        share: round(share, 2),
      }),
    );
  }
  return factors;
}

function observedOverload(grid: FeatureGrid, index: number, history: History, slot: number): RhythmFactor[] {
  const signals = loadSignals(grid, index, history.restingHeartRate);
  if (signals.asleep) return [];
  const minScale = RHYTHM_V1.robust.minScale;
  const minValues = RHYTHM_V1.overload.minSlotBaselineValues;
  const components: { id: RhythmFactor['id']; z: number; detail: RhythmFactor['detail'] }[] = [];
  const score = (value: number | null, reference: readonly number[] | undefined, scale: number): number | null =>
    value !== null && reference && reference.length >= minValues ? robustScore(value, reference, scale) : null;

  const screenZ = score(signals.screen90, history.references.screen90[slot], minScale.screenSeconds);
  if (screenZ !== null) components.push({ id: 'screen_time', z: screenZ, detail: { minutesLast90: round((signals.screen90 ?? 0) / 60, 0), score: round(screenZ, 2) } });
  const switchZ = score(signals.switch60, history.references.switch60[slot], minScale.appSwitches);
  if (switchZ !== null) components.push({ id: 'context_switching', z: switchZ, detail: { appSwitchesLastHour: round(signals.switch60 ?? 0, 0), score: round(switchZ, 2) } });
  const heartZ = score(signals.heartRateRelative, history.references.heartRateRelative[slot], minScale.heartRateRelative);
  if (heartZ !== null && history.restingHeartRate !== null) {
    components.push({
      id: 'heart_rate_vs_resting',
      z: heartZ,
      detail: {
        percentAboveResting: round((signals.heartRateRelative ?? 0) * 100, 0),
        restingBpm: round(history.restingHeartRate, 0),
        score: round(heartZ, 2),
      },
    });
  }
  const factors = components.map((component) => factor(component.id, (RHYTHM_V1.overload.pointsPerZ * component.z) / components.length, component.detail));

  const minutes = minutesSinceBreak(grid, index);
  if (minutes !== null) {
    const config = RHYTHM_V1.overload;
    const share = clamp((minutes - config.breakFreeMinutes) / (config.breakFullMinutes - config.breakFreeMinutes), 0, 1);
    factors.push(factor('time_since_break', share * config.breakMaxPoints, { minutes, atLeast: minutes >= config.breakFullMinutes ? 'yes' : 'no' }));
  }
  return factors;
}

function finish(draft: Draft, anchor: RhythmFactor | null): RhythmValue {
  if (draft.base === null) {
    return { status: 'insufficient_data', reasons: draft.reasons };
  }
  const factors = anchor ? [...draft.factors, anchor] : draft.factors;
  // Starts from the shown typical value so the listed factors add up exactly to the result.
  const total = factors.reduce((sum, item) => sum + item.effect, round(draft.base, 1));
  return { status: 'computed', value: round(clamp(total, 0, 100), 1), factors };
}

function preAnchor(draft: Draft): number | null {
  return draft.base === null ? null : draft.factors.reduce((sum, item) => sum + item.effect, draft.base);
}

/** Computes the three curves and per-bucket confidence for the analyzed day. */
export function estimateDay(grid: FeatureGrid, history: History, asOfMs: number): BucketEstimate[] {
  const targetIndex = history.targetIndex;
  const first = grid.dayOffsets[targetIndex] ?? grid.buckets.length;
  const day = grid.days[targetIndex];
  const dayFeatures = grid.dayFeatures[targetIndex];
  if (!day || !dayFeatures) return [];
  const daySleep = sleepFactors(dayFeatures, history);
  const indices = day.buckets.map((_, offset) => first + offset);

  const drafts = indices.map((index) => {
    const bucket = grid.buckets[index] as GridBucket;
    const observed = bucket.endMs <= asOfMs;
    const context = contextFactors(grid, index, first);
    const energy = rhythmDraft(history, 'energy', bucket.slot);
    const focus = rhythmDraft(history, 'focus', bucket.slot);
    const overload = rhythmDraft(history, 'overload', bucket.slot);
    if (energy.base !== null) energy.factors.push(...daySleep, ...context);
    if (focus.base !== null) {
      const share = history.usualFocusShare[bucket.slot] ?? 0;
      if (share >= RHYTHM_V1.focus.usualSessionShare) {
        focus.factors.push(factor('usual_focus_time', RHYTHM_V1.focus.usualSessionPoints, { shareOfDays: round(share, 2) }));
      }
      if (observed) focus.factors.push(...observedFocus(grid, index, history, bucket.slot));
    }
    if (overload.base !== null) {
      if (observed) overload.factors.push(...observedOverload(grid, index, history, bucket.slot));
      overload.factors.push(...context);
    }
    return { index, bucket, observed, drafts: { energy, focus, overload } };
  });

  const anchorFor = (kind: RatingKind, position: number): RhythmFactor | null => {
    const bucket = drafts[position]?.bucket as GridBucket;
    for (let cursor = position; cursor >= 0; cursor -= 1) {
      const candidate = drafts[cursor];
      if (!candidate) continue;
      const checkIns = (grid.features[candidate.index] as BucketFeatures).checkIns.filter(
        (checkIn) => checkIn[kind] !== null && checkIn.ms < bucket.endMs,
      );
      const latest = checkIns[checkIns.length - 1];
      if (!latest) continue;
      const expected = preAnchor(candidate.drafts[kind]);
      if (expected === null) return null;
      const residual = ratingToPoints(latest[kind] as number) - expected;
      const middle = (bucket.startMs + bucket.endMs) / 2;
      const elapsed = Math.max(0, middle - latest.ms) / MINUTE_MS;
      const weight = 0.5 ** (elapsed / RHYTHM_V1.checkInHalfLifeMinutes);
      return factor('todays_check_in', residual * weight, {
        rating: latest[kind] as number,
        minutesAgo: round(Math.max(0, (bucket.startMs - latest.ms) / MINUTE_MS), 0),
        weight: round(weight, 2),
      });
    }
    return null;
  };

  return drafts.map((entry, position) => {
    const energy = finish(entry.drafts.energy, entry.drafts.energy.base === null ? null : anchorFor('energy', position));
    const focus = finish(entry.drafts.focus, entry.drafts.focus.base === null ? null : anchorFor('focus', position));
    const overload = finish(entry.drafts.overload, entry.drafts.overload.base === null ? null : anchorFor('overload', position));
    return {
      index: entry.index,
      bucket: entry.bucket,
      observed: entry.observed,
      energy,
      focus,
      overload,
      confidence: bucketConfidence(grid, history, entry, position, drafts.map((draft) => draft.index), dayFeatures, asOfMs, [energy, focus, overload]),
    };
  });
}

function bucketConfidence(
  grid: FeatureGrid,
  history: History,
  entry: { index: number; bucket: GridBucket; observed: boolean },
  position: number,
  indices: readonly number[],
  day: DayFeatures,
  asOfMs: number,
  values: readonly RhythmValue[],
): ConfidenceParts | null {
  if (values.every((value) => value.status !== 'computed')) return null;
  const config = RHYTHM_V1.confidence;
  const samples = Math.max(
    ...(['energy', 'focus', 'overload'] as const).map((kind, offset) =>
      values[offset]?.status === 'computed' ? (history.rhythm[kind][entry.bucket.slot]?.samples ?? 0) : 0,
    ),
  );
  const support = Math.min(1, samples / config.fullSupportSamples);
  const historyShare = Math.min(1, history.checkInDays / RHYTHM_V1.baselineDays.long);
  const until = entry.observed ? entry.bucket.endMs : asOfMs;
  const checkInToday = indices
    .slice(0, entry.observed ? position + 1 : indices.length)
    .some((index) => (grid.features[index] as BucketFeatures).checkIns.some((checkIn) => checkIn.ms < until));
  const features = grid.features[entry.index] as BucketFeatures;
  const signals = entry.observed
    ? [day.sleep !== null, checkInToday, features.usage !== null, features.heartRate !== null]
    : [day.sleep !== null, checkInToday];
  const today = signals.filter(Boolean).length / signals.length;
  return {
    score: round(config.weights.checkInSupport * support + config.weights.history * historyShare + config.weights.todaySignals * today, 2),
    checkInSupport: support,
    history: historyShare,
    todaySignals: today,
  };
}
