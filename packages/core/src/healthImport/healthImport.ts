import { ValidationError } from '../errors.js';
import { isMissingReason, type MissingReason } from '../data/measurement.js';
import { parseZonedTimestamp, type ZonedTimestamp } from '../time/zonedTimestamp.js';

/**
 * Health Connect upload rules shared by the API and, through
 * `test-vectors/health-import.json`, the phone. See
 * docs/architecture/0018-health-connect-import.md.
 */

export const HEALTH_IMPORT_RECORD_KINDS = [
  'steps',
  'heart_rate',
  'resting_heart_rate',
  'sleep_session',
  'exercise_session',
] as const;
export type HealthImportRecordKind = (typeof HEALTH_IMPORT_RECORD_KINDS)[number];

/** Activity types stored for exercise sessions (`activity_type` in the database). */
export const HEALTH_ACTIVITY_TYPES = ['walking', 'running', 'cycling', 'strength_training', 'sports', 'other'] as const;
export type HealthActivityType = (typeof HEALTH_ACTIVITY_TYPES)[number];

/** Source of buckets computed by Health Connect's aggregate API from every app's data. */
export const HEALTH_CONNECT_AGGREGATE_SOURCE_KEY = 'health_connect:aggregate';
export const HEALTH_CONNECT_SOURCE_KEY_PREFIX = 'health_connect:';

export const HEALTH_IMPORT_LIMITS = {
  maxRecords: 500,
  maxSources: 50,
  maxDataOrigins: 20,
  maxKeyLength: 200,
  maxPackageLength: 150,
  stepsPerHourMax: 100_000,
  heartRateMin: 20,
  heartRateMax: 250,
  sessionMaxMinutes: 1440,
  bucketMinutes: { steps: 60, heart_rate: 5 },
  maxClockSkewSeconds: 300,
} as const;

const ANDROID_PACKAGE = /^[A-Za-z][A-Za-z0-9_]*(\.[A-Za-z][A-Za-z0-9_]*)*$/;

export interface HealthImportSource {
  readonly sourceKey: string;
  /** The app that wrote the data into Health Connect; `null` for the aggregate source. */
  readonly providerPackage: string | null;
}

interface RecordIdentity {
  readonly kind: HealthImportRecordKind;
  readonly sourceKey: string;
  readonly idempotencyKey: string;
  /** Health Connect record ID; `null` for aggregated buckets. */
  readonly sourceRecordId: string | null;
  /** When the source last changed the record; orders versions of it. */
  readonly sourceUpdatedAt: Date;
}

export type SleepStagesValue =
  | {
      readonly status: 'present';
      readonly deepMinutes: number | null;
      readonly lightMinutes: number | null;
      readonly remMinutes: number | null;
      readonly awakeMinutes: number | null;
    }
  | { readonly status: 'missing'; readonly reason: MissingReason };

export type HealthImportRecord =
  | (RecordIdentity & { readonly deleted: true })
  | (RecordIdentity & {
      readonly deleted: false;
      readonly kind: 'steps';
      readonly start: ZonedTimestamp;
      readonly end: ZonedTimestamp;
      readonly count: number;
      readonly dataOrigins: readonly string[];
    })
  | (RecordIdentity & {
      readonly deleted: false;
      readonly kind: 'heart_rate';
      readonly start: ZonedTimestamp;
      readonly end: ZonedTimestamp;
      readonly minBpm: number;
      readonly avgBpm: number;
      readonly maxBpm: number;
      readonly sampleCount: number;
      readonly dataOrigins: readonly string[];
    })
  | (RecordIdentity & {
      readonly deleted: false;
      readonly kind: 'resting_heart_rate';
      readonly at: ZonedTimestamp;
      readonly bpm: number;
    })
  | (RecordIdentity & {
      readonly deleted: false;
      readonly kind: 'sleep_session';
      readonly start: ZonedTimestamp;
      readonly end: ZonedTimestamp;
      readonly stages: SleepStagesValue;
    })
  | (RecordIdentity & {
      readonly deleted: false;
      readonly kind: 'exercise_session';
      readonly start: ZonedTimestamp;
      readonly end: ZonedTimestamp;
      readonly activityType: HealthActivityType;
    });

export interface HealthImportBatch {
  readonly sources: readonly HealthImportSource[];
  readonly records: readonly unknown[];
}

function objectOf(field: string, value: unknown): Record<string, unknown> {
  if (typeof value !== 'object' || value === null || Array.isArray(value)) {
    throw new ValidationError(field, 'Expected an object.');
  }
  return value as Record<string, unknown>;
}

function keyOf(field: string, value: unknown): string {
  if (typeof value !== 'string' || value.trim().length === 0 || value.length > HEALTH_IMPORT_LIMITS.maxKeyLength) {
    throw new ValidationError(field, `Expected a non-blank string of at most ${HEALTH_IMPORT_LIMITS.maxKeyLength} characters.`);
  }
  return value;
}

function packageOf(field: string, value: unknown): string {
  if (typeof value !== 'string' || value.length > HEALTH_IMPORT_LIMITS.maxPackageLength || !ANDROID_PACKAGE.test(value)) {
    throw new ValidationError(field, 'Expected an Android package name.');
  }
  return value;
}

function zoned(field: string, value: unknown): ZonedTimestamp {
  try {
    return parseZonedTimestamp(value);
  } catch (error) {
    throw new ValidationError(field, error instanceof Error ? error.message : 'Invalid zoned timestamp.');
  }
}

function instantOf(field: string, value: unknown): Date {
  if (typeof value !== 'string' || !value.endsWith('Z')) {
    throw new ValidationError(field, 'Expected an ISO 8601 UTC string ending in "Z".');
  }
  const date = new Date(value);
  if (Number.isNaN(date.getTime())) throw new ValidationError(field, 'Not a valid date-time.');
  return date;
}

function integerIn(field: string, value: unknown, min: number, max: number): number {
  if (typeof value !== 'number' || !Number.isInteger(value) || value < min || value > max) {
    throw new ValidationError(field, `Expected a whole number from ${min} to ${max}.`);
  }
  return value;
}

function numberIn(field: string, value: unknown, min: number, max: number): number {
  if (typeof value !== 'number' || !Number.isFinite(value) || value < min || value > max) {
    throw new ValidationError(field, `Expected a number from ${min} to ${max}.`);
  }
  return value;
}

function originsOf(value: unknown): string[] {
  if (!Array.isArray(value) || value.length === 0 || value.length > HEALTH_IMPORT_LIMITS.maxDataOrigins) {
    throw new ValidationError('dataOrigins', `Expected 1 to ${HEALTH_IMPORT_LIMITS.maxDataOrigins} package names.`);
  }
  const origins = [...new Set(value.map((origin, index) => packageOf(`dataOrigins[${index}]`, origin)))];
  return origins.sort();
}

/** Validates the source list of a batch. Source keys must be unique. */
export function parseHealthImportSources(value: unknown): HealthImportSource[] {
  if (!Array.isArray(value) || value.length > HEALTH_IMPORT_LIMITS.maxSources) {
    throw new ValidationError('sources', `Expected at most ${HEALTH_IMPORT_LIMITS.maxSources} sources.`);
  }
  const seen = new Set<string>();
  return value.map((item, index) => {
    const body = objectOf(`sources[${index}]`, item);
    const sourceKey = keyOf(`sources[${index}].sourceKey`, body['sourceKey']);
    if (seen.has(sourceKey)) throw new ValidationError(`sources[${index}].sourceKey`, 'Listed twice.');
    seen.add(sourceKey);
    if (sourceKey === HEALTH_CONNECT_AGGREGATE_SOURCE_KEY) {
      if (body['providerPackage'] !== undefined && body['providerPackage'] !== null) {
        throw new ValidationError(`sources[${index}].providerPackage`, 'The aggregate source has no provider.');
      }
      return { sourceKey, providerPackage: null };
    }
    if (!sourceKey.startsWith(HEALTH_CONNECT_SOURCE_KEY_PREFIX)) {
      throw new ValidationError(`sources[${index}].sourceKey`, `Expected "${HEALTH_CONNECT_SOURCE_KEY_PREFIX}<package>".`);
    }
    const providerPackage = packageOf(`sources[${index}].providerPackage`, body['providerPackage']);
    if (sourceKey !== `${HEALTH_CONNECT_SOURCE_KEY_PREFIX}${providerPackage}`) {
      throw new ValidationError(`sources[${index}].sourceKey`, 'Must be built from the provider package.');
    }
    return { sourceKey, providerPackage };
  });
}

function checkWindow(kind: 'steps' | 'heart_rate', start: ZonedTimestamp, end: ZonedTimestamp): void {
  const minutes = HEALTH_IMPORT_LIMITS.bucketMinutes[kind];
  const startMs = Date.parse(start.utc);
  if (Date.parse(end.utc) - startMs !== minutes * 60_000) {
    throw new ValidationError('end', `A ${kind} bucket lasts exactly ${minutes} minutes.`);
  }
  if (startMs % (minutes * 60_000) !== 0) {
    throw new ValidationError('start', `A ${kind} bucket starts on a whole ${minutes}-minute UTC boundary.`);
  }
}

function checkSession(start: ZonedTimestamp, end: ZonedTimestamp): number {
  const minutes = (Date.parse(end.utc) - Date.parse(start.utc)) / 60_000;
  if (minutes <= 0 || minutes > HEALTH_IMPORT_LIMITS.sessionMaxMinutes) {
    throw new ValidationError('end', `Must be after the start and at most ${HEALTH_IMPORT_LIMITS.sessionMaxMinutes} minutes later.`);
  }
  return minutes;
}

function checkNotFuture(field: string, at: ZonedTimestamp, now: Date): void {
  if (Date.parse(at.utc) > now.getTime() + HEALTH_IMPORT_LIMITS.maxClockSkewSeconds * 1000) {
    throw new ValidationError(field, 'Must not be in the future.');
  }
}

function stagesOf(value: unknown, sessionMinutes: number): SleepStagesValue {
  const body = objectOf('stages', value);
  if (body['status'] === 'missing') {
    if (!isMissingReason(body['reason'])) throw new ValidationError('stages.reason', 'Unknown missing reason.');
    return { status: 'missing', reason: body['reason'] };
  }
  if (body['status'] !== 'present') throw new ValidationError('stages.status', 'Expected "present" or "missing".');
  const minutes = (field: string): number | null => {
    const raw = body[field];
    return raw === undefined || raw === null ? null : integerIn(`stages.${field}`, raw, 0, 1440);
  };
  const stages = {
    status: 'present' as const,
    deepMinutes: minutes('deepMinutes'),
    lightMinutes: minutes('lightMinutes'),
    remMinutes: minutes('remMinutes'),
    awakeMinutes: minutes('awakeMinutes'),
  };
  const values = [stages.deepMinutes, stages.lightMinutes, stages.remMinutes, stages.awakeMinutes];
  if (values.every((v) => v === null)) {
    throw new ValidationError('stages', 'Present stages need at least one duration; use status "missing" otherwise.');
  }
  if (values.reduce<number>((sum, v) => sum + (v ?? 0), 0) > Math.ceil(sessionMinutes)) {
    throw new ValidationError('stages', 'Stages are longer than the session.');
  }
  return stages;
}

/**
 * Validates one record of a batch. `sourceKeys` are the keys listed in the
 * batch's sources; aggregated buckets must use the aggregate source and
 * records must use a provider's source.
 */
export function parseHealthImportRecord(value: unknown, sourceKeys: ReadonlySet<string>, now: Date): HealthImportRecord {
  const body = objectOf('record', value);
  const kind = body['kind'];
  if (typeof kind !== 'string' || !(HEALTH_IMPORT_RECORD_KINDS as readonly string[]).includes(kind)) {
    throw new ValidationError('kind', `Expected one of: ${HEALTH_IMPORT_RECORD_KINDS.join(', ')}.`);
  }
  const recordKind = kind as HealthImportRecordKind;
  const sourceKey = keyOf('sourceKey', body['sourceKey']);
  if (!sourceKeys.has(sourceKey)) throw new ValidationError('sourceKey', 'Not listed in the batch sources.');
  const aggregated = recordKind === 'steps' || recordKind === 'heart_rate';
  if (aggregated !== (sourceKey === HEALTH_CONNECT_AGGREGATE_SOURCE_KEY)) {
    throw new ValidationError(
      'sourceKey',
      aggregated ? 'Aggregated buckets belong to the aggregate source.' : 'Records belong to the app that wrote them.',
    );
  }
  const rawRecordId = body['sourceRecordId'];
  let sourceRecordId: string | null = null;
  if (aggregated) {
    if (rawRecordId !== undefined && rawRecordId !== null) {
      throw new ValidationError('sourceRecordId', 'Aggregated buckets have no record ID.');
    }
  } else {
    sourceRecordId = keyOf('sourceRecordId', rawRecordId);
  }
  const identity = {
    sourceKey,
    idempotencyKey: keyOf('idempotencyKey', body['idempotencyKey']),
    sourceRecordId,
    sourceUpdatedAt: instantOf('sourceUpdatedAt', body['sourceUpdatedAt']),
  };
  const deleted = body['deleted'];
  if (typeof deleted !== 'boolean') throw new ValidationError('deleted', 'Expected true or false.');
  if (deleted) return { ...identity, kind: recordKind, deleted: true };

  const { heartRateMin: low, heartRateMax: high } = HEALTH_IMPORT_LIMITS;
  switch (recordKind) {
    case 'steps': {
      const start = zoned('start', body['start']);
      const end = zoned('end', body['end']);
      checkWindow('steps', start, end);
      checkNotFuture('start', start, now);
      return {
        ...identity,
        kind: 'steps',
        deleted: false,
        start,
        end,
        count: integerIn('count', body['count'], 0, HEALTH_IMPORT_LIMITS.stepsPerHourMax),
        dataOrigins: originsOf(body['dataOrigins']),
      };
    }
    case 'heart_rate': {
      const start = zoned('start', body['start']);
      const end = zoned('end', body['end']);
      checkWindow('heart_rate', start, end);
      checkNotFuture('start', start, now);
      const minBpm = numberIn('minBpm', body['minBpm'], low, high);
      const avgBpm = numberIn('avgBpm', body['avgBpm'], low, high);
      const maxBpm = numberIn('maxBpm', body['maxBpm'], low, high);
      if (!(minBpm <= avgBpm && avgBpm <= maxBpm)) {
        throw new ValidationError('avgBpm', 'Expected minBpm ≤ avgBpm ≤ maxBpm.');
      }
      return {
        ...identity,
        kind: 'heart_rate',
        deleted: false,
        start,
        end,
        minBpm,
        avgBpm,
        maxBpm,
        sampleCount: integerIn('sampleCount', body['sampleCount'], 1, 1_000_000),
        dataOrigins: originsOf(body['dataOrigins']),
      };
    }
    case 'resting_heart_rate': {
      const at = zoned('at', body['at']);
      checkNotFuture('at', at, now);
      return { ...identity, kind: 'resting_heart_rate', deleted: false, at, bpm: numberIn('bpm', body['bpm'], low, high) };
    }
    case 'sleep_session': {
      const start = zoned('start', body['start']);
      const end = zoned('end', body['end']);
      const minutes = checkSession(start, end);
      checkNotFuture('end', end, now);
      return { ...identity, kind: 'sleep_session', deleted: false, start, end, stages: stagesOf(body['stages'], minutes) };
    }
    case 'exercise_session': {
      const start = zoned('start', body['start']);
      const end = zoned('end', body['end']);
      checkSession(start, end);
      checkNotFuture('end', end, now);
      const activityType = body['activityType'];
      if (typeof activityType !== 'string' || !(HEALTH_ACTIVITY_TYPES as readonly string[]).includes(activityType)) {
        throw new ValidationError('activityType', `Expected one of: ${HEALTH_ACTIVITY_TYPES.join(', ')}.`);
      }
      return {
        ...identity,
        kind: 'exercise_session',
        deleted: false,
        start,
        end,
        activityType: activityType as HealthActivityType,
      };
    }
  }
}

/** Origin of sessions entered by hand in FlowWave; they win over imported ones. */
export const MANUAL_ENTRY_ORIGIN = 'manual_entry';

export interface SessionCandidate {
  readonly id: string;
  /** Package of the app that wrote it, or `manual_entry`. */
  readonly origin: string;
  readonly startUtc: string;
  readonly endUtc: string;
  /** Sleep sessions with detailed stages are preferred. */
  readonly hasStages?: boolean;
}

function preference(a: SessionCandidate, b: SessionCandidate): number {
  const manual = Number(b.origin === MANUAL_ENTRY_ORIGIN) - Number(a.origin === MANUAL_ENTRY_ORIGIN);
  if (manual !== 0) return manual;
  const stages = Number(b.hasStages === true) - Number(a.hasStages === true);
  if (stages !== 0) return stages;
  const length = (s: SessionCandidate): number => Date.parse(s.endUtc) - Date.parse(s.startUtc);
  const longer = length(b) - length(a);
  if (longer !== 0) return longer;
  if (a.origin !== b.origin) return a.origin < b.origin ? -1 : 1;
  return a.id < b.id ? -1 : a.id > b.id ? 1 : 0;
}

/**
 * Two sessions from different origins are the same activity recorded twice
 * when they overlap by at least half of the shorter one.
 */
export function isDuplicateSession(a: SessionCandidate, b: SessionCandidate): boolean {
  if (a.origin === b.origin) return false;
  const aStart = Date.parse(a.startUtc);
  const aEnd = Date.parse(a.endUtc);
  const bStart = Date.parse(b.startUtc);
  const bEnd = Date.parse(b.endUtc);
  const overlap = Math.min(aEnd, bEnd) - Math.max(aStart, bStart);
  const shorter = Math.min(aEnd - aStart, bEnd - bStart);
  return overlap > 0 && overlap * 2 >= shorter;
}

/**
 * The sessions readers use: duplicates from other origins are dropped in
 * favour of a manual entry, then detailed stages, then the longer session,
 * then package name and ID. Returned in start order.
 */
export function selectSessions<T extends SessionCandidate>(sessions: readonly T[]): T[] {
  const chosen: T[] = [];
  for (const candidate of [...sessions].sort(preference)) {
    if (!chosen.some((kept) => isDuplicateSession(kept, candidate))) chosen.push(candidate);
  }
  return chosen.sort((a, b) => Date.parse(a.startUtc) - Date.parse(b.startUtc) || (a.id < b.id ? -1 : 1));
}

export interface DailyValueCandidate {
  readonly id: string;
  readonly origin: string;
  readonly atUtc: string;
  /** Calendar date in the zone where it was measured. */
  readonly localDate: string;
}

/** One resting heart rate per local date: the latest measurement, then by package name and ID. */
export function selectDailyValues<T extends DailyValueCandidate>(values: readonly T[]): T[] {
  const byDate = new Map<string, T>();
  for (const value of values) {
    const current = byDate.get(value.localDate);
    if (current === undefined || laterOrPreferred(value, current)) byDate.set(value.localDate, value);
  }
  return [...byDate.values()].sort((a, b) => (a.localDate < b.localDate ? -1 : 1));
}

function laterOrPreferred(a: DailyValueCandidate, b: DailyValueCandidate): boolean {
  const time = Date.parse(a.atUtc) - Date.parse(b.atUtc);
  if (time !== 0) return time > 0;
  if (a.origin !== b.origin) return a.origin < b.origin;
  return a.id < b.id;
}
