import { ValidationError } from '../errors.js';

/**
 * Free-text notes on check-ins and lifestyle events. Counted in Unicode code
 * points, as PostgreSQL counts `varchar(280)`.
 */
export const NOTE_MAX_CHARACTERS = 280;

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
export function normalizeNote(value: unknown, field = 'note'): string | null {
  if (value === undefined || value === null) return null;
  if (typeof value !== 'string') throw new ValidationError(field, 'Expected text or null.');
  if (value.includes('\u0000')) throw new ValidationError(field, 'Must not contain NUL characters.');
  if (LONE_SURROGATE.test(value)) throw new ValidationError(field, 'Must be valid Unicode text.');
  const trimmed = value.replace(EDGE_WHITESPACE, '');
  if (trimmed.length === 0) return null;
  if (codePointLength(trimmed) > NOTE_MAX_CHARACTERS) {
    throw new ValidationError(field, `At most ${NOTE_MAX_CHARACTERS} characters.`);
  }
  return trimmed;
}
