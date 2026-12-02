import { RHYTHM_V1 } from './config.js';

export function clamp(value: number, min: number, max: number): number {
  return Math.min(max, Math.max(min, value));
}

export function round(value: number, decimals: number): number {
  const factor = 10 ** decimals;
  const rounded = Math.round(value * factor) / factor;
  return Object.is(rounded, -0) ? 0 : rounded;
}

/** Median of the values, or `null` for none. Used wherever single outliers are likely. */
export function median(values: readonly number[]): number | null {
  if (values.length === 0) {
    return null;
  }
  const sorted = [...values].sort((a, b) => a - b);
  const middle = Math.floor(sorted.length / 2);
  if (sorted.length % 2 === 1) {
    return sorted[middle] as number;
  }
  return ((sorted[middle - 1] as number) + (sorted[middle] as number)) / 2;
}

/**
 * Weighted median: the smallest value at which the cumulative weight reaches half the
 * total; when it lands exactly on half, the mean of that value and the next.
 */
export function weightedMedian(samples: readonly { readonly value: number; readonly weight: number }[]): number | null {
  const usable = samples.filter((sample) => sample.weight > 0);
  if (usable.length === 0) {
    return null;
  }
  const sorted = [...usable].sort((a, b) => a.value - b.value || a.weight - b.weight);
  const total = sorted.reduce((sum, sample) => sum + sample.weight, 0);
  let cumulative = 0;
  for (let index = 0; index < sorted.length; index += 1) {
    const sample = sorted[index] as { value: number; weight: number };
    cumulative += sample.weight;
    if (Math.abs(cumulative - total / 2) < 1e-9) {
      const next = sorted[index + 1];
      return next ? (sample.value + next.value) / 2 : sample.value;
    }
    if (cumulative > total / 2) {
      return sample.value;
    }
  }
  return (sorted[sorted.length - 1] as { value: number }).value;
}

export function medianAbsoluteDeviation(values: readonly number[]): number | null {
  const center = median(values);
  if (center === null) {
    return null;
  }
  return median(values.map((value) => Math.abs(value - center)));
}

/**
 * How unusual `value` is compared with the person's own values: distance from their median
 * in robust standard deviations (1.4826 × MAD, at least `minScale`), clamped to ±3.
 */
export function robustScore(value: number, reference: readonly number[], minScale: number): number | null {
  const center = median(reference);
  const mad = medianAbsoluteDeviation(reference);
  if (center === null || mad === null) {
    return null;
  }
  const scale = Math.max(RHYTHM_V1.robust.madScale * mad, minScale);
  return clamp((value - center) / scale, -RHYTHM_V1.robust.zClamp, RHYTHM_V1.robust.zClamp);
}

export function mean(values: readonly number[]): number | null {
  if (values.length === 0) {
    return null;
  }
  return values.reduce((sum, value) => sum + value, 0) / values.length;
}

/** A 1–10 rating on the 0–100 scale of the curves. */
export function ratingToPoints(rating: number): number {
  return ((rating - 1) / 9) * 100;
}
