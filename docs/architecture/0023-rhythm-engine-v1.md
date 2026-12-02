# 0023. Rhythm engine version 1

- Status: Accepted
- Date: 2026-12-02
- Decides: how step 11 ([prompt 11](../prompts/prompt-11-rhythm-engine.md)) computes the personal rhythm; builds on [0002](0002-time-and-missing-data.md) and [0022](0022-rhythm-engine-on-server.md); formulas and thresholds in [rhythm engine v1](../analytics/rhythm-engine-v1.md)

## Context

Prompt 11 asks for version 1 of the personal rhythm engine: energy, focus and
overload curves in 30-minute buckets, probable READY, FLOW and recovery
windows, possible OVERDRIVE periods, a confidence score and explanation
factors, computed from the person's own check-ins, sleep, steps, exercise,
heart rate, focus sessions, phone usage, meals, caffeine and rest. It must be
deterministic (not machine learning), use the person's own 7- and 28-day
baselines, never infer a value when minimum data is missing, and handle time
zone changes and daylight saving. Every output must carry input coverage,
calculation version, explanation and limitations. The prompt asks for pure
TypeScript functions with tests and documented formulas.

Decision A ([0022](0022-rhythm-engine-on-server.md)) placed the engine in
`packages/analytics-engine`, run by the API. The MVP scope (F10) says the
rhythm view appears after at least 14 days with check-ins.

## Decision

- **Fixed, documented rules.** One entry point, `analyzeRhythm(request,
  inputs)`, in `packages/analytics-engine/src/rhythm`. It is a pure function:
  no clock, no I/O, no randomness; the caller passes the calculation time
  (`asOf`). All thresholds live in one object (`RHYTHM_V1`) and every
  result carries `RHYTHM_CALCULATION_VERSION` (`1.0.0`). Changing any
  threshold requires a new version.
- **The person's own check-ins set the curve.** For each half hour, the
  typical value is a weighted median of the person's ratings within
  ±1.5 hours on the 28 days before the analyzed day. Sleep, focus sessions,
  phone usage and heart rate move the curve by bounded points, each listed
  as a factor; the factors shown add up exactly to the value. Today's
  check-ins pull later half hours towards them, halving every three hours.
- **Minimum data.** No value at all until 14 of the last 28 days have a
  check-in (F10); after that, a half hour needs at least 3 check-ins from at
  least 2 days near that time. Without them the value is
  `insufficient_data` with a reason, never a typical or population value
  (rules 11, 12). Signals that are missing (no wearable, no usage access,
  usage partly measured) add no factor and are listed as missing with their
  reason.
- **Local days and buckets.** A local day runs from local midnight to the
  next local midnight in real time, cut into 30-minute buckets; each bucket
  is labelled with the zone and offset in force at its start. Travel is
  described as the current zone plus earlier zones until given instants.
  So a spring-forward day has 46 buckets, a fall-back day 50, an eastward
  flight fewer and a day skipped by a zone change none. Baselines compare
  buckets by local time of day, so the rhythm stays on local time after
  travel. Instants stay in UTC with the zone and offset (rule 9).
- **Robust baselines.** Daily baselines (sleep duration and midpoint, steps,
  resting heart rate, screen time, caffeine, meals) are 7- and 28-day
  medians. Load signals are compared with the person's own values at the
  same time of day using the median and the median absolute deviation,
  clamped to ±3, because single unusual days are common.
- **Windows from curves.** READY, FLOW, recovery and OVERDRIVE are runs of
  consecutive half hours that meet fixed thresholds, counted only where
  confidence is at least medium. Each window says whether it rests on the
  day's own data (`observed`), on the typical rhythm (`typical`) or both.
- **Context without effect.** Caffeine, meals and exercise are listed as
  context near the half hours they precede, with an effect of zero. Version 1
  has no personal data to justify a direction or size for them; later
  versions can estimate one from the person's history.
- **Scope of step 11.** The prompt asks for pure functions, so step 11 ships
  the engine, its tests and its documentation only. Running it in the API,
  the server processing consent type, writing results to `rhythm_buckets`
  and `daily_scores`, recomputation after uploads and the read endpoint the
  phone caches are deferred to the first step that stores or shows results
  (step 12 or 13), together with the changes the results tables need (for
  example, focus and overload values, which `rhythm_buckets` does not hold
  yet).

## Consequences

- The engine is tested without a database or a phone, with synthetic
  fixtures marked as synthetic; every threshold is in one file and one
  document.
- No new dependency: only `@flowwave/core` for time, missing reasons,
  validation and the disclaimer.
- Results are reproducible from inputs, `asOf` and the calculation version,
  which the recomputation in the integration step relies on.
- Coverage-heavy rules (usage must cover a whole half hour, heart rate at
  least 10 minutes) make results sparser for people with patchy data, but no
  value is ever scaled up from part of a half hour.
- Nobody sees results yet. Consent, storage and display remain open, and
  0022's withdrawal and deletion rules apply as soon as results are stored.
- The ±1.5-hour window means a typical value needs check-ins near that time:
  people who check in twice a day get curves around those times only.

## Not decided here

Energy Score and Intensity Debt (step 12), how results are stored and when
recomputation runs, the consent text, and the screens that show the curves.
