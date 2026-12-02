/**
 * Every threshold of rhythm engine version 1. Changing any value changes the
 * results, so it requires a new `RHYTHM_CALCULATION_VERSION`. Formulas and the
 * reasoning behind each value: docs/analytics/rhythm-engine-v1.md.
 */
export const RHYTHM_CALCULATION_VERSION = '1.0.0';

export const RHYTHM_V1 = {
  bucketMinutes: 30,
  slotsPerDay: 48,
  baselineDays: { short: 7, long: 28 },
  /** Fewer daily values than this and a baseline is reported as missing. */
  minBaselineValues: { short: 3, long: 7 },
  /** Days with at least one check-in in the last 28 days before curves appear (MVP scope F10). */
  minCheckInDays: 14,
  /** Weights for check-ins 0, 1, 2 and 3 slots away from the slot being estimated (a 3.5-hour window). */
  rhythmKernel: [4, 3, 2, 1],
  minSlotSamples: 3,
  minSlotSampleDays: 2,
  /** Today's check-in pulls later buckets towards it; its pull halves every 3 hours. */
  checkInHalfLifeMinutes: 180,
  sleep: {
    /** Sleep that ends between 18:00 the evening before and 18:00 on the day counts for the day. */
    windowStartMinutesBeforeDay: 360,
    windowEndMinutesIntoDay: 1080,
    /** Sessions closer than this are one sleep block. */
    mergeGapMinutes: 60,
    pointsPerHourShorter: 5,
    pointsPerHourLonger: 2.5,
    maxPenalty: 15,
    maxBonus: 5,
    midpointToleranceMinutes: 60,
    midpointPointsPer30Minutes: 2.5,
    midpointMaxPenalty: 10,
  },
  focus: {
    /** A slot is a usual focus time when sessions covered it on at least this share of days. */
    usualSessionShare: 0.25,
    usualSessionMinutes: 15,
    usualSessionPoints: 5,
    sessionInBucketMinutes: 15,
    sessionInBucketPoints: 5,
    switchFreeZ: 1,
    switchPointsPerZ: 5,
    switchMaxPenalty: 15,
    attentionAppsShare: 0.5,
    attentionAppsMinScreenSeconds: 300,
    attentionAppsPoints: 5,
  },
  overload: {
    pointsPerZ: 5,
    screenWindowBuckets: 3,
    switchWindowBuckets: 2,
    minSlotBaselineValues: 10,
    breakFreeMinutes: 90,
    breakFullMinutes: 240,
    breakMaxPoints: 15,
    breakScreenOnMaxSeconds: 300,
    /** Heart rate is not read as load while moving this much or exercising. */
    movementStepsPerHour: 3000,
    minRestingDays: 3,
    asleepMinutes: 15,
  },
  robust: {
    /** Makes the median absolute deviation comparable to a standard deviation. */
    madScale: 1.4826,
    zClamp: 3,
    minScale: { screenSeconds: 300, appSwitches: 5, heartRateRelative: 0.03 },
  },
  coverage: {
    minHeartRateMinutes: 10,
    minStepsMinutes: 15,
    usageToleranceSeconds: 60,
    /** A daily screen total from a partly measured day would be too low, so it needs every bucket. */
    minUsageDayShare: 1,
  },
  windows: {
    minConfidence: 0.4,
    ready: { minEnergy: 60, maxOverload: 55, minBuckets: 2 },
    flow: { minFocus: 65, minEnergy: 50, maxOverload: 60, minBuckets: 2 },
    recovery: { maxEnergy: 40, minBuckets: 1, afterOverdriveBuckets: 2 },
    overdrive: { minOverload: 70, minBuckets: 3 },
  },
  confidence: {
    weights: { checkInSupport: 0.5, history: 0.2, todaySignals: 0.3 },
    fullSupportSamples: 8,
    levels: { medium: 0.4, high: 0.7 },
  },
  context: { caffeineLookbackMinutes: 180, mealLookbackMinutes: 90 },
} as const;
