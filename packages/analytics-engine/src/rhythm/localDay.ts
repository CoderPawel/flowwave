import { ValidationError, createZonedTimestamp, isValidTimeZone, localDateOf, offsetMinutesAt, type ZonedTimestamp } from '@flowwave/core';
import { RHYTHM_V1 } from './config.js';
import type { RhythmTimeZoneChange } from './types.js';

export const MINUTE_MS = 60_000;
export const BUCKET_MS = RHYTHM_V1.bucketMinutes * MINUTE_MS;
const DAY_MS = 1440 * MINUTE_MS;
const LOCAL_DATE = /^(\d{4})-(\d{2})-(\d{2})$/;
/** Offsets range from UTC−12 to UTC+14, so local midnight is within this distance of UTC midnight. */
const SEARCH_MS = 15 * 60 * MINUTE_MS;

export function parseLocalDate(value: string, field = 'localDate'): number {
  const match = typeof value === 'string' ? LOCAL_DATE.exec(value) : null;
  if (!match) {
    throw new ValidationError(field, 'Expected a calendar date as YYYY-MM-DD.');
  }
  const [year, month, day] = [Number(match[1]), Number(match[2]), Number(match[3])];
  const utcMidnight = Date.UTC(year, month - 1, day);
  const check = new Date(utcMidnight);
  if (check.getUTCFullYear() !== year || check.getUTCMonth() !== month - 1 || check.getUTCDate() !== day) {
    throw new ValidationError(field, `"${value}" is not a calendar date.`);
  }
  return utcMidnight;
}

export function addDays(localDate: string, days: number): string {
  return new Date(parseLocalDate(localDate) + days * DAY_MS).toISOString().slice(0, 10);
}

export function parseUtcInstant(value: string, field: string): number {
  if (typeof value !== 'string' || !/^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}(:\d{2}(\.\d+)?)?Z$/.test(value)) {
    throw new ValidationError(field, 'Expected an ISO 8601 UTC instant ending in "Z".');
  }
  const ms = Date.parse(value);
  if (Number.isNaN(ms)) {
    throw new ValidationError(field, `"${value}" is not a valid instant.`);
  }
  return ms;
}

export function zonedAt(ms: number, timeZone: string): ZonedTimestamp {
  return createZonedTimestamp(new Date(ms), timeZone);
}

/** Which IANA zone applied at each instant. */
export interface ZoneTimeline {
  zoneAt(ms: number): string;
  readonly hasChanges: boolean;
}

export function zoneTimeline(timeZone: string, changes: readonly RhythmTimeZoneChange[] = []): ZoneTimeline {
  if (!isValidTimeZone(timeZone)) {
    throw new ValidationError('timeZone', `"${timeZone}" is not a valid IANA time zone.`);
  }
  const entries = changes.map((change, index) => {
    if (!isValidTimeZone(change.timeZone)) {
      throw new ValidationError(`timeZoneChanges[${index}].timeZone`, `"${change.timeZone}" is not a valid IANA time zone.`);
    }
    return { untilMs: parseUtcInstant(change.untilUtc, `timeZoneChanges[${index}].untilUtc`), timeZone: change.timeZone };
  });
  for (let index = 1; index < entries.length; index += 1) {
    if ((entries[index] as { untilMs: number }).untilMs <= (entries[index - 1] as { untilMs: number }).untilMs) {
      throw new ValidationError('timeZoneChanges', 'Changes must be ordered oldest first, with distinct instants.');
    }
  }
  return {
    hasChanges: entries.length > 0,
    zoneAt(ms: number): string {
      for (const entry of entries) {
        if (ms < entry.untilMs) {
          return entry.timeZone;
        }
      }
      return timeZone;
    },
  };
}

function localDateAt(ms: number, timeZone: string): string {
  return localDateOf(zonedAt(ms, timeZone));
}

/**
 * The first instant of `localDate` in `timeZone`, to the minute. Usually local midnight; on
 * days where midnight is skipped by a daylight-saving change, the first local minute after it.
 */
export function startOfLocalDay(localDate: string, timeZone: string): number {
  const utcMidnight = parseLocalDate(localDate);
  let low = (utcMidnight - SEARCH_MS) / MINUTE_MS;
  let high = (utcMidnight + SEARCH_MS) / MINUTE_MS;
  while (low < high) {
    const middle = Math.floor((low + high) / 2);
    if (localDateAt(middle * MINUTE_MS, timeZone) >= localDate) {
      high = middle;
    } else {
      low = middle + 1;
    }
  }
  return low * MINUTE_MS;
}

export interface DayBucket {
  readonly startMs: number;
  readonly endMs: number;
  readonly timeZone: string;
  readonly utcOffsetMinutes: number;
  readonly localTime: string;
  readonly slot: number;
}

export interface LocalDay {
  readonly localDate: string;
  readonly timeZone: string;
  readonly startMs: number;
  readonly endMs: number;
  readonly buckets: readonly DayBucket[];
  readonly timeZoneChanged: boolean;
  readonly offsetChanged: boolean;
}

function dayStart(localDate: string, timeline: ZoneTimeline): { startMs: number; timeZone: string } {
  let timeZone = timeline.zoneAt(parseLocalDate(localDate) + DAY_MS / 2);
  let startMs = startOfLocalDay(localDate, timeZone);
  const zoneAtStart = timeline.zoneAt(startMs);
  if (zoneAtStart !== timeZone) {
    const candidate = startOfLocalDay(localDate, zoneAtStart);
    if (timeline.zoneAt(candidate) === zoneAtStart) {
      timeZone = zoneAtStart;
      startMs = candidate;
    }
  }
  return { startMs, timeZone };
}

function pad(value: number): string {
  return String(value).padStart(2, '0');
}

/**
 * Splits a local day into 30-minute buckets of real time, from the start of the day to the
 * start of the next day. A day with a daylight-saving change has 46 or 50 buckets (or 49 for
 * half-hour changes); a day of travel is shorter or longer. Each bucket is labeled with the
 * local wall-clock time in the zone that applied at its start.
 */
export function buildLocalDay(localDate: string, timeline: ZoneTimeline): LocalDay {
  const start = dayStart(localDate, timeline);
  const next = dayStart(addDays(localDate, 1), timeline);
  const buckets: DayBucket[] = [];
  for (let ms = start.startMs; ms < next.startMs; ms += BUCKET_MS) {
    const timeZone = timeline.zoneAt(ms);
    const utcOffsetMinutes = offsetMinutesAt(new Date(ms), timeZone);
    const localMinutes = (((Math.floor(ms / MINUTE_MS) + utcOffsetMinutes) % 1440) + 1440) % 1440;
    buckets.push({
      startMs: ms,
      endMs: Math.min(ms + BUCKET_MS, next.startMs),
      timeZone,
      utcOffsetMinutes,
      localTime: `${pad(Math.floor(localMinutes / 60))}:${pad(localMinutes % 60)}`,
      slot: Math.floor(localMinutes / RHYTHM_V1.bucketMinutes),
    });
  }
  const zones = new Set(buckets.map((bucket) => bucket.timeZone));
  const offsets = new Set(buckets.map((bucket) => bucket.utcOffsetMinutes));
  if (next.startMs > start.startMs) {
    offsets.add(offsetMinutesAt(new Date(next.startMs), timeline.zoneAt(next.startMs - 1)));
  }
  return {
    localDate,
    timeZone: start.timeZone,
    startMs: start.startMs,
    endMs: Math.max(start.startMs, next.startMs),
    buckets,
    timeZoneChanged: zones.size > 1 || next.timeZone !== start.timeZone,
    offsetChanged: offsets.size > 1 && zones.size <= 1 && next.timeZone === start.timeZone,
  };
}

/**
 * Zone history from the zones recorded with the person's own events (rule 9): a change is
 * placed at the first event recorded in a new zone. The result fits `RhythmRequest`.
 */
export function timeZoneChangesFrom(timestamps: readonly ZonedTimestamp[]): {
  timeZone: string | null;
  timeZoneChanges: RhythmTimeZoneChange[];
} {
  const sorted = [...timestamps].sort((a, b) => Date.parse(a.utc) - Date.parse(b.utc));
  const changes: RhythmTimeZoneChange[] = [];
  let current: string | null = null;
  for (const timestamp of sorted) {
    if (current !== null && timestamp.timeZone !== current) {
      const untilUtc = new Date(Date.parse(timestamp.utc)).toISOString();
      if (changes[changes.length - 1]?.untilUtc !== untilUtc) {
        changes.push({ untilUtc, timeZone: current });
      }
    }
    current = timestamp.timeZone;
  }
  return { timeZone: current, timeZoneChanges: changes };
}
