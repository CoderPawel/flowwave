import { ValidationError, isMissingReason, offsetMinutesAt, type DeviceUsageMissingReason, type ZonedTimestamp } from '@flowwave/core';
import { RHYTHM_V1 } from './config.js';
import { MINUTE_MS, parseLocalDate, parseUtcInstant, type LocalDay, type ZoneTimeline } from './localDay.js';
import { median } from './stats.js';
import type { RhythmInputs } from './types.js';

const ATTENTION_CATEGORIES = ['communication', 'social', 'video', 'games'] as const;

interface Span {
  readonly startMs: number;
  readonly endMs: number;
}

export interface PreparedCheckIn {
  readonly ms: number;
  readonly energy: number | null;
  readonly focus: number | null;
  readonly overload: number | null;
}

export interface PreparedInputs {
  readonly checkIns: readonly PreparedCheckIn[];
  readonly sleep: readonly (Span & { readonly awakeMinutes: number })[];
  readonly steps: readonly (Span & { readonly count: number })[];
  readonly heartRate: readonly (Span & { readonly avgBpm: number; readonly sampleCount: number })[];
  readonly resting: readonly { readonly ms: number; readonly bpm: number }[];
  readonly exercise: readonly Span[];
  readonly focusSessions: readonly Span[];
  readonly rest: readonly Span[];
  readonly meals: readonly number[];
  readonly caffeine: readonly number[];
  readonly usage: readonly (Span &
    (
      | {
          readonly status: 'present';
          readonly screenOnSeconds: number;
          readonly appSwitchCount: number;
          readonly attentionSeconds: number;
        }
      | { readonly status: 'missing'; readonly reason: DeviceUsageMissingReason }
    ))[];
}

function instant(timestamp: ZonedTimestamp | undefined, field: string): number {
  if (typeof timestamp !== 'object' || timestamp === null) {
    throw new ValidationError(field, 'Expected a zoned timestamp.');
  }
  return parseUtcInstant(timestamp.utc, `${field}.utc`);
}

function span(start: ZonedTimestamp, end: ZonedTimestamp, field: string, allowEmpty: boolean): Span {
  const startMs = instant(start, `${field}.start`);
  const endMs = instant(end, `${field}.end`);
  if (endMs < startMs || (!allowEmpty && endMs === startMs)) {
    throw new ValidationError(`${field}.end`, 'Must be after the start.');
  }
  return { startMs, endMs };
}

function rating(value: number | null, field: string): number | null {
  if (value === null) {
    return null;
  }
  if (!Number.isInteger(value) || value < 1 || value > 10) {
    throw new ValidationError(field, 'Must be an integer from 1 to 10, or null.');
  }
  return value;
}

function nonNegative(value: number, field: string, integer = false): number {
  if (!Number.isFinite(value) || value < 0 || (integer && !Number.isInteger(value))) {
    throw new ValidationError(field, integer ? 'Must be a non-negative integer.' : 'Must be a non-negative number.');
  }
  return value;
}

function bpm(value: number, field: string): number {
  if (!Number.isFinite(value) || value < 20 || value > 250) {
    throw new ValidationError(field, 'Must be from 20 to 250 beats per minute.');
  }
  return value;
}

/** Clips an interval to `asOfMs`; `null` when it starts later. */
function clip(value: Span, asOfMs: number): Span | null {
  if (value.startMs >= asOfMs) {
    return null;
  }
  return { startMs: value.startMs, endMs: Math.min(value.endMs, asOfMs) };
}

function byStart<T extends Span>(a: T, b: T): number {
  return a.startMs - b.startMs || a.endMs - b.endMs;
}

/**
 * Validates every input and drops what happened after `asOfMs`, so a calculation never sees
 * the future. Intervals still running at `asOfMs` are cut there; aggregates must have ended.
 */
export function prepareInputs(inputs: RhythmInputs, asOfMs: number): PreparedInputs {
  const intervals = (values: RhythmInputs['exercise'], field: string): Span[] =>
    values
      .map((value, index) => clip(span(value.start, value.end, `${field}[${index}]`, true), asOfMs))
      .filter((value): value is Span => value !== null)
      .sort(byStart);
  const moments = (values: RhythmInputs['meals'], field: string): number[] =>
    values
      .map((value, index) => instant(value.at, `${field}[${index}].at`))
      .filter((ms) => ms <= asOfMs)
      .sort((a, b) => a - b);

  return {
    checkIns: inputs.checkIns
      .map((value, index) => ({
        ms: instant(value.at, `checkIns[${index}].at`),
        energy: rating(value.energy, `checkIns[${index}].energy`),
        focus: rating(value.focus, `checkIns[${index}].focus`),
        overload: rating(value.overload, `checkIns[${index}].overload`),
      }))
      .filter((value) => value.ms <= asOfMs)
      .sort(
        (a, b) =>
          a.ms - b.ms || (a.energy ?? 0) - (b.energy ?? 0) || (a.focus ?? 0) - (b.focus ?? 0) || (a.overload ?? 0) - (b.overload ?? 0),
      ),
    sleep: inputs.sleepSessions
      .map((value, index) => {
        const field = `sleepSessions[${index}]`;
        const awake = value.awakeMinutes === null ? 0 : nonNegative(value.awakeMinutes, `${field}.awakeMinutes`);
        const clipped = clip(span(value.start, value.end, field, false), asOfMs);
        return clipped ? { ...clipped, awakeMinutes: awake } : null;
      })
      .filter((value): value is Span & { awakeMinutes: number } => value !== null)
      .sort(byStart),
    steps: inputs.steps
      .map((value, index) => ({
        ...span(value.start, value.end, `steps[${index}]`, false),
        count: nonNegative(value.count, `steps[${index}].count`, true),
      }))
      .filter((value) => value.endMs <= asOfMs)
      .sort(byStart),
    heartRate: inputs.heartRate
      .map((value, index) => {
        const field = `heartRate[${index}]`;
        const sampleCount = nonNegative(value.sampleCount, `${field}.sampleCount`, true);
        if (sampleCount === 0) {
          throw new ValidationError(`${field}.sampleCount`, 'An aggregate needs at least one sample.');
        }
        return { ...span(value.start, value.end, field, false), avgBpm: bpm(value.avgBpm, `${field}.avgBpm`), sampleCount };
      })
      .filter((value) => value.endMs <= asOfMs)
      .sort(byStart),
    resting: inputs.restingHeartRate
      .map((value, index) => ({
        ms: instant(value.at, `restingHeartRate[${index}].at`),
        bpm: bpm(value.bpm, `restingHeartRate[${index}].bpm`),
      }))
      .filter((value) => value.ms <= asOfMs)
      .sort((a, b) => a.ms - b.ms || a.bpm - b.bpm),
    exercise: intervals(inputs.exercise, 'exercise'),
    focusSessions: intervals(inputs.focusSessions, 'focusSessions'),
    rest: intervals(inputs.rest, 'rest'),
    meals: moments(inputs.meals, 'meals'),
    caffeine: moments(inputs.caffeine, 'caffeine'),
    usage: inputs.deviceUsage
      .map((value, index) => {
        const field = `deviceUsage[${index}]`;
        const startMs = instant(value.bucketStart, `${field}.bucketStart`);
        const endMs = startMs + 30 * MINUTE_MS;
        const measurement = value.measurement;
        if (measurement.status === 'missing') {
          if (!isMissingReason(measurement.reason)) {
            throw new ValidationError(`${field}.measurement.reason`, 'Unknown missing reason.');
          }
          return { startMs, endMs, status: 'missing' as const, reason: measurement.reason };
        }
        const attentionSeconds = ATTENTION_CATEGORIES.reduce(
          (sum, category) =>
            sum + nonNegative(measurement.categorySeconds[category], `${field}.measurement.categorySeconds.${category}`),
          0,
        );
        return {
          startMs,
          endMs,
          status: 'present' as const,
          screenOnSeconds: nonNegative(measurement.screenOnSeconds, `${field}.measurement.screenOnSeconds`),
          appSwitchCount: nonNegative(measurement.appSwitchCount, `${field}.measurement.appSwitchCount`, true),
          attentionSeconds,
        };
      })
      .filter((value) => value.endMs <= asOfMs)
      .sort(byStart),
  };
}

export interface GridBucket {
  readonly dayIndex: number;
  readonly startMs: number;
  readonly endMs: number;
  readonly slot: number;
}

/** Measured or derived values of one bucket; `null` where the input did not cover it. */
export interface BucketFeatures {
  readonly checkIns: readonly PreparedCheckIn[];
  readonly asleepMinutes: number;
  readonly exerciseMinutes: number;
  readonly focusMinutes: number;
  readonly restMinutes: number;
  readonly meals: number;
  readonly caffeine: number;
  readonly stepsPerHour: number | null;
  readonly heartRate: number | null;
  readonly usage: { readonly screenOnSeconds: number; readonly appSwitchCount: number; readonly attentionSeconds: number } | null;
  readonly usageMissingReason: DeviceUsageMissingReason | null;
}

export interface DayFeatures {
  readonly sleep: { readonly durationMinutes: number; readonly midpointMinutes: number; readonly startMs: number; readonly endMs: number } | null;
  readonly steps: number | null;
  readonly restingHeartRate: number | null;
  readonly screenOnMinutes: number | null;
  readonly caffeineCount: number;
  readonly mealCount: number;
}

export interface FeatureGrid {
  readonly days: readonly LocalDay[];
  readonly buckets: readonly GridBucket[];
  readonly features: readonly BucketFeatures[];
  readonly dayFeatures: readonly DayFeatures[];
  /** Index of each day's first bucket in `buckets`. */
  readonly dayOffsets: readonly number[];
}

/** Index of the first bucket that ends after `ms`. */
function firstBucketEndingAfter(buckets: readonly GridBucket[], ms: number): number {
  let low = 0;
  let high = buckets.length;
  while (low < high) {
    const middle = Math.floor((low + high) / 2);
    if ((buckets[middle] as GridBucket).endMs > ms) {
      high = middle;
    } else {
      low = middle + 1;
    }
  }
  return low;
}

function forEachOverlap(buckets: readonly GridBucket[], value: Span, visit: (index: number, overlapMs: number) => void): void {
  for (let index = firstBucketEndingAfter(buckets, value.startMs); index < buckets.length; index += 1) {
    const bucket = buckets[index] as GridBucket;
    if (bucket.startMs >= value.endMs) {
      return;
    }
    const overlap = Math.min(bucket.endMs, value.endMs) - Math.max(bucket.startMs, value.startMs);
    if (overlap > 0) {
      visit(index, overlap);
    }
  }
}

function bucketAt(buckets: readonly GridBucket[], ms: number): number {
  const index = firstBucketEndingAfter(buckets, ms);
  const bucket = buckets[index];
  return bucket && bucket.startMs <= ms ? index : -1;
}

function localMinutesRelativeTo(ms: number, timeline: ZoneTimeline, localDate: string): number {
  const offset = offsetMinutesAt(new Date(ms), timeline.zoneAt(ms));
  const localMs = ms + offset * MINUTE_MS;
  return Math.round((localMs - parseLocalDate(localDate)) / MINUTE_MS);
}

function mainSleep(
  sessions: PreparedInputs['sleep'],
  day: LocalDay,
  timeline: ZoneTimeline,
): DayFeatures['sleep'] {
  const from = day.startMs - RHYTHM_V1.sleep.windowStartMinutesBeforeDay * MINUTE_MS;
  const until = day.startMs + RHYTHM_V1.sleep.windowEndMinutesIntoDay * MINUTE_MS;
  const candidates = sessions.filter((session) => session.endMs > from && session.endMs <= until);
  const blocks: { startMs: number; endMs: number; asleepMinutes: number }[] = [];
  for (const session of candidates) {
    const minutes = Math.max(0, (session.endMs - session.startMs) / MINUTE_MS - session.awakeMinutes);
    const last = blocks[blocks.length - 1];
    if (last && session.startMs - last.endMs <= RHYTHM_V1.sleep.mergeGapMinutes * MINUTE_MS) {
      last.endMs = Math.max(last.endMs, session.endMs);
      last.asleepMinutes += minutes;
    } else {
      blocks.push({ startMs: session.startMs, endMs: session.endMs, asleepMinutes: minutes });
    }
  }
  let best: (typeof blocks)[number] | null = null;
  for (const block of blocks) {
    if (!best || block.asleepMinutes >= best.asleepMinutes) {
      best = block;
    }
  }
  if (!best || best.asleepMinutes <= 0) {
    return null;
  }
  const midpointMs = best.startMs + (best.endMs - best.startMs) / 2;
  return {
    durationMinutes: best.asleepMinutes,
    midpointMinutes: localMinutesRelativeTo(midpointMs, timeline, day.localDate),
    startMs: best.startMs,
    endMs: best.endMs,
  };
}

export function buildFeatureGrid(days: readonly LocalDay[], inputs: PreparedInputs, timeline: ZoneTimeline): FeatureGrid {
  const buckets: GridBucket[] = [];
  const dayOffsets: number[] = [];
  days.forEach((day, dayIndex) => {
    dayOffsets.push(buckets.length);
    for (const bucket of day.buckets) {
      buckets.push({ dayIndex, startMs: bucket.startMs, endMs: bucket.endMs, slot: bucket.slot });
    }
  });
  const count = buckets.length;
  const zeros = (): number[] => new Array<number>(count).fill(0);
  const checkIns: PreparedCheckIn[][] = Array.from({ length: count }, () => []);
  const [asleep, exercise, focus, rest, meals, caffeine] = [zeros(), zeros(), zeros(), zeros(), zeros(), zeros()];
  const [stepsAttributed, stepsMinutes, hrWeighted, hrWeight, hrMinutes] = [zeros(), zeros(), zeros(), zeros(), zeros()];
  const [screen, switches, attention, usageCovered] = [zeros(), zeros(), zeros(), zeros()];
  const usageMissing: (DeviceUsageMissingReason | null)[] = new Array<DeviceUsageMissingReason | null>(count).fill(null);

  const add = (target: number[], index: number, value: number): void => {
    target[index] = (target[index] ?? 0) + value;
  };
  for (const checkIn of inputs.checkIns) {
    const index = bucketAt(buckets, checkIn.ms);
    if (index >= 0) {
      (checkIns[index] as PreparedCheckIn[]).push(checkIn);
    }
  }
  const minutesInto = (target: number[]) => (value: Span) =>
    forEachOverlap(buckets, value, (index, overlap) => add(target, index, overlap / MINUTE_MS));
  inputs.sleep.forEach((session) => {
    const totalMinutes = (session.endMs - session.startMs) / MINUTE_MS;
    const asleepShare = totalMinutes > 0 ? Math.max(0, totalMinutes - session.awakeMinutes) / totalMinutes : 0;
    forEachOverlap(buckets, session, (index, overlap) => add(asleep, index, (overlap / MINUTE_MS) * asleepShare));
  });
  inputs.exercise.forEach(minutesInto(exercise));
  inputs.focusSessions.forEach(minutesInto(focus));
  inputs.rest.forEach(minutesInto(rest));
  for (const ms of inputs.meals) {
    const index = bucketAt(buckets, ms);
    if (index >= 0) add(meals, index, 1);
  }
  for (const ms of inputs.caffeine) {
    const index = bucketAt(buckets, ms);
    if (index >= 0) add(caffeine, index, 1);
  }
  for (const record of inputs.steps) {
    const duration = record.endMs - record.startMs;
    forEachOverlap(buckets, record, (index, overlap) => {
      add(stepsAttributed, index, (record.count * overlap) / duration);
      add(stepsMinutes, index, overlap / MINUTE_MS);
    });
  }
  for (const record of inputs.heartRate) {
    const duration = record.endMs - record.startMs;
    forEachOverlap(buckets, record, (index, overlap) => {
      const weight = (record.sampleCount * overlap) / duration;
      add(hrWeighted, index, record.avgBpm * weight);
      add(hrWeight, index, weight);
      add(hrMinutes, index, overlap / MINUTE_MS);
    });
  }
  for (const record of inputs.usage) {
    forEachOverlap(buckets, record, (index, overlap) => {
      if (record.status === 'missing') {
        usageMissing[index] ??= record.reason;
        return;
      }
      const share = overlap / (record.endMs - record.startMs);
      add(screen, index, record.screenOnSeconds * share);
      add(switches, index, record.appSwitchCount * share);
      add(attention, index, record.attentionSeconds * share);
      add(usageCovered, index, overlap / 1000);
    });
  }

  const features: BucketFeatures[] = buckets.map((bucket, index) => {
    const at = (values: number[]): number => values[index] ?? 0;
    const bucketSeconds = (bucket.endMs - bucket.startMs) / 1000;
    const usagePresent = at(usageCovered) >= bucketSeconds - RHYTHM_V1.coverage.usageToleranceSeconds;
    return {
      checkIns: checkIns[index] ?? [],
      asleepMinutes: at(asleep),
      exerciseMinutes: at(exercise),
      focusMinutes: at(focus),
      restMinutes: at(rest),
      meals: at(meals),
      caffeine: at(caffeine),
      stepsPerHour:
        at(stepsMinutes) >= RHYTHM_V1.coverage.minStepsMinutes ? at(stepsAttributed) / (at(stepsMinutes) / 60) : null,
      heartRate:
        at(hrMinutes) >= RHYTHM_V1.coverage.minHeartRateMinutes && at(hrWeight) > 0 ? at(hrWeighted) / at(hrWeight) : null,
      usage: usagePresent
        ? { screenOnSeconds: at(screen), appSwitchCount: at(switches), attentionSeconds: at(attention) }
        : null,
      usageMissingReason: usagePresent ? null : (usageMissing[index] ?? null),
    };
  });

  const dayFeatures: DayFeatures[] = days.map((day, dayIndex) => {
    const inDay = (ms: number): boolean => ms >= day.startMs && ms < day.endMs;
    const stepRecords = inputs.steps.filter((record) => inDay(record.startMs));
    const restingValues = inputs.resting.filter((record) => inDay(record.ms)).map((record) => record.bpm);
    const first = dayOffsets[dayIndex] ?? 0;
    const dayBuckets = features.slice(first, first + day.buckets.length);
    const measured = dayBuckets.filter((bucket) => bucket.usage !== null);
    const usageComplete =
      dayBuckets.length > 0 && measured.length / dayBuckets.length >= RHYTHM_V1.coverage.minUsageDayShare;
    return {
      sleep: mainSleep(inputs.sleep, day, timeline),
      steps: stepRecords.length > 0 ? stepRecords.reduce((sum, record) => sum + record.count, 0) : null,
      restingHeartRate: median(restingValues),
      screenOnMinutes: usageComplete
        ? measured.reduce((sum, bucket) => sum + (bucket.usage?.screenOnSeconds ?? 0), 0) / 60
        : null,
      caffeineCount: inputs.caffeine.filter(inDay).length,
      mealCount: inputs.meals.filter(inDay).length,
    };
  });

  return { days, buckets, features, dayFeatures, dayOffsets };
}
