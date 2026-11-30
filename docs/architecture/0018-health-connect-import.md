# 0018. Health Connect import

- Status: Accepted
- Date: 2026-11-30
- Implements: roadmap step 8 ([prompt 8](../prompts/prompt-08-health-connect.md)); refines [0006](0006-health-connect-wearable-gateway.md) (scopes, import details); builds on [0012](0012-data-model.md) (imported tables), [0014](0014-consent-types-export-and-deletion.md) (consent per scope) and [0017](0017-lifestyle-events.md) (versioned events, manual sleep entry moved here)

## Context

Step 8 reads wearable data from Google Health Connect on Android. The
owner's band writes to Health Connect through Mi Fitness (0006). The prompt
lists ten data types and asks for an availability check, installing or
updating Health Connect, granular permissions with a rationale, revocation
handling, background and history permissions, incremental import with
changes tokens, aggregated steps, data origins, no duplicates across
providers, local storage before upload, a retry queue, the last successful
sync, available and unavailable metrics, missing values never stored as
zero, a resync, a diagnostic screen without sensitive values in logs, tests
with fake records, and physical-device testing steps.

Already in place: the server tables `health_data_sources`, `health_samples`
(steps per hour, heart rate per 5 minutes, resting heart rate),
`sleep_sessions` and `activity_sessions` with idempotent import
repositories that check consent per scope (0012, 0014), but no endpoint; on
the phone, the consent log with Health Connect scopes and the upload queue
(0015).

## Decision

### Data types

| Metric | Health Connect record | Permission | Consent scope | Stored as |
| --- | --- | --- | --- | --- |
| Steps | `StepsRecord`, aggregated (`COUNT_TOTAL`) per UTC hour | `READ_STEPS` | `steps` | `health_samples` (`steps`) |
| Heart rate | `HeartRateRecord`, aggregated (`BPM_MIN`, `BPM_AVG`, `BPM_MAX`, `MEASUREMENTS_COUNT`) per 5 minutes | `READ_HEART_RATE` | `heart_rate` | `health_samples` (`heart_rate`) |
| Resting heart rate | `RestingHeartRateRecord` | `READ_RESTING_HEART_RATE` | `resting_heart_rate` | `health_samples` (`resting_heart_rate`) |
| Sleep and stages | `SleepSessionRecord` with its stages | `READ_SLEEP` | `sleep_duration` | `sleep_sessions` |
| Exercise sessions | `ExerciseSessionRecord` (type, start, end) | `READ_EXERCISE` | `exercise_sessions` (new) | `activity_sessions` |

- **Not read: active calories, total calories, distance, HRV and oxygen
  saturation.** No step 11–14 calculation uses them, so reading them would
  collect data no implemented feature needs (rule 4), and Google Play only
  accepts health permissions that a feature uses. Their permissions are not
  declared. The metrics screen lists them as "not used by FlowWave yet", so
  the user sees the full list. A later step that needs one adds it with a
  scope, a column, a data inventory row and this table.
- Only the fields in the table cross from Health Connect into the app.
  Exercise titles and notes (free text), routes, sleep session titles and
  notes, and the recording device are never read.
- The consent scope for sleep keeps its stored name `sleep_duration`; it now
  covers sleep sessions with their stages. The health data consent text gets
  a new version (`2026-11-30`), so earlier grants count as outdated and the
  user is asked again.

### Platform channel

- No Flutter package supports changes tokens, feature checks for history
  and background reading, and data origins together, so the app gets a small
  Kotlin channel (`eu.flowwave/health_connect`): one file in the app module
  (`HealthConnectPlugin.kt`), registered by `MainActivity`. The rest of the
  app is unchanged: Dart talks to an interface (`HealthConnectPlatform`)
  that tests replace with a fake.
- New dependencies (rule 13): `androidx.health.connect:connect-client`
  1.1.0, Google's official client and the only supported way to read Health
  Connect, and `org.jetbrains.kotlinx:kotlinx-coroutines-android` 1.7.3,
  because the client's API is made of suspend functions. The coroutines
  version is the one the client already depends on, so no new code is added
  to the app.
- Errors cross the channel as codes only (`permission_denied`,
  `rate_limited`, `unavailable`, `invalid_argument`, …), never with
  messages that could contain values.
- The channel returns plain maps with record IDs, origins, times, offsets
  and the values in the table. For changed steps and heart rate records it
  returns only their time window: the values come from the aggregate API.

### Availability, installation, rationale

- `getSdkStatus` decides the state: available, not installed, or an update
  is needed. Install and update open Health Connect in the Play Store;
  Android 14 and later include it, so "Manage permissions" opens its
  settings.
- Health Connect shows a link to FlowWave's rationale when it asks for
  permissions (`androidx.health.ACTION_SHOW_PERMISSIONS_RATIONALE` and, on
  Android 14+, `VIEW_PERMISSION_USAGE` with `HEALTH_PERMISSIONS`). The link
  opens a screen that says what each type is used for, that values never
  leave the phone without an account, and that FlowWave never writes to
  Health Connect.

### Consent and permissions

- Reading a type needs both the consent scope in FlowWave's log and the
  Health Connect permission. The import checks both before every read.
- Connecting explains each type, then opens Health Connect's own dialog,
  where the user switches each type on or off (granular). The consent
  decision records exactly the types the user allowed there; allowing none
  records nothing.
- **Revocation:** at the start of each import, a type with consent but
  without permission (switched off in Health Connect) gets a new consent
  decision without that scope, or a withdrawal when none is left. Its
  changes token is cleared and reading it stops. Data already imported
  stays until the user deletes it.
- **Disconnecting** in FlowWave records a withdrawal, asks Health Connect to
  revoke FlowWave's permissions, and offers deleting the imported data on
  the phone and, through the withdrawal's `deleteCollectedData`, on the
  server (0014). The phone's consent log stores that flag
  (`consent_decisions.delete_collected_data`), so the withdrawal sends it
  even when it is uploaded later.
- **History:** Health Connect lets an app read 30 days before its first
  permission grant. The first import reads those 30 days. "Import older
  history" appears only when Health Connect supports the history feature; it
  asks for `READ_HEALTH_DATA_HISTORY` and reads up to 90 days back, enough
  for a seasonal baseline in the rhythm engine.
- **Background reading is not requested yet.** Imports run when the app
  starts, returns to the foreground (at most every 15 minutes) and when the
  user asks. The background worker arrives with step 10, which adds
  WorkManager for upload and import together; that step requests
  `READ_HEALTH_DATA_IN_BACKGROUND` when Health Connect supports it. Declaring
  the permission now, without code that uses it, would not pass Google
  Play's review. The diagnostic screen shows whether the phone supports it.

### Incremental import

Per data type the phone keeps a state row: the changes token (never shown or
logged), the oldest time imported, the last attempt, the last success and
the last error code.

1. **First import:** get a changes token first, so nothing written during
   the import is missed, then read the window (30 days, or the history
   window) page by page, then store the token.
2. **Later imports:** read changes page by page. Inserted or updated
   sleep, exercise and resting heart rate records are stored by Health
   Connect record ID; deleted ones become tombstones. Changed steps and heart
   rate records mark their hours or 5-minute windows to be aggregated again.
   A deleted steps or heart rate record has no time, so the whole imported
   window of that type is aggregated again.
3. **Expired token** (unused for 30 days): get a new token, then read again
   from one day before the last success, at most 30 days back.
4. A "read everything again" action in diagnostics clears the tokens and
   repeats the first import. Unchanged records are recognised and not
   uploaded again.

Aggregated buckets are compared with the stored ones: only new, changed or
emptied buckets are written. An emptied bucket (its data was deleted in
Health Connect) gets a tombstone that uploads the deletion.

A deleted record or bucket becomes a tombstone while signed in, even if it
was never uploaded, because an upload may already be on its way; the
tombstone is removed once the server confirms it. Without an account the row
is removed at once.

### Data origins and duplicates

- Every record keeps the package of the app that wrote it (Health Connect's
  data origin), stored as the data source `health_connect:<package>`.
  Aggregated buckets belong to the source `health_connect:aggregate` and
  keep the list of packages that contributed (`data_origins`, new column on
  `health_samples`).
- **Steps** come from the aggregate API, which applies the user's app
  priority in Health Connect, so steps written by both the phone and the band
  are counted once.
- **Heart rate** buckets pool every measurement in the 5 minutes (minimum,
  average, maximum, count), so a second provider adds measurements rather
  than doubling a total.
- **Sessions:** every sleep and exercise record is stored. When sessions
  from different origins overlap by at least half of the shorter one, they
  are duplicates, and readers use one: a manual entry first (sleep), then
  the one with sleep stages, then the longer one, then by package name and
  record ID. Sessions from the same origin never count as duplicates. The
  rule is `selectSessions` in `@flowwave/core` and in the app, checked by
  shared test vectors; the server keeps every record, so the choice can be
  changed later.
- **Resting heart rate:** one value per local date; with several, the
  latest measurement, then by package name.

### Missing data and validation

- A bucket or night without data has no row: it is missing, never zero
  (rules 11, 12). The metrics screen says "no data" rather than 0.
- A sleep session without detailed stages (only "asleep" or "unknown") has
  its stages stored as missing with reason `source_unavailable`. Exercise
  intensity is not in Health Connect, so it is missing with the same reason.
- Values outside the database ranges (heart rate outside 20–250, more than
  100,000 steps in an hour, a session longer than 24 hours) are skipped,
  never clamped, and counted in diagnostics.

### Time

Health Connect stores an instant and, usually, a zone offset, but no zone
name. FlowWave stores the instant, the recorded offset and a zone that has
that offset at that instant: the phone's zone when it matches, otherwise
`Etc/GMT∓h` for whole hours, otherwise the first matching zone in the time
zone database. A record without an offset gets the phone's zone, as Health
Connect recommends. Local times therefore stay exactly as recorded (rule 9).
Resting heart rate is an instant, so the database now allows its end to equal
its start.

### Upload

- Imported rows are written to the phone's database first, in the same
  transaction that marks them as not uploaded (rule 8).
- The phone checks every record with the same rules as the server (a Dart
  port of the core upload validation, checked by the shared vectors) when
  it is imported and again before upload. A record that fails is skipped at
  import, or marked rejected with `validation_failed` before upload, so it
  never blocks a batch.
- While signed in, one queued operation (`health_upload`) sends the waiting
  rows in batches of up to 200 (within the API's 100 KB request limit) with
  `POST /v1/health-imports`: the data
  sources first, then each record with its idempotency key, the source's
  modification time and a `deleted` flag. The server answers per record
  (`inserted`, `unchanged`, `updated`, `stale`, `deleted`, or `rejected` with
  a code), so one invalid record does not block the others.
- The existing idempotent repositories store the records (0012); a new
  activity session repository and tombstones for deletions are added.
  Repeating a batch changes nothing (rule 7). A failed request stays queued
  with the usual backoff; rejected records are marked on the phone, shown in
  diagnostics, and not retried.
- Without an account, imports work and stay on the phone; signing in queues
  them.

### Manual sleep entry

Moved here from step 7. It is a sixth lifestyle event type, `sleep`, written
with `PUT /v1/life-events/{id}` (0017): bedtime and wake time, 30 minutes to
18 hours, optional note. It is stored in `sleep_sessions` under the user's
`manual_entry` source, with stages missing (`not_recorded`) and a new `note`
column. The quick-log "Sleep" button opens the editor with last night
prefilled (the last manual entry's times, or 23:00 to 07:00), so saving is
the second tap. It needs no consent, because it is not an external source.

### Screens and diagnostics

- **Health Connect** (from Settings): availability with install or update,
  connect, manage permissions, disconnect, the last successful sync, "Sync
  now", "Import older history", and every metric with its state: reading,
  switched off in Health Connect, not allowed in FlowWave, no data in the
  imported window, or not used by FlowWave yet. Metrics that are read show
  the latest day with data and its sources.
- **Diagnostics:** Health Connect status, features, permissions, and per type
  whether a token exists, last attempt, last success, last error code,
  numbers of stored, waiting, rejected and skipped records. No values, no
  tokens and no record IDs. The app logs only error codes and counts.

## Consequences

- One Kotlin file and one Android dependency; everything else is Dart and
  tested with a fake platform.
- A step 9 or step 10 change to the outbox does not affect the import: the
  import writes rows, and one queued operation uploads them.
- Several providers' sessions are all kept, and readers must use
  `selectSessions`.
- Steps 11–14 read heart rate as pooled 5-minute aggregates.
- Background imports wait for step 10.

## Acceptance criteria

- Core and Dart tests run the shared vectors for upload validation and
  session selection.
- Dart tests with a fake Health Connect: first import, changes, deletions,
  token expiry, revocation, consent missing, steps from two origins counted
  once, missing values not stored as zero, out-of-range values skipped,
  history import, time zones, upload batches with retries and rejections.
- API tests: each record kind, repeats, newer and older versions, deletions,
  consent missing, another user's sources, batch limits, validation.
- SQL tests: `data_origins`, resting heart rate as an instant, the sleep note.
- Widget tests: availability states, connect, revocation shown, metrics
  list, sync now, diagnostics without values, manual sleep in two taps.
- [Physical-device testing steps](../testing/health-connect-device-testing.md)
  with Mi Fitness.
