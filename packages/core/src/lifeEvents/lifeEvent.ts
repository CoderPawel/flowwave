import { normalizeNote } from '../data/note.js';
import { ConflictError, ValidationError } from '../errors.js';
import { resolveVersionedWrite, type VersionedWriteOutcome } from '../sync/versionedWrite.js';
import { parseZonedTimestamp, type ZonedTimestamp } from '../time/zonedTimestamp.js';

/**
 * Lifestyle event rules shared by the API and, through
 * `test-vectors/life-events.json`, the phone. See
 * docs/architecture/0017-lifestyle-events.md and, for `sleep`,
 * docs/architecture/0018-health-connect-import.md.
 */

export const LIFE_EVENT_TYPES = ['meal', 'caffeine', 'exercise', 'rest', 'focus', 'sleep'] as const;
export type LifeEventType = (typeof LIFE_EVENT_TYPES)[number];

/**
 * The choice of each type, as stored. The phone labels meal sizes light,
 * normal and heavy, and exercise intensity `hard` as intense.
 */
export const LIFE_EVENT_CHOICES = {
  meal: ['small', 'medium', 'large'],
  caffeine: ['coffee', 'tea', 'energy_drink', 'other'],
  exercise: ['light', 'moderate', 'hard'],
  rest: ['short_break', 'walk', 'nap', 'screen_free'],
  focus: [],
  sleep: [],
} as const satisfies Record<LifeEventType, readonly string[]>;

export type MealSize = (typeof LIFE_EVENT_CHOICES.meal)[number];
export type CaffeineDrink = (typeof LIFE_EVENT_CHOICES.caffeine)[number];
export type ExerciseIntensity = (typeof LIFE_EVENT_CHOICES.exercise)[number];
export type RestKind = (typeof LIFE_EVENT_CHOICES.rest)[number];

export const CAFFEINE_AMOUNTS = ['small', 'medium', 'large'] as const;
export type CaffeineAmount = (typeof CAFFEINE_AMOUNTS)[number];

/** Allowed length of the events that have a duration, in minutes. */
export const LIFE_EVENT_DURATION_MINUTES = {
  exercise: { min: 1, max: 600 },
  rest: { min: 1, max: 720 },
  /** A focus session may be shorter than a minute; it must just end after it starts. */
  focus: { min: 0, max: 1440 },
  /** A night entered by hand: bedtime to wake time. */
  sleep: { min: 30, max: 1080 },
} as const;

/** Events are saved offline, but not dated in the future beyond clock drift. */
export const LIFE_EVENT_MAX_CLOCK_SKEW_SECONDS = 300;

const MAX_VERSION = 2_147_483_647;
const INSTANT_TYPES: readonly LifeEventType[] = ['meal', 'caffeine'];

/** One saved version of an event, as the phone sends it. */
export interface LifeEventVersion {
  /** 1 when created, plus one for each saved change. */
  readonly version: number;
  readonly type: LifeEventType;
  /** When it happened, or started. */
  readonly startAt: ZonedTimestamp;
  /** `null` for meals and caffeine, and for a focus session still running. */
  readonly endAt: ZonedTimestamp | null;
  /** One of `LIFE_EVENT_CHOICES[type]`; `null` for a focus session and sleep. */
  readonly choice: string | null;
  /** Caffeine only; `null` when the user left it out. */
  readonly amount: CaffeineAmount | null;
  readonly note: string | null;
  /** A deletion is a version too, so it synchronizes and can be undone. */
  readonly deleted: boolean;
}

export type LifeEventWriteOutcome = VersionedWriteOutcome;

function isLifeEventType(value: unknown): value is LifeEventType {
  return typeof value === 'string' && (LIFE_EVENT_TYPES as readonly string[]).includes(value);
}

function zoned(field: 'startAt' | 'endAt', value: unknown): ZonedTimestamp {
  try {
    return parseZonedTimestamp(value);
  } catch (error) {
    throw new ValidationError(field, error instanceof Error ? error.message : 'Invalid zoned timestamp.');
  }
}

function choiceOf(type: LifeEventType, value: unknown): string | null {
  const choices: readonly string[] = LIFE_EVENT_CHOICES[type];
  if (choices.length === 0) {
    if (value === undefined || value === null) return null;
    throw new ValidationError('choice', `A ${type} event has no choice.`);
  }
  if (typeof value !== 'string' || !choices.includes(value)) {
    throw new ValidationError('choice', `Expected one of: ${choices.join(', ')}.`);
  }
  return value;
}

function amountOf(type: LifeEventType, value: unknown): CaffeineAmount | null {
  if (value === undefined || value === null) return null;
  if (type !== 'caffeine') throw new ValidationError('amount', 'Only caffeine has an amount.');
  if (typeof value !== 'string' || !(CAFFEINE_AMOUNTS as readonly string[]).includes(value)) {
    throw new ValidationError('amount', `Expected one of: ${CAFFEINE_AMOUNTS.join(', ')}, or null.`);
  }
  return value as CaffeineAmount;
}

function checkTimes(type: LifeEventType, startAt: ZonedTimestamp, endAt: ZonedTimestamp | null, now: Date): void {
  const latest = now.getTime() + LIFE_EVENT_MAX_CLOCK_SKEW_SECONDS * 1000;
  const start = Date.parse(startAt.utc);
  if (start > latest) throw new ValidationError('startAt', 'Must not be in the future.');
  if (INSTANT_TYPES.includes(type)) {
    if (endAt !== null) throw new ValidationError('endAt', `A ${type} event has one time only.`);
    return;
  }
  if (endAt === null) {
    if (type === 'focus') return;
    throw new ValidationError('endAt', `A ${type} event needs an end.`);
  }
  const end = Date.parse(endAt.utc);
  if (end > latest) throw new ValidationError('endAt', 'Must not be in the future.');
  const { min, max } = LIFE_EVENT_DURATION_MINUTES[type as keyof typeof LIFE_EVENT_DURATION_MINUTES];
  const minutes = (end - start) / 60_000;
  if (end <= start || minutes < min || minutes > max) {
    throw new ValidationError(
      'endAt',
      min === 0
        ? `Must be after the start and at most ${max} minutes later.`
        : `Must be ${min} to ${max} minutes after the start.`,
    );
  }
}

/** Validates one event version received from the phone. */
export function parseLifeEventVersion(input: unknown, now: Date): LifeEventVersion {
  if (typeof input !== 'object' || input === null || Array.isArray(input)) {
    throw new ValidationError('lifeEvent', 'Expected an object.');
  }
  const body = input as Record<string, unknown>;
  const version = body['version'];
  if (typeof version !== 'number' || !Number.isInteger(version) || version < 1 || version > MAX_VERSION) {
    throw new ValidationError('version', 'Expected a whole number of at least 1.');
  }
  const type = body['type'];
  if (!isLifeEventType(type)) {
    throw new ValidationError('type', `Expected one of: ${LIFE_EVENT_TYPES.join(', ')}.`);
  }
  const choice = choiceOf(type, body['choice']);
  const amount = amountOf(type, body['amount']);
  const startAt = zoned('startAt', body['startAt']);
  const rawEnd = body['endAt'];
  const endAt = rawEnd === undefined || rawEnd === null ? null : zoned('endAt', rawEnd);
  const note = normalizeNote(body['note']);
  const deleted = body['deleted'];
  if (typeof deleted !== 'boolean') throw new ValidationError('deleted', 'Expected true or false.');
  checkTimes(type, startAt, endAt, now);
  return { version, type, startAt, endAt, choice, amount, note, deleted };
}

function sameZoned(a: ZonedTimestamp | null, b: ZonedTimestamp | null): boolean {
  if (a === null || b === null) return a === b;
  return a.utc === b.utc && a.timeZone === b.timeZone && a.utcOffsetMinutes === b.utcOffsetMinutes;
}

/** Everything except the version is content. */
export function sameLifeEventContent(a: LifeEventVersion, b: LifeEventVersion): boolean {
  return (
    a.type === b.type &&
    sameZoned(a.startAt, b.startAt) &&
    sameZoned(a.endAt, b.endAt) &&
    a.choice === b.choice &&
    a.amount === b.amount &&
    a.note === b.note &&
    a.deleted === b.deleted
  );
}

/**
 * Decides what a received version does to the stored event: the highest
 * version wins (`resolveVersionedWrite`), and the type of an event never
 * changes.
 */
export function resolveLifeEventWrite(
  eventId: string,
  stored: LifeEventVersion | null,
  incoming: LifeEventVersion,
): LifeEventWriteOutcome {
  if (stored !== null && stored.type !== incoming.type) {
    throw new ConflictError('id', 'This ID is used by an event of another type.');
  }
  return resolveVersionedWrite(eventId, stored, incoming, sameLifeEventContent);
}
