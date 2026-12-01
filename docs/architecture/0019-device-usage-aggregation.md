# 0019. Device usage aggregation

- Status: Accepted
- Date: 2026-11-30
- Implements: roadmap step 9 ([prompt 9](../prompts/prompt-09-device-usage.md)); changes the categories of `device_usage_buckets` from [0012](0012-data-model.md); uses the `device_usage` consent of [0014](0014-consent-types-export-and-deletion.md); background work as planned in [0007](0007-android-offline-first-storage.md)

## Context

Step 9 measures how the phone is used, as a rhythm input: screen-active time,
unlocks, app switches and time per broad app category, per 30-minute bucket.
The prompt asks for `UsageStatsManager` through a Kotlin channel, explicit
consent, a usage access education screen with a settings deep link, consent
withdrawal, local aggregation, a battery-conscious WorkManager job, a
missing-permission state, and tests for aggregation and category mapping. It
lists ten categories and forbids URLs, titles, notification contents,
messages, files, typed text, screenshots, clipboard and accessibility data.

Already in place: the server table `device_usage_buckets` with seven
categories and an idempotent import repository, but no endpoint (0012); the
`device_usage` consent with optional data deletion on withdrawal (0014); the
phone's outbox and the Health Connect upload pattern (0018).

## Decision

### What is read and what is kept

- The Kotlin channel (`eu.flowwave/usage_stats`, `UsageStatsPlugin.kt`) calls
  `UsageStatsManager.queryEvents` and keeps only nine event types: activity
  resumed, paused and stopped, screen interactive and non-interactive,
  keyguard shown and hidden, device startup and shutdown. Of each event it
  reads the type, the time and, for activity events, the package name. Class
  names, notification events, shortcut and configuration events are never
  read.
- **Package names are never stored, on the phone or on the server.** The
  prompt asks to keep them locally; the roadmap, the MVP scope and the data
  inventory already decided against it (rules 4 and 5). Package names exist
  only in memory while one batch of events is aggregated: they cross the
  channel, are mapped to a category, and are discarded. Nothing per app is
  shown, logged or uploaded.
- Stored per bucket: screen-active seconds, unlocks, app switches and seconds
  per category. That is all the prompt's purposes need.

### Categories

The prompt's ten categories replace the seven of 0012: `work`,
`communication`, `social`, `video`, `games`, `browser`, `productivity`,
`health`, `navigation`, `other`. A package gets its category from, in order:

1. a built-in table of common packages (exact names), shipped with the app;
2. built-in package prefixes (for example `com.microsoft.office.`);
3. the category the app declares to Android (`ApplicationInfo.category`:
   game, video, social, maps, productivity), read only for packages in the
   batch;
4. otherwise `other`.

The launcher and the system UI are not apps: their time counts as screen
time but in no category, and they do not count as an app switch. FlowWave
itself is `health`.

Reading the declared category needs package visibility. The manifest declares
`<queries>` for launcher and home intents, which makes apps with a launcher
icon visible without `QUERY_ALL_PACKAGES`, the restricted permission that
lists every installed package. FlowWave never lists installed packages.

### Aggregation

Aggregation is a pure Dart function (`aggregateUsage`), tested without a
phone:

- Buckets start at :00 and :30 UTC, as the server requires. Each bucket keeps
  the phone's current zone and that zone's offset at the bucket start
  (rule 9).
- **Screen-active seconds:** time between screen interactive and
  non-interactive, cut at bucket edges. A resumed activity proves that the
  screen was on.
- **Category seconds:** time an app was in the foreground while the screen
  was on, cut at bucket edges. Together they never exceed screen-active
  seconds.
- **Unlocks:** keyguard hidden events.
- **App switches:** a different app coming to the foreground. The launcher and
  the system UI in between are skipped, so app A, home, app B is one switch
  and app A, home, app A is none.
- Events from four hours before the first bucket are replayed to know which
  app and screen state were active when the bucket started; only the
  requested buckets are written.

### Coverage and missing buckets

- Coverage starts with the first full bucket after the consent is given; a
  new grant after a withdrawal starts a new coverage. Each run computes the
  complete buckets since the last run, plus the previous hour again for late
  events. Only new or changed buckets are written.
- A bucket is missing, never zero, when it could not be measured (rules 11,
  12): with reason `no_consent` while the consent is given but usage access is
  not, and `source_unavailable` for time older than three days that was never
  processed, because Android keeps usage events only for a few days.
  Periods without consent have no rows at all. A phone that was switched off
  measured zero screen time; that is a measurement.
- When usage access is granted later, buckets recorded as `no_consent` that
  are still within the three days are computed again from Android's events.
  A measured bucket is never replaced by a missing one.

### Background job

- New dependency (rule 13): `androidx.work:work-runtime-ktx` 2.11.2, Google's
  supported scheduler for deferrable background work under Doze and App
  Standby. No Flutter plugin is added: the background engine must also
  register FlowWave's own channel, which the `workmanager` plugin's engine
  does not do.
- A unique periodic job runs every three hours (one hour flex) and only when
  the battery is not low. It needs no network, holds no wake lock and reads
  only events since the last run. It is scheduled while the consent is given
  and cancelled when it is withdrawn.
- When the app is running, the job asks the running Flutter engine to collect,
  so only one engine opens the database. Otherwise it starts a headless engine
  with the Dart entry point `deviceUsageBackgroundMain`, which opens the
  encrypted database, collects and reports back. The job ends after five
  minutes at most and never retries on its own; the next period runs again.
- The database connection waits up to five seconds for a lock
  (`busy_timeout`), in case the app opens while a headless run writes.
- Collection also runs when the app starts, when it returns to the foreground
  (at most every 30 minutes) and from "Update now".

### Consent and permission

- The education screen (Settings → Phone usage) says what is measured, what is
  never collected, why, and how to stop. "Allow and open settings" records the
  `device_usage` consent and opens Android's usage access settings
  (`ACTION_USAGE_ACCESS_SETTINGS` for FlowWave's package, or the general list
  when the phone does not support it).
- The screen shows whether usage access is granted, checked whenever FlowWave
  returns to the foreground. Without it, it shows the missing-permission state
  with the settings link, and buckets are recorded as missing.
- **Withdrawal** (on the screen or in Data and privacy) cancels the job and
  stops collection at once. It can also delete the measured data on the phone
  and, through the withdrawal's `deleteCollectedData`, on the server (0014).
  Usage access stays granted in Android until the user removes it; the screen
  links there.
- The consent text gets a new version (`2026-11-30`), because it now describes
  what is measured. Earlier grants count as outdated.

### Storage and upload

- Phone: `device_usage_buckets` (the bucket, its zone, either the measurements
  or a missing reason, plus version and upload state) and `device_usage_states`
  (one row: first measured time, processed until, last run, last success, last error
  code). Both are removed at sign-out, like other account data.
- While signed in, one queued operation (`device_usage_upload`) sends waiting
  buckets with `POST /v1/device-usage` in batches of up to 200. The device
  comes from the access token; the server builds the idempotency key from the
  device and the bucket start and keeps the newer computation of a bucket
  (rule 7). Each bucket gets its own result; refused buckets are marked and
  not retried.

### Server schema

Migration: rename `entertainment_seconds` to `video_seconds` and
`information_seconds` to `browser_seconds`; add `work_seconds`,
`health_seconds` and `navigation_seconds` (0 for existing present buckets);
update the present-or-missing and range checks, including that the categories
together never exceed `screen_on_seconds`. The down migration reverses it,
adding work, health and navigation to `other`.

## Consequences

- One more Kotlin file plus a worker, one more Android dependency, and a
  second Flutter engine in background runs.
- Categories depend on a table that needs updating as apps change; unknown
  apps count as `other`. The table is versioned with the app, not downloaded.
- Google Play requires a declaration for `PACKAGE_USAGE_STATS`; the education
  screen and the data inventory are its basis.
- Step 10 can add background upload to the same job.

## Acceptance criteria

- Dart tests: aggregation (bucket edges, screen off, launcher skipping,
  switches, unlocks, replayed state, category seconds within screen time,
  missing buckets) and category mapping (table, prefixes, declared category,
  launcher, unknown).
- Dart tests with a fake platform: consent missing, permission missing,
  first run, later runs, unchanged buckets not rewritten, old gaps, withdrawal
  with deletion, upload batches, retries and rejections.
- API and SQL tests: the new columns, batch upload, repeats, newer and older
  computations, consent missing, device from the token.
- Widget tests: education screen, deep link, missing-permission state,
  withdrawal.
- [Physical-device testing steps](../testing/device-usage-device-testing.md).
