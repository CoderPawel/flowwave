import { IdempotencyConflictError, ValidationError } from '../errors.js';
import { parseZonedTimestamp, type ZonedTimestamp } from '../time/zonedTimestamp.js';

/**
 * Self check-in rules shared by the API and, through
 * `test-vectors/check-in.json`, the phone. See
 * docs/architecture/0016-self-check-in.md.
 */

/** Form version 1 is the earlier energy (1–5) and sleep form; this is the step 6 form. */
export const CHECK_IN_FORM_VERSION = 2;

export const CHECK_IN_PRIMARY_FIELDS = ['energy', 'focus', 'overload'] as const;
export const CHECK_IN_OPTIONAL_FIELDS = ['mood', 'sleepiness', 'stress'] as const;

export type CheckInPrimaryField = (typeof CHECK_IN_PRIMARY_FIELDS)[number];
export type CheckInOptionalField = (typeof CHECK_IN_OPTIONAL_FIELDS)[number];
export type CheckInScaleField = CheckInPrimaryField | CheckInOptionalField;

export const CHECK_IN_SCALES: Readonly<Record<CheckInScaleField, { readonly min: number; readonly max: number }>> = {
  energy: { min: 1, max: 10 },
  focus: { min: 1, max: 10 },
  overload: { min: 1, max: 10 },
  mood: { min: 1, max: 5 },
  sleepiness: { min: 1, max: 5 },
  stress: { min: 1, max: 5 },
};

/** Counted in Unicode code points, as PostgreSQL counts `varchar(280)`. */
export const CHECK_IN_NOTE_MAX_CHARACTERS = 280;
export const CHECK_IN_EDIT_WINDOW_MINUTES = 15;
/** Check-ins are saved offline, but not dated in the future beyond clock drift. */
export const CHECK_IN_MAX_CLOCK_SKEW_SECONDS = 300;

const MAX_VERSION = 2_147_483_647;

export interface CheckInValues {
  readonly energy: number;
  readonly focus: number;
  readonly overload: number;
  /** `null`: the user skipped it (stored as missing with reason `user_skipped`). */
  readonly mood: number | null;
  readonly sleepiness: number | null;
  readonly stress: number | null;
  readonly note: string | null;
}

/** One saved version of a check-in, as the phone sends it. */
export interface CheckInVersion {
  /** 1 when created, plus one for each saved edit. */
  readonly version: number;
  readonly recordedAt: ZonedTimestamp;
  /** When this version was saved on the phone; used for the edit window. */
  readonly changedAt: ZonedTimestamp;
  readonly values: CheckInValues;
}

/** What the server holds for a check-in. */
export interface StoredCheckInVersion {
  readonly version: number;
  readonly recordedAt: ZonedTimestamp;
  readonly values: CheckInValues;
}

export type CheckInWriteOutcome = 'created' | 'updated' | 'unchanged' | 'superseded';

// The characters Dart's String.trim removes, so phone and server trim alike.
const EDGE_WHITESPACE =
  /^[\t\n\v\f\r \u0085\u00a0\u1680\u2000-\u200a\u2028\u2029\u202f\u205f\u3000\ufeff]+|[\t\n\v\f\r \u0085\u00a0\u1680\u2000-\u200a\u2028\u2029\u202f\u205f\u3000\ufeff]+$/g;
const LONE_SURROGATE = /[\ud800-\udbff](?![\udc00-\udfff])|(?<![\ud800-\udbff])[\udc00-\udfff]/;

export function codePointLength(text: string): number {
  let length = 0;
  for (const _ of text) length += 1;
  return length;
}

/** Trims the note; an empty note is no note. */
export function normalizeCheckInNote(value: unknown): string | null {
  if (value === undefined || value === null) return null;
  if (typeof value !== 'string') throw new ValidationError('note', 'Expected text or null.');
  if (value.includes('\u0000')) throw new ValidationError('note', 'Must not contain NUL characters.');
  if (LONE_SURROGATE.test(value)) throw new ValidationError('note', 'Must be valid Unicode text.');
  const trimmed = value.replace(EDGE_WHITESPACE, '');
  if (trimmed.length === 0) return null;
  if (codePointLength(trimmed) > CHECK_IN_NOTE_MAX_CHARACTERS) {
    throw new ValidationError('note', `At most ${CHECK_IN_NOTE_MAX_CHARACTERS} characters.`);
  }
  return trimmed;
}

function scaleValue(field: CheckInScaleField, value: unknown): number {
  const { min, max } = CHECK_IN_SCALES[field];
  if (typeof value !== 'number' || !Number.isInteger(value) || value < min || value > max) {
    throw new ValidationError(field, `Expected a whole number from ${min} to ${max}.`);
  }
  return value;
}

function optionalScaleValue(field: CheckInOptionalField, value: unknown): number | null {
  return value === undefined || value === null ? null : scaleValue(field, value);
}

function zoned(field: 'recordedAt' | 'changedAt', value: unknown): ZonedTimestamp {
  try {
    return parseZonedTimestamp(value);
  } catch (error) {
    throw new ValidationError(field, error instanceof Error ? error.message : 'Invalid zoned timestamp.');
  }
}

/** Validates one check-in version received from the phone. */
export function parseCheckInVersion(input: unknown, now: Date): CheckInVersion {
  if (typeof input !== 'object' || input === null || Array.isArray(input)) {
    throw new ValidationError('checkIn', 'Expected an object.');
  }
  const body = input as Record<string, unknown>;
  const version = body['version'];
  if (typeof version !== 'number' || !Number.isInteger(version) || version < 1 || version > MAX_VERSION) {
    throw new ValidationError('version', 'Expected a whole number of at least 1.');
  }
  const recordedAt = zoned('recordedAt', body['recordedAt']);
  const changedAt = zoned('changedAt', body['changedAt']);
  const values: CheckInValues = {
    energy: scaleValue('energy', body['energy']),
    focus: scaleValue('focus', body['focus']),
    overload: scaleValue('overload', body['overload']),
    mood: optionalScaleValue('mood', body['mood']),
    sleepiness: optionalScaleValue('sleepiness', body['sleepiness']),
    stress: optionalScaleValue('stress', body['stress']),
    note: normalizeCheckInNote(body['note']),
  };

  const latest = now.getTime() + CHECK_IN_MAX_CLOCK_SKEW_SECONDS * 1000;
  const recorded = Date.parse(recordedAt.utc);
  const changed = Date.parse(changedAt.utc);
  if (recorded > latest) throw new ValidationError('recordedAt', 'Must not be in the future.');
  if (changed > latest) throw new ValidationError('changedAt', 'Must not be in the future.');
  if (changed < recorded) throw new ValidationError('changedAt', 'Must not be before recordedAt.');
  if (changed - recorded > CHECK_IN_EDIT_WINDOW_MINUTES * 60_000) {
    throw new ValidationError('changedAt', `A check-in can be changed for ${CHECK_IN_EDIT_WINDOW_MINUTES} minutes only.`);
  }
  return { version, recordedAt, changedAt, values };
}

function sameZoned(a: ZonedTimestamp, b: ZonedTimestamp): boolean {
  return a.utc === b.utc && a.timeZone === b.timeZone && a.utcOffsetMinutes === b.utcOffsetMinutes;
}

/** Same time and values; `changedAt` and `version` are not content. */
export function sameCheckInContent(
  a: Pick<CheckInVersion, 'recordedAt' | 'values'>,
  b: Pick<CheckInVersion, 'recordedAt' | 'values'>,
): boolean {
  return (
    sameZoned(a.recordedAt, b.recordedAt) &&
    a.values.energy === b.values.energy &&
    a.values.focus === b.values.focus &&
    a.values.overload === b.values.overload &&
    a.values.mood === b.values.mood &&
    a.values.sleepiness === b.values.sleepiness &&
    a.values.stress === b.values.stress &&
    a.values.note === b.values.note
  );
}

/**
 * Decides what a received version does to the stored check-in. Versions can
 * arrive in any order and any number of times: the highest one wins, and a
 * repeated version must have the same content.
 */
export function resolveCheckInWrite(
  checkInId: string,
  stored: StoredCheckInVersion | null,
  incoming: CheckInVersion,
): CheckInWriteOutcome {
  if (stored === null) return 'created';
  if (incoming.version < stored.version) return 'superseded';
  if (incoming.version === stored.version) {
    if (sameCheckInContent(stored, incoming)) return 'unchanged';
    throw new IdempotencyConflictError(`${checkInId}@${incoming.version}`);
  }
  if (!sameZoned(stored.recordedAt, incoming.recordedAt)) {
    throw new ValidationError('recordedAt', 'The time of a check-in cannot change.');
  }
  return 'updated';
}
