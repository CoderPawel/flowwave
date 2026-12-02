# Rhythm engine version 1: formulas and thresholds

Calculation version `1.0.0`. Code: `packages/analytics-engine/src/rhythm`;
every number below is in `config.ts` (`RHYTHM_V1`). Decision:
[0023](../architecture/0023-rhythm-engine-v1.md). Prompt:
[prompt 11](../prompts/prompt-11-rhythm-engine.md).

The engine estimates a personal rhythm from the person's own data. It is not a
medical measurement, and its labels describe patterns in the data, not health
(vision wording rules). Every result carries the energy estimate disclaimer.

## Entry point

```ts
analyzeRhythm(request: RhythmRequest, inputs: RhythmInputs): RhythmAnalysis
```

- `request.localDate`: the local day to analyze (`YYYY-MM-DD`).
- `request.timeZone`: the IANA zone the person is in now.
- `request.timeZoneChanges`: earlier zones, each `{ untilUtc, timeZone }`, in
  ascending order. The person was in `timeZone` of the first change until its
  `untilUtc`, then in the next one, and in `request.timeZone` after the last.
- `request.asOf`: the calculation time (UTC, ending in `Z`). Anything that
  starts after it is ignored, intervals still running are cut there, and
  aggregates (steps, heart rate, usage buckets) count only once they ended.
- `request.unavailable`: optional reason per input kind (for example
  `no_consent`) used when that kind has no data.
- `inputs`: eleven lists (check-ins, sleep sessions, steps, heart rate,
  resting heart rate, exercise, focus sessions, rest, meals, caffeine, device
  usage). They should cover the 28 days before `localDate`; older data is
  ignored. Invalid values throw `ValidationError` with the field path.

The function is pure: the same request and inputs give the same result, in
any input order, and the inputs are not changed.

## Days and buckets

- A local day runs from local midnight to the next local midnight, measured
  in real time, cut into 30-minute buckets.
- Each bucket is labelled with the zone and offset in force at its start, its
  local start time and its **slot** (local minutes since midnight ÷ 30,
  0–47).
- Normal day: 48 buckets. Spring forward: 46 (02:00–02:59 does not exist).
  Fall back: 50 (two buckets labelled 02:00 in slot 4 and two labelled 02:30
  in slot 5). Lord Howe Island's 30-minute shift: 49 or 47. Travel east shortens the
  day, west lengthens it (Warsaw to New York: 60 buckets). A day skipped by a
  zone change (Samoa, 2011-12-30): no buckets and an explained empty result.
- The analysis uses 29 days: the 28 days before the analyzed day (history)
  and the day itself. The analyzed day never shapes its own baselines.

## Ratings to points

A check-in rating r (1–10) becomes points on a 0–100 scale:

\[ P(r) = \frac{r - 1}{9} \times 100 \]

All curve values are 0–100 points, rounded to 0.1.

## Typical value (personal rhythm)

For slot s and each rating kind (energy, focus, overload):

- Samples: every history check-in with that rating, in a slot at circular
  distance d ≤ 3 from s (±1.5 hours, across midnight too).
- Weight: 4, 3, 2, 1 for d = 0, 1, 2, 3.
- Typical value T(s): the weighted median of P(r) (when the weights split
  exactly in half, the mean of the two middle values). Rounded to 0.1.
- Needed: at least **14** of the 28 history days with any check-in, then at
  least **3** samples from at least **2** days near slot s.

| Missing condition | Reason in the result |
| --- | --- |
| Fewer than 14 days with check-ins | `too_few_check_in_days` (and `checkInDaysNeeded`) |
| Ratings of this kind exist, but too few near this slot | `too_few_check_ins_near_this_time` |
| No rating of this kind in 28 days | `no_rating_of_this_kind` |
| The day did not exist locally | `day_skipped_by_time_zone_change` |

A bucket without a typical value gets no value, no confidence and no state.
Nothing is filled in from neighbouring times, typical values of others or
defaults.

## Curves

Each value is the typical value plus listed factors, clamped to 0–100:

\[ V = \operatorname{clamp}_{0}^{100}\Big(T + \sum_i e_i\Big) \]

Every factor effect e is rounded to 0.1 before it is added, so the factors
listed in the result add up exactly to the value. Signals measured during the
day apply only to **observed** buckets (ended by `asOf`); later buckets use the
typical value with sleep, usual focus times and today's check-ins.

### Energy

| Factor | Formula | Needs |
| --- | --- | --- |
| `personal_rhythm` | T (effect 0; detail: typical, check-ins, days) | — |
| `sleep_duration` | h = (D − median₂₈ D) / 60. If h < 0: max(−15, 5h); else min(5, 2.5h) | Last night's sleep; 7 of 28 nights |
| `sleep_timing` | shift = \|M − median₂₈ M\|. If shift > 60: −min(10, 2.5 × (shift − 60) / 30); else 0. Detail includes regularity \|M − median₇ M\| | Same |
| `todays_check_in` | see "Today's check-ins" | A check-in today |
| `caffeine`, `meal`, `exercise` | effect 0 (context) | see "Context" |

- **Last night's sleep** D: the main sleep block of sleep sessions ending
  between 18:00 the evening before and 18:00 on the day; sessions less than
  60 minutes apart form one block; minutes asleep = length − awake minutes;
  the block with the most minutes asleep is the main one, so a nap is not.
- **Midpoint** M: halfway between the block's start and end, in local
  wall-clock minutes relative to the day's midnight (negative before
  midnight, so 23:00–07:00 gives 180).
- Shorter sleep counts twice as much as longer sleep (5 against 2.5 points an
  hour), and longer sleep adds at most 5 points.

### Focus

| Factor | Formula | Needs |
| --- | --- | --- |
| `usual_focus_time` | +5 when focus sessions of at least 15 minutes covered this slot or a neighbouring one on at least 25% of the 28 history days | Focus sessions |
| `focus_session` | +5 when today's focus sessions cover at least 15 minutes of the bucket | Observed bucket |
| `context_switching` | z = robust score of app switches in the last hour. If z > 1: −min(15, 5(z − 1)); else 0 | Usage in both buckets; 10 reference values |
| `communication_social_video_games_share` | −5 when communication + social + video + games seconds exceed 50% of screen-on time, with at least 300 s screen time | Usage in the bucket |
| `todays_check_in` | see below | |

### Overload

| Factor | Formula | Needs |
| --- | --- | --- |
| `screen_time` | 5 z / n, z = robust score of screen-on seconds in the last 90 minutes | Usage in all 3 buckets |
| `context_switching` | 5 z / n, z = robust score of app switches in the last hour | Usage in both buckets |
| `heart_rate_vs_resting` | 5 z / n, z = robust score of (HR − resting) / resting | See below |
| `time_since_break` | 15 × clamp((m − 90) / 150, 0, 1), m = minutes since the last break | Usage or a break event |
| `todays_check_in`, `caffeine`, `meal`, `exercise` | as for energy | |

- n is the number of the three load signals available in the bucket, so the
  signals together add at most ±15 points. A signal below the person's usual
  lowers overload.
- No measured-load factors in a bucket with at least 15 minutes asleep.
- **Heart rate** HR: the sample-weighted mean of heart-rate aggregates over
  the bucket, needing at least 10 minutes covered. Resting: the median of the
  daily resting heart rate medians over the history, needing 3 days. Not used
  while exercising (this or the previous bucket) or walking (at least 3000
  steps an hour, from at least 15 minutes of step data).
- **Minutes since the last break** m: walking back from this bucket, a break
  is a bucket with sleep, rest, exercise or a meal, or with at most 300 s
  screen-on time. m = 30 × buckets walked; at most 240. When a bucket without
  usage data comes first, m is unknown and the factor is left out.
- **Usage in a bucket** counts only when the usage buckets cover all of it
  (up to 60 s missing). Usage buckets aligned differently (zones with
  :45 offsets) are split by overlap. A partly measured bucket is never
  scaled up.

### Robust score

For a value x and the person's reference values R at the same time of day:

\[ z = \operatorname{clamp}_{-3}^{3}\left(\frac{x - \operatorname{median}(R)}{\max(1.4826 \cdot \operatorname{MAD}(R),\ \text{minScale})}\right) \]

- R: the same signal in history buckets within ±3 slots, not asleep, where it
  was measured; at least 10 values.
- MAD: median absolute deviation; 1.4826 makes it comparable to a standard
  deviation. minScale stops tiny differences from looking unusual when the
  person's values hardly vary: 300 s of screen time, 5 app switches, 0.03
  (3%) relative heart rate.

### Today's check-ins

For each curve, the latest check-in today with that rating, at or before the
bucket's end, pulls the value towards it:

\[ e = \big(P(r) - V_c\big) \times 0.5^{\,t / 180} \]

- V_c: the value at the check-in's bucket before this factor.
- t: minutes from the check-in to the middle of the bucket. The pull halves
  every 3 hours; in the check-in's own bucket it is at least 0.94 of the
  difference.

### Context

Caffeine in the 180 minutes, and meals in the 90 minutes, before a bucket's
end, and exercise earlier on the day, are listed with effect 0 on energy and
overload. Version 1 has no personal data on their direction or size.

## Daily baselines

Reported in `baselines` for sleep duration and midpoint, steps, resting heart
rate, screen time, caffeine and meals:

- median₇ of the last 7 history days, needing 3 values; median₂₈ of all 28,
  needing 7. Otherwise `null`, with the count of values found.
- Daily screen time only for days with usage in every bucket.

## Confidence

Per bucket with at least one value:

\[ c = 0.5 \cdot \min\Big(1, \frac{n}{8}\Big) + 0.2 \cdot \min\Big(1, \frac{d}{28}\Big) + 0.3 \cdot s \]

- n: the most check-in samples behind any computed curve in this slot.
- d: history days with check-ins.
- s: share of today's signals present. Observed buckets: last night's sleep,
  a check-in today by the bucket's end, usage in the bucket, heart rate in
  the bucket. Later buckets: sleep and a check-in today by `asOf`.

The day's confidence score and components are the means over buckets with a
confidence, rounded to 0.01. Levels: high ≥ 0.7, medium ≥ 0.4, low below.
Confidence describes how much data there is, not how accurate a value is.

## Windows

Only buckets with confidence ≥ 0.4 take part; a missing value fails the
condition.

| Window | Condition per bucket | Minimum length |
| --- | --- | --- |
| READY | energy ≥ 60 and overload ≤ 55 | 2 buckets (60 min) |
| FLOW | focus ≥ 65, energy ≥ 50 and overload ≤ 60 | 2 buckets |
| Recovery | energy ≤ 40, or one of the 2 buckets after an OVERDRIVE period; never inside one | 1 bucket |
| OVERDRIVE | overload ≥ 70 | 3 buckets (90 min) |

- Each window has its start and end (UTC, zone and offset), length, mean
  bucket confidence and basis: `observed` (all buckets ended by `asOf`),
  `typical` (none) or `mixed`.
- Window factors: for each factor id, the sum of its effects over the
  window's buckets and the curves the window depends on (READY and recovery:
  energy and overload; FLOW: focus, energy and overload; OVERDRIVE: overload
  and energy), divided by the number of buckets; sorted by size.
- Bucket state (for `rhythm_buckets.state`): OVERDRIVE, then FLOW, READY,
  recovery, where windows overlap.

## Metadata on every output

The analysis, each curve, each window kind and the confidence carry
`calculationVersion`, `inputCoverage`, `explanation` and `limitations`.

| Output | Input coverage |
| --- | --- |
| Curves | buckets with a value ÷ buckets in the day |
| Windows | buckets with confidence ≥ 0.4 ÷ buckets in the day |
| Confidence, analysis | input kinds with data in the 29 days ÷ 11 |

`missingInputs` lists each kind without data, with the reason from
`request.unavailable`, else the reason of missing usage buckets, else
`not_recorded`. Limitations name each missing kind, daylight-saving and
travel days, and the time after which only the typical rhythm is used.

## Why these values

- **14 days**: MVP scope F10.
- **±1.5 hours, weights 4–1**: check-ins are a few hours apart; a narrower
  window left gaps between them, a wider one blurs the morning peak into the
  afternoon low.
- **Medians and MAD**: one short night or a busy day should not move the
  baseline.
- **5 points per unit of z, at most 15 together**: a clearly unusual signal
  moves a curve by about one rating step (11 points), never more than the
  person's own ratings.
- **Window thresholds**: 60 points is rating 6.4, 40 is 4.6, 70 is 7.3:
  above or below the middle of the scale by more than one step.
- **Confidence weights**: check-ins near the time carry the curve, so they
  weigh most; history length and today's signals refine it.

These are starting values for version 1. Changing any of them requires a new
calculation version.

## Tests

Synthetic fixtures (`test/fixtures/syntheticRhythm.ts`, marked as synthetic)
cover the minimum-data rule, each formula with hand-computed values,
robustness to outliers, missing inputs and their reasons, windows on a
synthetic person, daylight saving, travel, a skipped day, determinism, and the
wording of explanations and limitations.

```bash
npm test -w @flowwave/analytics-engine
```
