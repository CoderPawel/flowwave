import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { describe, it } from 'node:test';
import {
  CHECK_IN_EDIT_WINDOW_MINUTES,
  CHECK_IN_FORM_VERSION,
  CHECK_IN_MAX_CLOCK_SKEW_SECONDS,
  CHECK_IN_NOTE_MAX_CHARACTERS,
  CHECK_IN_SCALES,
  FlowWaveError,
  ValidationError,
  codePointLength,
  parseCheckInVersion,
  resolveCheckInWrite,
} from '../src/index.js';

type Body = Record<string, unknown>;

interface ParseCase {
  readonly name: string;
  readonly valid: boolean;
  readonly field?: string;
  readonly patch?: Body;
  readonly remove?: string[];
  readonly noteRepeat?: { readonly text: string; readonly times: number };
  readonly notePadding?: string;
  readonly expected?: Body;
  readonly serverOnly?: boolean;
}

interface WriteSide {
  readonly version: number;
  readonly patch?: Body;
}

interface WriteCase {
  readonly name: string;
  readonly stored: WriteSide | null;
  readonly incoming: WriteSide;
  readonly outcome?: string;
  readonly error?: string;
}

interface CheckInVectors {
  readonly constants: {
    readonly formVersion: number;
    readonly scales: Record<string, [number, number]>;
    readonly noteMaxCharacters: number;
    readonly editWindowMinutes: number;
    readonly maxClockSkewSeconds: number;
  };
  readonly now: string;
  readonly base: Body;
  readonly parse: ParseCase[];
  readonly write: WriteCase[];
}

// Compiled tests run from dist/test; the vectors stay next to the sources.
const vectors = JSON.parse(
  readFileSync(new URL('../../test-vectors/check-in.json', import.meta.url), 'utf8'),
) as CheckInVectors;
const now = new Date(vectors.now);

function body(testCase: Omit<ParseCase, 'name' | 'valid'>): Body {
  const result: Body = { ...vectors.base, ...testCase.patch };
  for (const key of testCase.remove ?? []) delete result[key];
  if (testCase.noteRepeat) {
    result['note'] = testCase.noteRepeat.text.repeat(testCase.noteRepeat.times) + (testCase.notePadding ?? '');
  }
  return result;
}

function errorKey(error: unknown): string {
  if (error instanceof ValidationError) return `validation_failed:${error.field}`;
  if (error instanceof FlowWaveError) return error.code;
  throw error;
}

describe('shared check-in vectors (also checked by the Flutter app)', () => {
  it('list the constants of @flowwave/core', () => {
    assert.deepEqual(vectors.constants, {
      formVersion: CHECK_IN_FORM_VERSION,
      scales: Object.fromEntries(Object.entries(CHECK_IN_SCALES).map(([field, { min, max }]) => [field, [min, max]])),
      noteMaxCharacters: CHECK_IN_NOTE_MAX_CHARACTERS,
      editWindowMinutes: CHECK_IN_EDIT_WINDOW_MINUTES,
      maxClockSkewSeconds: CHECK_IN_MAX_CLOCK_SKEW_SECONDS,
    });
  });

  for (const testCase of vectors.parse) {
    it(`parse: ${testCase.name}`, () => {
      const input = body(testCase);
      if (!testCase.valid) {
        assert.throws(
          () => parseCheckInVersion(input, now),
          (error: unknown) => error instanceof ValidationError && error.field === testCase.field,
        );
        return;
      }
      const parsed = parseCheckInVersion(input, now);
      for (const [key, value] of Object.entries(testCase.expected ?? {})) {
        assert.deepEqual(parsed.values[key as keyof typeof parsed.values], value, key);
      }
    });
  }

  for (const testCase of vectors.write) {
    it(`write: ${testCase.name}`, () => {
      const stored = testCase.stored ? parseCheckInVersion(body({ patch: { ...testCase.stored.patch, version: testCase.stored.version } }), now) : null;
      const incoming = parseCheckInVersion(body({ patch: { ...testCase.incoming.patch, version: testCase.incoming.version } }), now);
      if (testCase.error) {
        assert.throws(
          () => resolveCheckInWrite('6d9c0a3e-0c1f-4b8e-9a51-2a6f0f8d1001', stored, incoming),
          (error: unknown) => errorKey(error) === testCase.error,
        );
        return;
      }
      assert.equal(resolveCheckInWrite('6d9c0a3e-0c1f-4b8e-9a51-2a6f0f8d1001', stored, incoming), testCase.outcome);
    });
  }
});

describe('check-in notes', () => {
  it('count code points, not UTF-16 units', () => {
    assert.equal(codePointLength('😀'), 1);
    assert.equal('😀'.length, 2);
    assert.equal(codePointLength('zażółć'), 6);
  });
});
