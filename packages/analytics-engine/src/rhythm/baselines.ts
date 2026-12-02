import { RHYTHM_V1 } from './config.js';
import type { BucketFeatures, DayFeatures, FeatureGrid } from './features.js';
import { median, ratingToPoints, weightedMedian } from './stats.js';
import type { RhythmBaseline, RhythmBaselineId } from './types.js';

export type RatingKind = 'energy' | 'focus' | 'overload';

export interface SlotRhythm {
  readonly value: number | null;
  readonly samples: number;
  readonly days: number;
}

export interface LoadSignals {
  /** Screen-on seconds in this and the two buckets before; `null` unless all three were measured. */
  readonly screen90: number | null;
  /** App switches in this and the bucket before; `null` unless both were measured. */
  readonly switch60: number | null;
  /** Heart rate relative to the resting baseline; `null` while moving, exercising or unmeasured. */
  readonly heartRateRelative: number | null;
  readonly asleep: boolean;
}

export interface History {
  /** Index of the analyzed day in the grid; the days before it are history. */
  readonly targetIndex: number;
  readonly checkInDays: number;
  readonly rhythm: Readonly<Record<RatingKind, readonly SlotRhythm[]>>;
  /** Per slot: share of history days with a focus session covering it or a neighbouring slot. */
  readonly usualFocusShare: readonly number[];
  readonly baselines: Readonly<Record<RhythmBaselineId, RhythmBaseline>>;
  readonly restingHeartRate: number | null;
  /** Per slot: the person's own load signals at this time of day, from history buckets. */
  readonly references: Readonly<Record<'screen90' | 'switch60' | 'heartRateRelative', readonly (readonly number[])[]>>;
}

export function slotDistance(a: number, b: number): number {
  const distance = Math.abs(a - b) % RHYTHM_V1.slotsPerDay;
  return Math.min(distance, RHYTHM_V1.slotsPerDay - distance);
}

function baseline(values: readonly (number | null)[]): RhythmBaseline {
  const long = values.filter((value): value is number => value !== null);
  const short = values.slice(-RHYTHM_V1.baselineDays.short).filter((value): value is number => value !== null);
  return {
    median7: short.length >= RHYTHM_V1.minBaselineValues.short ? median(short) : null,
    count7: short.length,
    median28: long.length >= RHYTHM_V1.minBaselineValues.long ? median(long) : null,
    count28: long.length,
  };
}

export function dayBaselines(history: readonly DayFeatures[]): Record<RhythmBaselineId, RhythmBaseline> {
  return {
    sleepDurationMinutes: baseline(history.map((day) => day.sleep?.durationMinutes ?? null)),
    sleepMidpointMinutes: baseline(history.map((day) => day.sleep?.midpointMinutes ?? null)),
    steps: baseline(history.map((day) => day.steps)),
    restingHeartRate: baseline(history.map((day) => day.restingHeartRate)),
    screenOnMinutes: baseline(history.map((day) => day.screenOnMinutes)),
    caffeineCount: baseline(history.map((day) => day.caffeineCount)),
    mealCount: baseline(history.map((day) => day.mealCount)),
  };
}

export function loadSignals(grid: FeatureGrid, index: number, restingHeartRate: number | null): LoadSignals {
  const at = (offset: number): BucketFeatures | undefined => grid.features[index - offset];
  const current = at(0) as BucketFeatures;
  const sum = (count: number, read: (features: BucketFeatures) => number | null): number | null => {
    let total = 0;
    for (let offset = 0; offset < count; offset += 1) {
      const features = at(offset);
      const value = features ? read(features) : null;
      if (value === null) {
        return null;
      }
      total += value;
    }
    return total;
  };
  const moving =
    current.exerciseMinutes > 0 ||
    (at(1)?.exerciseMinutes ?? 0) > 0 ||
    (current.stepsPerHour ?? 0) >= RHYTHM_V1.overload.movementStepsPerHour;
  return {
    screen90: sum(RHYTHM_V1.overload.screenWindowBuckets, (features) => features.usage?.screenOnSeconds ?? null),
    switch60: sum(RHYTHM_V1.overload.switchWindowBuckets, (features) => features.usage?.appSwitchCount ?? null),
    heartRateRelative:
      restingHeartRate !== null && current.heartRate !== null && !moving
        ? (current.heartRate - restingHeartRate) / restingHeartRate
        : null,
    asleep: current.asleepMinutes >= RHYTHM_V1.overload.asleepMinutes,
  };
}

function slotRhythm(grid: FeatureGrid, targetIndex: number, kind: RatingKind): SlotRhythm[] {
  const samples: { slot: number; dayIndex: number; points: number }[] = [];
  const historyEnd = grid.dayOffsets[targetIndex] ?? grid.buckets.length;
  for (let index = 0; index < historyEnd; index += 1) {
    const bucket = grid.buckets[index];
    for (const checkIn of grid.features[index]?.checkIns ?? []) {
      const value = checkIn[kind];
      if (bucket && value !== null) {
        samples.push({ slot: bucket.slot, dayIndex: bucket.dayIndex, points: ratingToPoints(value) });
      }
    }
  }
  return Array.from({ length: RHYTHM_V1.slotsPerDay }, (_, slot) => {
    const near = samples
      .map((sample) => ({ sample, distance: slotDistance(sample.slot, slot) }))
      .filter(({ distance }) => distance < RHYTHM_V1.rhythmKernel.length);
    const days = new Set(near.map(({ sample }) => sample.dayIndex)).size;
    const enough = near.length >= RHYTHM_V1.minSlotSamples && days >= RHYTHM_V1.minSlotSampleDays;
    return {
      value: enough
        ? weightedMedian(near.map(({ sample, distance }) => ({ value: sample.points, weight: RHYTHM_V1.rhythmKernel[distance] ?? 0 })))
        : null,
      samples: near.length,
      days,
    };
  });
}

/** Everything learned from the 28 days before the analyzed day; the day itself never shapes its own baseline. */
export function buildHistory(grid: FeatureGrid, targetIndex: number): History {
  const historyDays = grid.dayFeatures.slice(0, targetIndex);
  const historyEnd = grid.dayOffsets[targetIndex] ?? grid.buckets.length;
  const baselines = dayBaselines(historyDays);
  const checkInDays = new Set<number>();
  const focusDays: Set<number>[] = Array.from({ length: RHYTHM_V1.slotsPerDay }, () => new Set<number>());
  for (let index = 0; index < historyEnd; index += 1) {
    const bucket = grid.buckets[index];
    const features = grid.features[index];
    if (!bucket || !features) continue;
    if (features.checkIns.some((checkIn) => checkIn.energy !== null || checkIn.focus !== null || checkIn.overload !== null)) {
      checkInDays.add(bucket.dayIndex);
    }
    if (features.focusMinutes >= RHYTHM_V1.focus.usualSessionMinutes) {
      for (let slot = 0; slot < RHYTHM_V1.slotsPerDay; slot += 1) {
        if (slotDistance(slot, bucket.slot) <= 1) {
          focusDays[slot]?.add(bucket.dayIndex);
        }
      }
    }
  }
  const restingDays = historyDays
    .map((day) => day.restingHeartRate)
    .filter((value): value is number => value !== null);
  const restingHeartRate = restingDays.length >= RHYTHM_V1.overload.minRestingDays ? median(restingDays) : null;

  const references = {
    screen90: Array.from({ length: RHYTHM_V1.slotsPerDay }, () => [] as number[]),
    switch60: Array.from({ length: RHYTHM_V1.slotsPerDay }, () => [] as number[]),
    heartRateRelative: Array.from({ length: RHYTHM_V1.slotsPerDay }, () => [] as number[]),
  };
  for (let index = 0; index < historyEnd; index += 1) {
    const bucket = grid.buckets[index];
    if (!bucket) continue;
    const signals = loadSignals(grid, index, restingHeartRate);
    if (signals.asleep) continue;
    for (let slot = 0; slot < RHYTHM_V1.slotsPerDay; slot += 1) {
      if (slotDistance(slot, bucket.slot) >= RHYTHM_V1.rhythmKernel.length) continue;
      if (signals.screen90 !== null) references.screen90[slot]?.push(signals.screen90);
      if (signals.switch60 !== null) references.switch60[slot]?.push(signals.switch60);
      if (signals.heartRateRelative !== null) references.heartRateRelative[slot]?.push(signals.heartRateRelative);
    }
  }

  return {
    targetIndex,
    checkInDays: checkInDays.size,
    rhythm: {
      energy: slotRhythm(grid, targetIndex, 'energy'),
      focus: slotRhythm(grid, targetIndex, 'focus'),
      overload: slotRhythm(grid, targetIndex, 'overload'),
    },
    usualFocusShare: focusDays.map((days) => (targetIndex > 0 ? days.size / targetIndex : 0)),
    baselines,
    restingHeartRate,
    references,
  };
}
