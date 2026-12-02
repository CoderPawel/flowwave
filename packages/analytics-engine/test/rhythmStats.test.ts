import assert from 'node:assert/strict';
import { describe, it } from 'node:test';
import { median, medianAbsoluteDeviation, robustScore, weightedMedian } from '../src/index.js';
import { clamp, mean, ratingToPoints, round } from '../src/rhythm/stats.js';

describe('median', () => {
  it('handles odd, even and empty inputs without reordering the caller’s array', () => {
    const values = [5, 1, 3];
    assert.equal(median(values), 3);
    assert.deepEqual(values, [5, 1, 3]);
    assert.equal(median([4, 1, 3, 2]), 2.5);
    assert.equal(median([]), null);
  });

  it('ignores a single extreme value, unlike the mean', () => {
    const nights = [420, 430, 440, 450, 460, 470, 900];
    assert.equal(median(nights), 450);
    assert.ok((mean(nights) as number) > 500);
  });
});

describe('weightedMedian', () => {
  it('returns the value where half the weight is reached', () => {
    assert.equal(weightedMedian([{ value: 10, weight: 1 }, { value: 20, weight: 1 }, { value: 30, weight: 1 }]), 20);
    assert.equal(weightedMedian([{ value: 10, weight: 4 }, { value: 90, weight: 1 }, { value: 80, weight: 1 }]), 10);
  });

  it('averages the two middle values when the cumulative weight lands exactly on half', () => {
    assert.equal(weightedMedian([{ value: 10, weight: 1 }, { value: 20, weight: 1 }]), 15);
    assert.equal(weightedMedian([{ value: 10, weight: 2 }, { value: 30, weight: 1 }, { value: 40, weight: 1 }]), 20);
  });

  it('ignores zero weights and returns null without usable samples', () => {
    assert.equal(weightedMedian([{ value: 99, weight: 0 }, { value: 5, weight: 1 }]), 5);
    assert.equal(weightedMedian([]), null);
    assert.equal(weightedMedian([{ value: 1, weight: 0 }]), null);
  });

  it('does not depend on the input order', () => {
    const samples = [
      { value: 3, weight: 2 },
      { value: 9, weight: 1 },
      { value: 1, weight: 3 },
      { value: 7, weight: 1 },
    ];
    assert.equal(weightedMedian(samples), weightedMedian([...samples].reverse()));
  });
});

describe('robustScore', () => {
  it('measures distance from the median in robust standard deviations', () => {
    const reference = [10, 12, 14, 16, 18];
    // median 14, MAD 2, scale 1.4826 × 2
    assert.equal(round(robustScore(20, reference, 0) as number, 3), round(6 / (1.4826 * 2), 3));
    assert.equal(robustScore(14, reference, 0), 0);
  });

  it('uses the minimum scale when the values barely vary', () => {
    assert.equal(robustScore(10, [0, 0, 0, 0], 5), 2);
  });

  it('is clamped to ±3 and null without a reference', () => {
    assert.equal(robustScore(1000, [1, 2, 3], 1), 3);
    assert.equal(robustScore(-1000, [1, 2, 3], 1), -3);
    assert.equal(robustScore(1, [], 1), null);
    assert.equal(medianAbsoluteDeviation([]), null);
  });
});

describe('helpers', () => {
  it('maps the 1–10 rating scale onto 0–100', () => {
    assert.equal(ratingToPoints(1), 0);
    assert.equal(ratingToPoints(10), 100);
    assert.equal(round(ratingToPoints(7), 1), 66.7);
  });

  it('rounds without negative zero and clamps', () => {
    assert.ok(Object.is(round(-0.01, 1), 0));
    assert.equal(round(1.25, 1), 1.3);
    assert.equal(clamp(120, 0, 100), 100);
    assert.equal(clamp(-5, 0, 100), 0);
    assert.equal(mean([]), null);
  });
});
