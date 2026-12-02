# Roadmap

This is the single plan of record for FlowWave. Plans prepared elsewhere are
merged into this file rather than kept in parallel. Product context:
[`vision.md`](product/vision.md) and [`mvp-scope.md`](product/mvp-scope.md).
Architecture: [`system-overview.md`](architecture/system-overview.md).

Step numbers match the owner's Copilot prompts, so "step 6" is "prompt 6".
Each step that changes architecture starts with a decision note in
[`docs/architecture`](architecture/README.md), and each new data field gets a
row in [`docs/privacy/data-inventory.md`](privacy/data-inventory.md) before it
is collected.

| Step | Goal | MVP | Status |
| --- | --- | --- | --- |
| 0 | Foundations: shared core, first schema, CI | Yes | Done ([#1](https://github.com/CoderPawel/flowwave/pull/1)) |
| 1 | Architecture documents | Yes | Done ([#2](https://github.com/CoderPawel/flowwave/pull/2)) |
| 2 | Monorepo: API, web, mobile, contracts, analytics engine, Docker, CI | Yes | Done ([#3](https://github.com/CoderPawel/flowwave/pull/3), [0011](architecture/0011-monorepo-layout-and-tooling.md)) |
| 3 | Data model in Prisma | Yes | Done ([#4](https://github.com/CoderPawel/flowwave/pull/4), [0012](architecture/0012-data-model.md), [data dictionary](data/data-dictionary.md)) |
| 4 | Authentication, consent, export, deletion | Yes | Done ([#5](https://github.com/CoderPawel/flowwave/pull/5), [0013](architecture/0013-authentication-and-sessions.md), [0014](architecture/0014-consent-types-export-and-deletion.md)) |
| 5 | Flutter app foundation | Yes | Done ([#6](https://github.com/CoderPawel/flowwave/pull/6), [0015](architecture/0015-flutter-app-architecture.md)) |
| 6 | Self check-in | Yes | Done ([#7](https://github.com/CoderPawel/flowwave/pull/7), [0016](architecture/0016-self-check-in.md)) |
| 7 | Lifestyle events and focus sessions | Yes | Done ([#8](https://github.com/CoderPawel/flowwave/pull/8), [0017](architecture/0017-lifestyle-events.md)) |
| 8 | Health Connect | Yes | Done ([#9](https://github.com/CoderPawel/flowwave/pull/9), [0018](architecture/0018-health-connect-import.md), [device testing](testing/health-connect-device-testing.md)) |
| 9 | Android device-usage aggregation | Yes | Done ([#10](https://github.com/CoderPawel/flowwave/pull/10), [0019](architecture/0019-device-usage-aggregation.md), [device testing](testing/device-usage-device-testing.md)) |
| 10 | Offline-first synchronization | Yes | Done in a pull request ([0021](architecture/0021-offline-first-synchronization.md), [device testing](testing/sync-device-testing.md)) |
| 11 | Rhythm engine v1 | Yes | Done in a pull request ([0023](architecture/0023-rhythm-engine-v1.md), [formulas](analytics/rhythm-engine-v1.md)); runs in the API from step 12 or 13 |
| 12 | Energy Score and Intensity Debt | Yes | Planned; on the server ([0022](architecture/0022-rhythm-engine-on-server.md)) |
| 13 | Today dashboard | Yes | Planned |
| 14 | Recommendation engine | Yes | Planned |
| 17 | Security and privacy review | Yes | Planned; moved before the pilot |
| 16 | Closed Android pilot | Pilot | Planned; needs decision B |
| 15 | Web panel | After pilot start | Planned |

## Owner decisions

- **A. Where the rhythm engine runs (steps 11–14).** Decided 2026-12-02: on
  the server, as recommended ([0022](architecture/0022-rhythm-engine-on-server.md)).
  One TypeScript engine in `packages/analytics-engine`, its own consent for
  server processing, EU hosting, capture fully offline; no estimates without
  an account.
- **B. Crash reporting and telemetry provider (step 16).** The security
  boundaries forbid third-party analytics SDKs in the MVP. Recommended: own
  telemetry endpoint in the API (counts only, no health values) and an
  EU-hosted crash reporter with consent, chosen in a decision note.

## Step details and changes from the owner's plan

Each step is implemented as the prompt describes, except for the listed
changes, which keep it consistent with the project rules and earlier decisions.

**Step 2. Monorepo.** Adopted: `apps/api` (NestJS, Prisma, Swagger,
class-validator, config validation, structured logging, health endpoint),
`apps/web` (Next.js, Tailwind), `apps/mobile` (Flutter),
`packages/contracts`, `packages/analytics-engine`, `infrastructure/docker`,
environment templates, CI for lint, test, and build. Changes: keeps the
existing npm workspaces and `packages/core`; adds ESLint (needed for the lint
requirement); keeps `db/migrations` until step 3 ports it to Prisma
([0010](architecture/0010-prisma-schema-and-data-access.md)); Flutter replaces
the proposed Kotlin app ([0009](architecture/0009-flutter-mobile-app.md)).

**Step 3. Data model.** Adopted: all 18 entities and requirements, a
migration, a synthetic seed, an ER diagram, repository tests for idempotent
imports, and a data dictionary ([0012](architecture/0012-data-model.md)).
Changes: the existing constraints (present-or-missing values, ranges,
append-only consent, cascade deletion) are ported, not dropped, and
`db/migrations` is removed; `AppliedSyncOperation` is kept (rule 16); heart
rate is stored as 5-minute aggregates and steps as hourly totals, not raw
samples ([data flow](architecture/data-flow.md)); device usage is stored as
30-minute category buckets without package names, as step 9 plans; Prisma has
no down migrations, so each migration carries a hand-written `down.sql` checked
in CI; constraints Prisma cannot express (ranges, present-or-missing, explanation
shape, per-user composite foreign keys) are SQL in the migration. Tables for
steps 4–14 exist but stay empty until their step; the
[data inventory](privacy/data-inventory.md) marks them "schema only".

**Step 4. Authentication and privacy.** Adopted: email and password
development sign-in with Argon2id, 15-minute access tokens, rotating refresh
tokens with reuse detection, sign-out of one device or all, audit events, rate
limits, an account export job, account deletion, secure token storage on the
phone with automatic refresh and full sign-out cleanup, and separate consent
for health data, device usage, notifications, and analytics with version,
timestamp, and withdrawal. No social sign-in. Changes and additions
([0013](architecture/0013-authentication-and-sessions.md),
[0014](architecture/0014-consent-types-export-and-deletion.md)):
opaque tokens stored as hashes instead of JWTs; registration is off by default
in production and there is no email verification or password reset (no email
delivery in the MVP); rate-limit counters are in memory (one API instance);
consent withdrawal can also delete the data collected for that type; account
deletion has no grace period; the import repositories now refuse data without
consent; an hourly retention job removes ended sessions, expired exports, and
old tombstones. The server export replaces the synchronous `GET /v1/export`
from 0008. The phone has the authentication module but no sign-in screen yet:
it is used by onboarding (step 5) and sync (step 10), and the app keeps working
without an account.

**Step 5. Flutter foundation.** Adopted: Riverpod, go_router, Dio, Drift on
SQLite, Freezed and json_serializable, flutter_secure_storage, Material 3;
feature-first layers with repository interfaces; an offline write queue with a
sync service; one error mapping; Polish and English; light and dark themes;
accessibility labels; all twelve screens; widget and repository tests
([0015](architecture/0015-flutter-app-architecture.md)). Changes and
additions: an account is optional and the whole app works without one, so
registration and sign-in are offered at the end of onboarding and in Settings
rather than forced at startup (rule 8); the local database is encrypted with
SQLite3MultipleCiphers instead of SQLCipher (no OpenSSL in the APK), and a
lost key leads to a reset only after the user confirms; Dio replaces
`package:http` in the step 4 authentication module; consent decisions apply on
the phone at once and are uploaded through the write queue when signed in;
the health data consent lists Health Connect scopes but nothing is read and
Health Connect is not added (step 8); the data and privacy screen offers
deleting local data and the account, while downloading the server export
waits for a later step; consent rules are checked against test vectors shared
with `@flowwave/core`; generated code and the Drift schema are committed and
checked in CI; a test fails if a column stored on the phone is missing from
the data inventory.

**Step 6. Check-in.** Adopted: energy, focus, and overload on a 1–10 scale;
optional mood, sleepiness, and stress on a 1–5 scale and a note of up to 280
characters; a Flutter form opened with one tap from Today and the Check-in
tab, with 56 dp buttons and Polish labels; offline save in Drift with a queued
upload; editing for 15 minutes; a reminder notification that opens the form;
the time zone stored with each time; `PUT /v1/check-ins/{id}` with Prisma
persistence; validation shared by phone and server; tests for offline save,
retry, and duplicate submissions
([0016](architecture/0016-self-check-in.md)). Changes and additions: the
step 3 form (energy 1–5 and sleep duration) stays as form version 1 so energy
estimate version 1 keeps working, and the new form is version 2 in the same
table (rule 16); the write is idempotent through a client-generated ID and a
version per edit instead of an entry in `applied_sync_operations`, so a later
version wins in any order (rule 7); the edit window is measured with the
phone's time of the edit, so offline edits count when they are made;
duplicate protection also opens the last check-in for editing when a new one
is started within 15 minutes; reminders are off by default, up to four a day,
need the `notifications` consent and Android's permission, are inexact, and
carry fixed text and only a route name (rules 5 and 6); the note is counted
in Unicode characters, is never logged or sent to analytics or telemetry,
and is included in export and deletion. Three dependencies are added and
explained in 0016: `flutter_local_notifications`, `timezone`, and the Android
build library `desugar_jdk_libs`.

**Step 7. Lifestyle events.** Adopted: meal (light, normal, heavy), caffeine
(coffee, tea, energy drink, other; optional amount), exercise (light,
moderate, intense; duration), rest (short break, walk, nap, screen-free rest;
duration) and focus sessions started and stopped by hand; at most two taps
for common events from Today's quick actions, recent choices first, editing,
offline save, the current time zone and an optional note; Flutter UI, domain
models, Drift storage, `PUT /v1/life-events/{id}`, Prisma persistence and
tests ([0017](architecture/0017-lifestyle-events.md)). Changes and additions:
the step 3 event tables are reused, so the prompt's words map to the stored
values (light, normal and heavy meals are `small`, `medium`, `large`;
intense exercise is `hard`), `rest_type` gains `walk` and `screen_free`, and
caffeine gains a `drink` column; values the quick action does not ask for
(which meal, which activity, a focus rating) are stored as missing with
reason `not_recorded` instead of guessed (rules 11, 12); logged exercise is
an activity session of the user's `manual_entry` source; one endpoint and
one phone table serve all five types, with a version per change as in step 6
and deletion as a version, so Undo works offline (rule 7); events can be
edited at any time, including their time; exercise and rest are logged as
just finished with the last duration used for that choice. Manual sleep
entry, planned here from the MVP scope, moves to step 8 because a manual
night and an imported night of the same date are a Health Connect question.

**Step 8. Health Connect.** Adopted, except: Zepp Life cannot be supported
because it does not write to Health Connect; testing steps use Mi Fitness
([0006](architecture/0006-health-connect-wearable-gateway.md)). Addition:
manual sleep entry from the MVP scope, moved from step 7 because the pilot
includes users without a wearable
([0017](architecture/0017-lifestyle-events.md)). Active and
total calories, distance, HRV, and oxygen saturation are deferred until a
feature uses them, because no step 11–14 calculation needs them (rule 4).
Implemented with a Kotlin method channel over Google's `connect-client`, a
Drift import with a changes token per type, `POST /v1/health-imports`,
Prisma persistence and tests ([0018](architecture/0018-health-connect-import.md)).
Further changes: the deferred types are listed on the metrics screen as "not
used by FlowWave yet" and their permissions are not declared; the background
read permission is not declared until step 10 adds the background worker,
because Google Play rejects permissions without code that uses them, so
imports run at app start, on return to the foreground (at most every 15
minutes) and on "Sync now"; older history is read up to 90 days back; a
permission switched off in Health Connect narrows or withdraws the consent at
the next import; heart rate is stored as pooled 5-minute aggregates and
duplicate sessions from several apps are all kept and chosen by a shared rule
(`selectSessions`); uploads use batches of up to 200 records because the
API's request size limit is 100 KB; the sleep consent scope keeps its stored
name `sleep_duration` with a new consent text version.

**Step 9. Device usage.** Adopted: consent, 30-minute buckets, category
aggregates, app switches, unlock count, screen-active time, education screen,
WorkManager. Changes: package identifiers are mapped to categories in memory
and never stored, even on the phone; categories come from a local mapping table,
so FlowWave does not need the restricted permission to list installed apps;
unlocks are counted from the permitted keyguard events. The data-flow document
changes from hourly totals to 30-minute category buckets.
Implemented with a Kotlin method channel over `UsageStatsManager`, aggregation
in Dart, `POST /v1/device-usage`, Prisma persistence and tests
([0019](architecture/0019-device-usage-aggregation.md)). Further changes: the
prompt asks to keep package names locally, but they are never stored, even on
the phone (rules 4, 5); the ten categories replace the seven of step 3 in a
migration that renames `entertainment` to `video` and `information` to
`browser`; the declared Android category of an app is a fallback after the
built-in table, read through `<queries>` for launcher apps without
`QUERY_ALL_PACKAGES`; WorkManager is used directly from Kotlin
(`work-runtime-ktx`) instead of a Flutter plugin, with a headless Flutter
engine when the app is closed; the job runs every three hours when the battery
is not low, and collection also runs at app start, on return to the
foreground and from "Update now"; with the consent but without usage access,
buckets are missing (`no_consent`) and computed again when access arrives
within three days, older unprocessed time is missing (`source_unavailable`);
the `device_usage` consent text gets a new version; uploads use batches of up
to 200 buckets with the device taken from the access token.

**Step 10. Synchronization.** Adopted as written; builds on
[0004](architecture/0004-offline-first-idempotent-sync.md). Addition from
step 8: the background worker also runs the Health Connect import and
requests `READ_HEALTH_DATA_IN_BACKGROUND` when Health Connect supports it
([0018](architecture/0018-health-connect-import.md)). Addition from step 9: the
background upload can reuse the device usage WorkManager job and its headless
engine ([0019](architecture/0019-device-usage-aggregation.md)).
Implemented with an outbox status `dead_letter`, a new table
`sync_category_states`, `POST /v1/sync/batch`, a Kotlin sync plugin and
WorkManager job, and tests
([0021](architecture/0021-offline-first-synchronization.md)). Further changes:
the Health Connect background import is not included, because it needs
`READ_HEALTH_DATA_IN_BACKGROUND`, its own consent text and device testing, so
it stays a separate change; the background job is its own one-time job
(`flowwave-sync`) scheduled for the next due time instead of the three-hourly
device usage job, so a waiting change does not wait hours; the generic batch
endpoint covers consent decisions, check-ins and lifestyle events, while
Health Connect records and usage buckets keep their batch endpoints; defaults
are 200 records per request (capped per endpoint), 8 attempts before dead
letter and gzip above 8 KB, all set at build time; a refused change inside a
batch is rejected like a single request, but Health Connect records and usage
buckets refused for missing consent stay pending; the app and the background
engine share process-wide locks for sync runs and token refreshes, because
refresh tokens are single-use.

**Step 11. Rhythm engine v1.** Implemented as pure functions in
`packages/analytics-engine` (`analyzeRhythm`, calculation version `1.0.0`,
[0023](architecture/0023-rhythm-engine-v1.md)); formulas and thresholds in
[rhythm engine v1](analytics/rhythm-engine-v1.md). Labels READY, FLOW,
recovery and OVERDRIVE follow the wording rules in the vision document.
Changes from the prompt: curves appear after 14 days with check-ins in the
last 28 (MVP scope F10); the typical value uses check-ins within ±1.5 hours
of each half hour; caffeine, meals and exercise are listed as context with
no effect, because version 1 has no personal data on their direction or
size; steps are used to recognize walking (heart rate is not read as load
then) and as a daily baseline, not as a factor of their own; sleep
regularity is shown next to the timing factor rather than as a separate
effect; phone usage counts only for fully measured half hours. Because the
prompt asks for pure functions, running the engine in the API, the server
processing consent, storing results, recomputation after uploads and the
read endpoint for the phone move to the first step that stores or shows
results (step 12 or 13), with the results table changes they need.

**Step 12. Energy Score and Intensity Debt.** Adopted as written. The current
energy estimate becomes version 1 of the Energy Score configuration. May
take over the rhythm engine's integration from step 11 (see above).

**Step 13. Today dashboard.** Adopted as written. Needs the rhythm engine's
integration (API, consent, stored results, phone cache) if step 12 did not
add it.

**Step 14. Recommendations.** Adopted as written.

**Step 17. Security review (moved before step 16).** Adopted as written. Moved
because pilot testers' health data should only be collected after the review.

**Step 16. Pilot.** Adopted. Depends on decision B. The privacy notice and
informed consent are drafts that need review by a lawyer before use.

**Step 15. Web panel.** Adopted as written; it can start once the API from
steps 3–12 exists and is not required for the Android pilot.

## Reconciliation log

| Date | Source | Result |
| --- | --- | --- |
| 2026-11-27 | Copilot prompt 1 (architecture documents) | Merged. Platforms (Android first, NestJS, PostgreSQL; Next.js, iOS, Windows later), Health Connect and `UsageStatsManager`, and caffeine and exercise events adopted. Changes: decision notes numbered 0005–0008 in the existing `docs/architecture/NNNN-title.md` convention instead of `adr/001–003`; offline-first builds on existing note 0004 instead of duplicating it; added note 0008 for NestJS because it is a new dependency; Zepp Life corrected as unsupported (no direct Health Connect link). |
| 2026-11-27 | Copilot prompts 2–17 | Merged into steps 2–17 above. Flutter and Prisma adopted (notes 0009 and 0010, superseding 0005 and parts of 0007 and 0008). Changes listed per step; security review moved before the pilot; decisions A and B open. |
| 2026-11-27 | Copilot prompt 3 (data model), pasted in full | Implemented as step 3. Changes from the prompt: existing constraints and `AppliedSyncOperation` kept; aggregates instead of raw heart-rate samples; usage buckets without package names; hand-written `down.sql` for reversibility; calories, distance, HRV and oxygen saturation left out (rule 4). Prompt saved in [`docs/prompts`](prompts/prompt-03-data-model.md). |
| 2026-11-28 | Copilot prompt 4 (authentication and privacy), pasted in full | Implemented as step 4. Changes from the prompt: opaque hashed tokens instead of JWTs; in-memory rate limits; registration off by default in production; optional data deletion on consent withdrawal; retention job added; no sign-in screen until step 5. Prompt saved in [`docs/prompts`](prompts/prompt-04-auth-privacy.md). |
| 2026-11-28 | Copilot prompt 5 (Flutter foundation), pasted in full | Implemented as step 5. Changes from the prompt: account optional; database encryption with SQLite3MultipleCiphers; Dio replaces `http`; consent applied on the phone at once and queued for upload; export download deferred; Health Connect not added. Prompt saved in [`docs/prompts`](prompts/prompt-05-flutter-foundation.md). |
| 2026-11-29 | Copilot prompt 6 (check-in), pasted in full | Implemented as step 6. Changes from the prompt: the step 3 check-in kept as form version 1; idempotent `PUT` with a version per edit; edit window measured with the phone's time of the edit; a new check-in within 15 minutes opens the last one; reminders off by default, consent-gated, inexact, with fixed text. Prompt saved in [`docs/prompts`](prompts/prompt-06-check-in.md). |
| 2026-11-30 | Copilot prompt 7 (lifestyle events), pasted in full | Implemented as step 7. Changes from the prompt: step 3 tables reused with the prompt's labels mapped to stored values; unasked values stored as `not_recorded`; one idempotent `PUT /v1/life-events/{id}` with a version per change and deletion as a version; exercise logged as a `manual_entry` activity session; manual sleep entry moved to step 8. Prompt saved in [`docs/prompts`](prompts/prompt-07-lifestyle-events.md). |
| 2026-11-30 | Copilot prompt 8 (Health Connect), pasted in full | Implemented as step 8. Changes from the prompt: calories, distance, HRV and oxygen saturation not read (rule 4) but listed as unused; background reading deferred to step 10; history up to 90 days; Kotlin channel instead of a Flutter package; heart rate as pooled 5-minute aggregates; manual sleep entry included; upload batches of up to 200. Prompt saved in [`docs/prompts`](prompts/prompt-08-health-connect.md). |
| 2026-11-30 | Copilot prompt 9 (device usage), pasted in full | Implemented as step 9. Changes from the prompt: package names never stored, also not on the phone; categories migrated from seven to the prompt's ten; declared Android categories read through `<queries>` without `QUERY_ALL_PACKAGES`; WorkManager from Kotlin with a headless engine instead of a Flutter plugin; missing buckets for time without usage access and for time older than Android's event retention; new consent text version; upload batches of up to 200. Prompt saved in [`docs/prompts`](prompts/prompt-09-device-usage.md). |
| 2026-12-02 | Copilot prompt 10 (synchronization), pasted in full | Implemented as step 10. Changes from the prompt: batch endpoint for record kinds only; Health Connect background import deferred; own one-time WorkManager job; equal jitter; dead letter after 8 attempts by default; offline failures not counted; process-wide locks for sync and token refresh; gzip above 8 KB only for upload endpoints. Prompt saved in [`docs/prompts`](prompts/prompt-10-sync.md). |
| 2026-12-02 | Owner decision A | Server-side rhythm engine chosen as recommended; decision note [0022](architecture/0022-rhythm-engine-on-server.md). The data flow and system overview no longer plan estimates on the phone. |
| 2026-12-02 | Copilot prompt 11 (rhythm engine), pasted in full | Implemented as step 11, engine only. Changes from the prompt: 14-day minimum from F10; ±1.5-hour window for the typical value; caffeine, meals and exercise as context without effect; steps for walking detection and a daily baseline; usage only for fully measured half hours; API, consent, storage and display deferred to step 12 or 13 ([0023](architecture/0023-rhythm-engine-v1.md)). Prompt saved in [`docs/prompts`](prompts/prompt-11-rhythm-engine.md). |
