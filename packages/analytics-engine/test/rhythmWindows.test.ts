import assert from 'node:assert/strict';
import { describe, it } from 'node:test';
import type { RhythmFactor, RhythmValue } from '../src/index.js';
import { bucketStates, detectWindows, type WindowBucket } from '../src/rhythm/windows.js';

const value = (points: number | null, factors: RhythmFactor[] = []): RhythmValue =>
  points === null ? { status: 'insufficient_data', reasons: ['too_few_check_ins_near_this_time'] } : { status: 'computed', value: points, factors };

function buckets(rows: [number | null, number | null, number | null][], options: { confidence?: number; observed?: boolean[] } = {}): WindowBucket[] {
  return rows.map(([energy, focus, overload], index) => ({
    startMs: index * 1_800_000,
    endMs: (index + 1) * 1_800_000,
    observed: options.observed?.[index] ?? false,
    energy: value(energy),
    focus: value(focus),
    overload: value(overload),
    confidence: energy === null && focus === null && overload === null ? null : (options.confidence ?? 0.8),
  }));
}

describe('detectWindows', () => {
  it('finds READY when energy ≥ 60 and overload ≤ 55 for at least an hour', () => {
    const found = detectWindows(buckets([[70, 50, 30], [65, 50, 55], [59, 50, 30], [80, 50, 20]]));
    assert.deepEqual(found.ready.map((window) => [window.first, window.last]), [[0, 1]]);
  });

  it('does not join runs across a bucket without an estimate', () => {
    const found = detectWindows(buckets([[70, 70, 30], [null, null, null], [70, 70, 30], [70, 70, 30]]));
    assert.deepEqual(found.ready.map((window) => [window.first, window.last]), [[2, 3]]);
  });

  it('ignores buckets below medium confidence', () => {
    assert.equal(detectWindows(buckets([[90, 90, 10], [90, 90, 10]], { confidence: 0.39 })).ready.length, 0);
    assert.equal(detectWindows(buckets([[90, 90, 10], [90, 90, 10]], { confidence: 0.4 })).ready.length, 1);
  });

  it('finds FLOW only when focus, energy and overload all qualify', () => {
    const found = detectWindows(
      buckets([
        [50, 65, 60],
        [50, 65, 60],
        [49, 90, 10],
        [80, 64, 10],
        [80, 90, 61],
      ]),
    );
    assert.deepEqual(found.flow.map((window) => [window.first, window.last]), [[0, 1]]);
  });

  it('finds OVERDRIVE after 90 minutes of overload ≥ 70 and marks the hour after it for recovery', () => {
    const found = detectWindows(
      buckets([
        [60, 50, 70],
        [60, 50, 80],
        [30, 50, 75],
        [55, 50, 40],
        [55, 50, 40],
        [55, 50, 40],
      ]),
    );
    assert.deepEqual(found.overdrive.map((window) => [window.first, window.last]), [[0, 2]]);
    // Bucket 2 has low energy but lies inside the OVERDRIVE period, so recovery starts after it.
    assert.deepEqual(found.recovery.map((window) => [window.first, window.last]), [[3, 4]]);
  });

  it('does not call 60 minutes of high overload OVERDRIVE', () => {
    assert.equal(detectWindows(buckets([[60, 50, 90], [60, 50, 90], [60, 50, 40]])).overdrive.length, 0);
  });

  it('finds recovery windows at low estimated energy, even for a single half hour', () => {
    const found = detectWindows(buckets([[70, 50, 30], [40, 50, 30], [70, 50, 30]]));
    assert.deepEqual(found.recovery.map((window) => [window.first, window.last]), [[1, 1]]);
  });

  it('reports the basis, mean confidence and averaged factors of a window', () => {
    const rows = buckets([[70, 50, 30], [70, 50, 30]], { observed: [true, false] });
    const withFactors = rows.map((bucket, index) => ({
      ...bucket,
      confidence: index === 0 ? 0.6 : 0.9,
      energy: value(70, [
        { id: 'sleep_duration', direction: 'lowered', effect: -10, detail: {} },
        { id: 'caffeine', direction: 'neutral', effect: 0, detail: {} },
      ]),
    }));
    const [window] = detectWindows(withFactors).ready;
    assert.equal(window?.basis, 'mixed');
    assert.equal(window?.confidence, 0.75);
    assert.deepEqual(window?.factors.map((item) => [item.id, item.direction, item.effect]), [
      ['sleep_duration', 'lowered', -10],
      ['caffeine', 'neutral', 0],
    ]);
    assert.equal(detectWindows(buckets([[70, 50, 30], [70, 50, 30]], { observed: [true, true] })).ready[0]?.basis, 'observed');
    assert.equal(detectWindows(buckets([[70, 50, 30], [70, 50, 30]])).ready[0]?.basis, 'typical');
  });
});

describe('bucketStates', () => {
  it('gives each bucket one state: OVERDRIVE, then FLOW, READY and recovery', () => {
    const found = detectWindows(
      buckets([
        [80, 80, 20],
        [80, 80, 20],
        [80, 50, 20],
        [80, 50, 20],
        [80, 50, 90],
        [80, 50, 90],
        [80, 50, 90],
        [30, 50, 30],
        [null, null, null],
      ]),
    );
    assert.deepEqual(bucketStates(9, found), ['flow', 'flow', 'ready', 'ready', 'overdrive', 'overdrive', 'overdrive', 'recovery', null]);
  });
});
