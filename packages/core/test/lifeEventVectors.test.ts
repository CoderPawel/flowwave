import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { describe, it } from 'node:test';
import {
  CAFFEINE_AMOUNTS,
  FlowWaveError,
  LIFE_EVENT_CHOICES,
  LIFE_EVENT_DURATION_MINUTES,
  LIFE_EVENT_MAX_CLOCK_SKEW_SECONDS,
  LIFE_EVENT_TYPES,
  NOTE_MAX_CHARACTERS,
  ValidationError,
  parseLifeEventVersion,
  resolveLifeEventWrite,
  type LifeEventVersion,
} from '../src/index.js';

type Body = Record<string, unknown>;

interface ParseCase {
  readonly name: string;
  readonly valid: boolean;
  readonly field?: string;
  readonly patch?: Body;
  readonly remove?: string[];
  readonly noteRepeat?: { readonly text: string; readonly times: number };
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

interface LifeEventVectors {
  readonly constants: {
    readonly types: string[];
    readonly choices: Record<string, string[]>;
    readonly caffeineAmounts: string[];
    readonly durationMinutes: Record<string, [number, number]>;
    readonly noteMaxCharacters: number;
    readonly maxClockSkewSeconds: number;
  };
  readonly now: string;
  readonly base: Body;
  readonly parse: ParseCase[];
  readonly write: WriteCase[];
}

// Compiled tests run from dist/test; the vectors stay next to the sources.
const vectors = JSON.parse(
  readFileSync(new URL('../../test-vectors/life-events.json', import.meta.url), 'utf8'),
) as LifeEventVectors;
const now = new Date(vectors.now);
const eventId = '0b7f3c2e-5a41-4c8e-9d2f-6e1a7b3c4d01';

function body(testCase: Omit<ParseCase, 'name' | 'valid'>): Body {
  const result: Body = { ...vectors.base, ...testCase.patch };
  for (const key of testCase.remove ?? []) delete result[key];
  if (testCase.noteRepeat) result['note'] = testCase.noteRepeat.text.repeat(testCase.noteRepeat.times);
  return result;
}

function version(side: WriteSide): LifeEventVersion {
  return parseLifeEventVersion(body({ patch: { ...side.patch, version: side.version } }), now);
}

function errorKey(error: unknown): string {
  if (error instanceof ValidationError) return `validation_failed:${error.field}`;
  if (error instanceof FlowWaveError) return error.code;
  throw error;
}

describe('shared lifestyle event vectors (also checked by the Flutter app)', () => {
  it('list the constants of @flowwave/core', () => {
    assert.deepEqual(vectors.constants, {
      types: [...LIFE_EVENT_TYPES],
      choices: Object.fromEntries(Object.entries(LIFE_EVENT_CHOICES).map(([type, choices]) => [type, [...choices]])),
      caffeineAmounts: [...CAFFEINE_AMOUNTS],
      durationMinutes: Object.fromEntries(
        Object.entries(LIFE_EVENT_DURATION_MINUTES).map(([type, { min, max }]) => [type, [min, max]]),
      ),
      noteMaxCharacters: NOTE_MAX_CHARACTERS,
      maxClockSkewSeconds: LIFE_EVENT_MAX_CLOCK_SKEW_SECONDS,
    });
  });

  for (const testCase of vectors.parse) {
    it(`parse: ${testCase.name}`, () => {
      const input = body(testCase);
      if (!testCase.valid) {
        assert.throws(
          () => parseLifeEventVersion(input, now),
          (error: unknown) => error instanceof ValidationError && error.field === testCase.field,
        );
        return;
      }
      const parsed = parseLifeEventVersion(input, now);
      for (const [key, value] of Object.entries(testCase.expected ?? {})) {
        assert.deepEqual(parsed[key as keyof LifeEventVersion], value, key);
      }
    });
  }

  for (const testCase of vectors.write) {
    it(`write: ${testCase.name}`, () => {
      const stored = testCase.stored ? version(testCase.stored) : null;
      const incoming = version(testCase.incoming);
      if (testCase.error) {
        assert.throws(
          () => resolveLifeEventWrite(eventId, stored, incoming),
          (error: unknown) => errorKey(error) === testCase.error,
        );
        return;
      }
      assert.equal(resolveLifeEventWrite(eventId, stored, incoming), testCase.outcome);
    });
  }
});
