import { RHYTHM_V1 } from './config.js';
import { round } from './stats.js';
import type { RhythmFactor, RhythmValue, RhythmWindowKind } from './types.js';

export interface WindowBucket {
  readonly startMs: number;
  readonly endMs: number;
  readonly observed: boolean;
  readonly energy: RhythmValue;
  readonly focus: RhythmValue;
  readonly overload: RhythmValue;
  readonly confidence: number | null;
}

export interface DetectedWindow {
  readonly kind: RhythmWindowKind;
  readonly first: number;
  readonly last: number;
  readonly confidence: number;
  readonly basis: 'observed' | 'typical' | 'mixed';
  readonly factors: readonly RhythmFactor[];
}

const RELEVANT: Readonly<Record<RhythmWindowKind, readonly ('energy' | 'focus' | 'overload')[]>> = {
  ready: ['energy', 'overload'],
  flow: ['focus', 'energy', 'overload'],
  recovery: ['energy', 'overload'],
  overdrive: ['overload', 'energy'],
};

function valueOf(value: RhythmValue): number | null {
  return value.status === 'computed' ? value.value : null;
}

function eligible(bucket: WindowBucket): boolean {
  return bucket.confidence !== null && bucket.confidence >= RHYTHM_V1.windows.minConfidence;
}

/** Runs of consecutive buckets that meet `test`, at least `minBuckets` long. */
function runs(buckets: readonly WindowBucket[], test: (bucket: WindowBucket, index: number) => boolean, minBuckets: number): [number, number][] {
  const found: [number, number][] = [];
  let start = -1;
  buckets.forEach((bucket, index) => {
    const ok = eligible(bucket) && test(bucket, index);
    if (ok && start < 0) start = index;
    if (!ok && start >= 0) {
      if (index - start >= minBuckets) found.push([start, index - 1]);
      start = -1;
    }
  });
  if (start >= 0 && buckets.length - start >= minBuckets) found.push([start, buckets.length - 1]);
  return found;
}

function summarize(kind: RhythmWindowKind, buckets: readonly WindowBucket[], first: number, last: number): DetectedWindow {
  const members = buckets.slice(first, last + 1);
  const confidence = members.reduce((sum, bucket) => sum + (bucket.confidence ?? 0), 0) / members.length;
  const observed = members.filter((bucket) => bucket.observed).length;
  const byId = new Map<RhythmFactor['id'], { total: number; buckets: Set<number> }>();
  members.forEach((bucket, position) => {
    for (const curve of RELEVANT[kind]) {
      const value = bucket[curve];
      if (value.status !== 'computed') continue;
      for (const item of value.factors) {
        const entry = byId.get(item.id) ?? { total: 0, buckets: new Set<number>() };
        entry.total += item.effect;
        entry.buckets.add(position);
        byId.set(item.id, entry);
      }
    }
  });
  const factors = [...byId.entries()]
    .map(([id, entry]): RhythmFactor => {
      // Points per half hour, summed over the curves the window kind depends on.
      const effect = round(entry.total / members.length, 1);
      return { id, effect, direction: effect > 0 ? 'raised' : effect < 0 ? 'lowered' : 'neutral', detail: { buckets: entry.buckets.size } };
    })
    .sort((a, b) => Math.abs(b.effect) - Math.abs(a.effect) || a.id.localeCompare(b.id));
  return {
    kind,
    first,
    last,
    confidence: round(confidence, 2),
    basis: observed === members.length ? 'observed' : observed === 0 ? 'typical' : 'mixed',
    factors,
  };
}

/**
 * Finds the four window kinds in the day's buckets (thresholds in `RHYTHM_V1.windows`).
 * Only buckets with at least medium confidence take part.
 */
export function detectWindows(buckets: readonly WindowBucket[]): Record<RhythmWindowKind, DetectedWindow[]> {
  const config = RHYTHM_V1.windows;
  const energy = (bucket: WindowBucket): number | null => valueOf(bucket.energy);
  const focus = (bucket: WindowBucket): number | null => valueOf(bucket.focus);
  const overload = (bucket: WindowBucket): number | null => valueOf(bucket.overload);

  const overdrive = runs(buckets, (bucket) => (overload(bucket) ?? -1) >= config.overdrive.minOverload, config.overdrive.minBuckets);
  const inOverdrive = new Set<number>();
  const afterOverdrive = new Set<number>();
  for (const [first, last] of overdrive) {
    for (let index = first; index <= last; index += 1) inOverdrive.add(index);
    for (let step = 1; step <= config.recovery.afterOverdriveBuckets; step += 1) afterOverdrive.add(last + step);
  }
  const ready = runs(
    buckets,
    (bucket) => (energy(bucket) ?? -1) >= config.ready.minEnergy && (overload(bucket) ?? Infinity) <= config.ready.maxOverload,
    config.ready.minBuckets,
  );
  const flow = runs(
    buckets,
    (bucket) =>
      (focus(bucket) ?? -1) >= config.flow.minFocus &&
      (energy(bucket) ?? -1) >= config.flow.minEnergy &&
      (overload(bucket) ?? Infinity) <= config.flow.maxOverload,
    config.flow.minBuckets,
  );
  const recovery = runs(
    buckets,
    (bucket, index) =>
      !inOverdrive.has(index) &&
      energy(bucket) !== null &&
      ((energy(bucket) as number) <= config.recovery.maxEnergy ||
        afterOverdrive.has(index)),
    config.recovery.minBuckets,
  );
  const build = (kind: RhythmWindowKind, found: [number, number][]): DetectedWindow[] =>
    found.map(([first, last]) => summarize(kind, buckets, first, last));
  return {
    ready: build('ready', ready),
    flow: build('flow', flow),
    recovery: build('recovery', recovery),
    overdrive: build('overdrive', overdrive),
  };
}

const PRECEDENCE: readonly RhythmWindowKind[] = ['overdrive', 'flow', 'ready', 'recovery'];

/** One state per bucket for storage (`rhythm_buckets.state`): OVERDRIVE, then FLOW, READY, recovery. */
export function bucketStates(count: number, windows: Record<RhythmWindowKind, DetectedWindow[]>): (RhythmWindowKind | null)[] {
  const states: (RhythmWindowKind | null)[] = new Array<RhythmWindowKind | null>(count).fill(null);
  for (const kind of [...PRECEDENCE].reverse()) {
    for (const window of windows[kind]) {
      for (let index = window.first; index <= window.last; index += 1) states[index] = kind;
    }
  }
  return states;
}
