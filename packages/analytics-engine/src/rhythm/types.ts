import type { DeviceUsageMeasurement, MissingReason, ZonedTimestamp } from '@flowwave/core';
import type { CalculationMetadata } from '../calculationMetadata.js';

/** A self check-in. Ratings are on the 1–10 scale of check-in form 2; `null` when not given. */
export interface RhythmCheckIn {
  readonly at: ZonedTimestamp;
  readonly energy: number | null;
  readonly focus: number | null;
  readonly overload: number | null;
}

/** Sleep from Health Connect or entered by hand. `awakeMinutes` from sleep stages, when known. */
export interface RhythmSleepSession {
  readonly start: ZonedTimestamp;
  readonly end: ZonedTimestamp;
  readonly awakeMinutes: number | null;
}

/** A Health Connect step total for a period, usually one hour. */
export interface RhythmSteps {
  readonly start: ZonedTimestamp;
  readonly end: ZonedTimestamp;
  readonly count: number;
}

/** A Health Connect heart rate aggregate, usually five minutes. */
export interface RhythmHeartRate {
  readonly start: ZonedTimestamp;
  readonly end: ZonedTimestamp;
  readonly avgBpm: number;
  readonly sampleCount: number;
}

export interface RhythmRestingHeartRate {
  readonly at: ZonedTimestamp;
  readonly bpm: number;
}

/** Exercise, focus sessions and rest: anything with a start and an end. */
export interface RhythmInterval {
  readonly start: ZonedTimestamp;
  readonly end: ZonedTimestamp;
}

export interface RhythmMoment {
  readonly at: ZonedTimestamp;
}

/** One 30-minute phone usage bucket as uploaded (decision 0019). */
export interface RhythmDeviceUsage {
  readonly bucketStart: ZonedTimestamp;
  readonly measurement: DeviceUsageMeasurement;
}

export interface RhythmInputs {
  readonly checkIns: readonly RhythmCheckIn[];
  readonly sleepSessions: readonly RhythmSleepSession[];
  readonly steps: readonly RhythmSteps[];
  readonly heartRate: readonly RhythmHeartRate[];
  readonly restingHeartRate: readonly RhythmRestingHeartRate[];
  readonly exercise: readonly RhythmInterval[];
  readonly focusSessions: readonly RhythmInterval[];
  readonly rest: readonly RhythmInterval[];
  readonly meals: readonly RhythmMoment[];
  readonly caffeine: readonly RhythmMoment[];
  readonly deviceUsage: readonly RhythmDeviceUsage[];
}

export type RhythmInputKind = keyof RhythmInputs;

export const RHYTHM_INPUT_KINDS: readonly RhythmInputKind[] = [
  'checkIns',
  'sleepSessions',
  'steps',
  'heartRate',
  'restingHeartRate',
  'exercise',
  'focusSessions',
  'rest',
  'meals',
  'caffeine',
  'deviceUsage',
];

/** A zone that applied until an instant; later instants use the next entry or `timeZone`. */
export interface RhythmTimeZoneChange {
  readonly untilUtc: string;
  readonly timeZone: string;
}

export interface RhythmRequest {
  /** The local calendar day to analyze, `YYYY-MM-DD`. */
  readonly localDate: string;
  /** The current IANA time zone; it applies after the last entry of `timeZoneChanges`. */
  readonly timeZone: string;
  /** Earlier zones, oldest first, for travel within the last 28 days. */
  readonly timeZoneChanges?: readonly RhythmTimeZoneChange[];
  /** The moment of the calculation, ISO 8601 UTC. Later data is ignored; later buckets are typical values only. */
  readonly asOf: string;
  /** Why an input kind has no data, when known (for example `no_consent`). Otherwise an empty kind is `not_recorded`. */
  readonly unavailable?: Partial<Record<RhythmInputKind, MissingReason>>;
}

export type RhythmFactorId =
  | 'personal_rhythm'
  | 'sleep_duration'
  | 'sleep_timing'
  | 'todays_check_in'
  | 'usual_focus_time'
  | 'focus_session'
  | 'context_switching'
  | 'communication_social_video_games_share'
  | 'screen_time'
  | 'heart_rate_vs_resting'
  | 'time_since_break'
  | 'caffeine'
  | 'meal'
  | 'exercise';

/**
 * One input that shaped a value. `effect` is in points on the 0–100 scale. `neutral` factors
 * were considered and did not change the value; caffeine, meals and exercise are always
 * neutral in version 1, listed as context only.
 */
export interface RhythmFactor {
  readonly id: RhythmFactorId;
  readonly direction: 'raised' | 'lowered' | 'neutral';
  readonly effect: number;
  readonly detail: Readonly<Record<string, number | string>>;
}

export type RhythmInsufficientReason =
  | 'too_few_check_in_days'
  | 'too_few_check_ins_near_this_time'
  | 'no_rating_of_this_kind'
  | 'day_skipped_by_time_zone_change';

export type RhythmValue =
  | { readonly status: 'computed'; readonly value: number; readonly factors: readonly RhythmFactor[] }
  | { readonly status: 'insufficient_data'; readonly reasons: readonly RhythmInsufficientReason[] };

export type RhythmState = 'ready' | 'flow' | 'recovery' | 'overdrive';

export interface RhythmBucket {
  readonly start: ZonedTimestamp;
  readonly end: ZonedTimestamp;
  /** Local wall-clock start, `HH:MM`, in the bucket's zone. */
  readonly localTime: string;
  /** 0–47: which half hour of the local day. Two buckets share a slot when clocks go back. */
  readonly slot: number;
  readonly durationMinutes: number;
  /** True when the bucket ended before `asOf`, so the day's own data could be used. */
  readonly observed: boolean;
  readonly energy: RhythmValue;
  readonly focus: RhythmValue;
  readonly overload: RhythmValue;
  /** 0–1; `null` when no value was computed. */
  readonly confidence: number | null;
  readonly state: RhythmState | null;
}

export interface RhythmCurve {
  readonly kind: 'energy' | 'focus' | 'overload';
  readonly points: readonly {
    readonly start: ZonedTimestamp;
    readonly localTime: string;
    readonly value: RhythmValue;
  }[];
  readonly metadata: CalculationMetadata;
}

export type RhythmWindowKind = RhythmState;

export interface RhythmWindow {
  readonly kind: RhythmWindowKind;
  readonly start: ZonedTimestamp;
  readonly end: ZonedTimestamp;
  readonly durationMinutes: number;
  /** Mean confidence of its buckets, 0–1. */
  readonly confidence: number;
  /** `observed`: from the day's own data; `typical`: from the personal rhythm only. */
  readonly basis: 'observed' | 'typical' | 'mixed';
  readonly factors: readonly RhythmFactor[];
}

export interface RhythmWindows {
  readonly kind: RhythmWindowKind;
  readonly windows: readonly RhythmWindow[];
  readonly metadata: CalculationMetadata;
}

export interface RhythmBaseline {
  readonly median7: number | null;
  readonly count7: number;
  readonly median28: number | null;
  readonly count28: number;
}

export type RhythmBaselineId =
  | 'sleepDurationMinutes'
  | 'sleepMidpointMinutes'
  | 'steps'
  | 'restingHeartRate'
  | 'screenOnMinutes'
  | 'caffeineCount'
  | 'mealCount';

export interface RhythmConfidence {
  /** 0–1, or `null` when nothing was computed. */
  readonly score: number | null;
  readonly level: 'low' | 'medium' | 'high' | null;
  readonly components: {
    readonly checkInSupport: number | null;
    readonly history: number;
    readonly todaySignals: number | null;
  };
  readonly metadata: CalculationMetadata;
}

export interface RhythmMissingInput {
  readonly input: RhythmInputKind;
  readonly reason: MissingReason;
}

export interface RhythmAnalysis {
  readonly localDate: string;
  readonly timeZone: string;
  readonly asOf: string;
  readonly status: 'computed' | 'insufficient_data';
  readonly day: {
    readonly start: ZonedTimestamp;
    readonly end: ZonedTimestamp;
    readonly lengthMinutes: number;
    readonly timeZoneChanged: boolean;
    readonly offsetChanged: boolean;
  };
  readonly checkInDays: number;
  /** Days with check-ins still needed before curves appear; 0 once enough. */
  readonly checkInDaysNeeded: number;
  readonly buckets: readonly RhythmBucket[];
  readonly curves: {
    readonly energy: RhythmCurve;
    readonly focus: RhythmCurve;
    readonly overload: RhythmCurve;
  };
  readonly windows: {
    readonly ready: RhythmWindows;
    readonly flow: RhythmWindows;
    readonly recovery: RhythmWindows;
    readonly overdrive: RhythmWindows;
  };
  readonly confidence: RhythmConfidence;
  readonly baselines: Readonly<Record<RhythmBaselineId, RhythmBaseline>>;
  /** Day-level factors: last night's sleep and timing compared with the person's own baselines. */
  readonly factors: readonly RhythmFactor[];
  readonly missingInputs: readonly RhythmMissingInput[];
  readonly disclaimer: string;
  readonly metadata: CalculationMetadata;
}
