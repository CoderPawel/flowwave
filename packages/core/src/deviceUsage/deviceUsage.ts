import { ValidationError } from '../errors.js';
import type { MissingReason } from '../data/measurement.js';
import { assertNoForbiddenFields } from '../privacy/forbiddenData.js';
import { parseZonedTimestamp, type ZonedTimestamp } from '../time/zonedTimestamp.js';

/**
 * Device usage upload rules shared by the API and, through
 * `test-vectors/device-usage.json`, the phone. See
 * docs/architecture/0019-device-usage-aggregation.md.
 */

/** Broad app categories. Package names are mapped to these on the phone and discarded. */
export const DEVICE_USAGE_CATEGORIES = [
  'work',
  'communication',
  'social',
  'video',
  'games',
  'browser',
  'productivity',
  'health',
  'navigation',
  'other',
] as const;
export type DeviceUsageCategory = (typeof DEVICE_USAGE_CATEGORIES)[number];

/** Why a bucket could not be measured. */
export const DEVICE_USAGE_MISSING_REASONS = ['no_consent', 'source_unavailable'] as const satisfies readonly MissingReason[];
export type DeviceUsageMissingReason = (typeof DEVICE_USAGE_MISSING_REASONS)[number];

export const DEVICE_USAGE_LIMITS = {
  maxBuckets: 200,
  bucketMinutes: 30,
  bucketSeconds: 1800,
  /** Upper bound for unlocks and app switches in one bucket: one per second. */
  maxCountPerBucket: 1800,
  maxClockSkewSeconds: 300,
} as const;

export type DeviceUsageMeasurement =
  | {
      readonly status: 'present';
      readonly screenOnSeconds: number;
      readonly unlockCount: number;
      readonly appSwitchCount: number;
      readonly categorySeconds: Readonly<Record<DeviceUsageCategory, number>>;
    }
  | { readonly status: 'missing'; readonly reason: DeviceUsageMissingReason };

export interface DeviceUsageBucketUpload {
  /** Start of the 30-minute bucket, on a :00 or :30 UTC boundary. */
  readonly bucketStart: ZonedTimestamp;
  /** When the phone computed the bucket; a later computation replaces an earlier one. */
  readonly computedAt: Date;
  readonly measurement: DeviceUsageMeasurement;
}

const PRESENT_KEYS = new Set(['bucketStart', 'computedAt', 'status', 'screenOnSeconds', 'unlockCount', 'appSwitchCount', 'categorySeconds']);
const MISSING_KEYS = new Set(['bucketStart', 'computedAt', 'status', 'reason']);

function objectOf(field: string, value: unknown): Record<string, unknown> {
  if (typeof value !== 'object' || value === null || Array.isArray(value)) {
    throw new ValidationError(field, 'Expected an object.');
  }
  return value as Record<string, unknown>;
}

function secondsOf(field: string, value: unknown, max: number): number {
  if (typeof value !== 'number' || !Number.isInteger(value) || value < 0 || value > max) {
    throw new ValidationError(field, `Expected a whole number from 0 to ${max}.`);
  }
  return value;
}

/** Rejects keys outside the allowlist. Key names are not echoed: an unexpected key could be an app name. */
function onlyKeys(field: string, body: Record<string, unknown>, allowed: ReadonlySet<string>): void {
  const unknown = Object.keys(body).filter((key) => !allowed.has(key));
  if (unknown.length > 0) {
    throw new ValidationError(field, `${unknown.length} unknown field(s).`);
  }
}

/** Validates one bucket of an upload. */
export function parseDeviceUsageBucket(value: unknown, now: Date): DeviceUsageBucketUpload {
  assertNoForbiddenFields(value);
  const body = objectOf('bucket', value);

  let bucketStart: ZonedTimestamp;
  try {
    bucketStart = parseZonedTimestamp(body['bucketStart']);
  } catch (error) {
    throw new ValidationError('bucketStart', error instanceof Error ? error.message : 'Invalid zoned timestamp.');
  }
  const startMs = Date.parse(bucketStart.utc);
  const { bucketSeconds, maxClockSkewSeconds, maxCountPerBucket } = DEVICE_USAGE_LIMITS;
  if (startMs % (bucketSeconds * 1000) !== 0) {
    throw new ValidationError('bucketStart', 'A bucket starts on a :00 or :30 UTC boundary.');
  }
  if (startMs + bucketSeconds * 1000 > now.getTime() + maxClockSkewSeconds * 1000) {
    throw new ValidationError('bucketStart', 'The bucket has not ended yet.');
  }

  const rawComputedAt = body['computedAt'];
  if (typeof rawComputedAt !== 'string' || !rawComputedAt.endsWith('Z') || Number.isNaN(Date.parse(rawComputedAt))) {
    throw new ValidationError('computedAt', 'Expected an ISO 8601 UTC string ending in "Z".');
  }
  const computedAt = new Date(rawComputedAt);
  if (computedAt.getTime() > now.getTime() + maxClockSkewSeconds * 1000) {
    throw new ValidationError('computedAt', 'Must not be in the future.');
  }

  const status = body['status'];
  if (status === 'missing') {
    onlyKeys('bucket', body, MISSING_KEYS);
    const reason = body['reason'];
    if (typeof reason !== 'string' || !(DEVICE_USAGE_MISSING_REASONS as readonly string[]).includes(reason)) {
      throw new ValidationError('reason', `Expected one of: ${DEVICE_USAGE_MISSING_REASONS.join(', ')}.`);
    }
    return { bucketStart, computedAt, measurement: { status: 'missing', reason: reason as DeviceUsageMissingReason } };
  }
  if (status !== 'present') {
    throw new ValidationError('status', 'Expected "present" or "missing".');
  }
  onlyKeys('bucket', body, PRESENT_KEYS);

  const screenOnSeconds = secondsOf('screenOnSeconds', body['screenOnSeconds'], bucketSeconds);
  const unlockCount = secondsOf('unlockCount', body['unlockCount'], maxCountPerBucket);
  const appSwitchCount = secondsOf('appSwitchCount', body['appSwitchCount'], maxCountPerBucket);
  const rawCategories = objectOf('categorySeconds', body['categorySeconds']);
  onlyKeys('categorySeconds', rawCategories, new Set(DEVICE_USAGE_CATEGORIES));
  const categorySeconds = {} as Record<DeviceUsageCategory, number>;
  let total = 0;
  for (const category of DEVICE_USAGE_CATEGORIES) {
    const seconds = secondsOf(`categorySeconds.${category}`, rawCategories[category], bucketSeconds);
    categorySeconds[category] = seconds;
    total += seconds;
  }
  if (total > screenOnSeconds) {
    throw new ValidationError('categorySeconds', 'Category seconds together exceed the screen-active seconds.');
  }
  return {
    bucketStart,
    computedAt,
    measurement: { status: 'present', screenOnSeconds, unlockCount, appSwitchCount, categorySeconds },
  };
}
