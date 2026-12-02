# FlowWave mobile (Flutter)

Offline-first Android app. See [decision 0009](../../docs/architecture/0009-flutter-mobile-app.md)
for the libraries, [decision 0015](../../docs/architecture/0015-flutter-app-architecture.md)
for how the app is put together, and the [roadmap](../../docs/roadmap.md) for
what is built in which step.

```bash
cd apps/mobile
flutter pub get
flutter analyze
flutter test
flutter run            # on a connected Android device or emulator
flutter build apk --debug
```

`minSdk` is 28 (Android 9) because Health Connect and the screen-session
events used in later steps require it. `compileSdk` is at least 37 and core
library desugaring is on, both required by `flutter_local_notifications`.
Building needs the Android SDK platform 37 (`sdkmanager "platforms;android-37.0"`;
Gradle downloads it when the SDK licenses are accepted). Android auto-backup is disabled so
locally stored rhythm data never leaves the device without an explicit sync.

## Structure

```text
lib/
  main.dart                    runs the app inside a Riverpod ProviderScope
  l10n/                        app_en.arb, app_pl.arb; generated/ is gen-l10n output
  src/
    app/                       MaterialApp, go_router routes, theme, tab shell,
                               providers.dart (the composition root)
    core/                      config, database, errors, network, sync, time
    features/<feature>/
      domain/                  models and repository interfaces
      data/                    Drift and Dio implementations
      presentation/            screens and widgets
```

Features: `startup`, `auth`, `privacy`, `consent`, `onboarding`, `today`,
`check_in`, `life_events`, `reminders`, `health_connect`, `device_usage`, `timeline`,
`insights` (the last two are placeholders), and `settings`. Screens read data through repository interfaces; tests override
the providers in `lib/src/app/providers.dart`.

## Generated code

Drift tables, Freezed models, JSON serialization and localizations are
generated and committed. After changing them:

```bash
dart run build_runner build
flutter gen-l10n
dart format lib test
dart run drift_dev schema dump lib/src/core/database/app_database.dart drift_schemas/
dart run drift_dev schema generate drift_schemas/ test/generated_migrations/
dart format test/generated_migrations
```

CI runs the same commands and fails if anything changes. A new database
schema version needs a migration in `AppDatabase.migration`, a new schema dump
in `drift_schemas/`, the generated schema classes in
`test/generated_migrations/` (used by `test/core/database/migration_test.dart`
to upgrade a database from each earlier version), and a row per new column in the
[data inventory](../../docs/privacy/data-inventory.md#on-the-phone)
(`test/core/database/data_inventory_test.dart` checks it).

## Local database

- Drift on SQLite is the source of truth; screens never wait for the network.
- The `sqlite3` build hook bundles SQLite3MultipleCiphers (`hooks:` in
  `pubspec.yaml`). A random 256-bit key is created on first start and kept in
  `flutter_secure_storage`. The app refuses to open the database if the
  cipher is not active.
- If the key no longer matches the file, the startup screen explains that the
  local data cannot be read and offers to reset it. Nothing is deleted
  without that confirmation.

## Accounts and sync

The app works fully without an account; nothing leaves the phone until the
user signs in ([decision 0013](../../docs/architecture/0013-authentication-and-sessions.md)).

- `SecureTokenStore` keeps tokens in `flutter_secure_storage` (Android
  Keystore; iOS Keychain, this device only), never in preferences or files.
- `AuthSession` refreshes the access token 60 seconds before it expires, with
  one refresh at a time, and signs out locally when the server ends the
  session.
- `AuthInterceptor` adds the token to API requests (Dio) and retries once
  after a `401`.
- `LogoutCleanup` runs every registered deletion task at sign-out, also
  offline. Features that store account data on the phone must register one
  in `providers.dart`.
- While signed in, every change is also written to `outbox_operations` in the
  same transaction. `SyncService` uploads them oldest first; the operation ID
  is the record ID, so a repeated upload is a no-op on the server. Network
  errors, `5xx` and `429` retry with backoff up to one hour; refused changes
  stay visible on the data and privacy screen.
- Since step 10 ([decision 0021](../../docs/architecture/0021-offline-first-synchronization.md)):
  consent decisions, check-ins and lifestyle events go in batches to
  `POST /v1/sync/batch`; retries wait with "equal jitter"; after the
  configured number of failed attempts an operation becomes `dead_letter`
  until "Try again" on its data category; failures without a network are not
  counted. `SyncScheduler` waits for a validated network (`NetworkMonitor`)
  and keeps the WorkManager job `flowwave-sync` scheduled while operations
  wait; a headless engine runs `syncBackgroundMain` when the app is closed.
  Runs and token refreshes take locks held in the Android process
  (`SyncPlugin.kt`), so both engines never send or refresh at once.
  `SyncLog` prints event names, categories, codes and counts in debug builds
  only. Large Health Connect, usage and batch bodies are sent gzip-compressed.
  Device checks: [checklist](../../docs/testing/sync-device-testing.md).
- All errors become an `AppFailure` (`core/errors`), and screens show a
  localized message for each case.

The API address is set at build time; without it the app runs offline and
never signs in:

```bash
flutter run --dart-define=FLOWWAVE_API_BASE_URL=http://10.0.2.2:3000/
```

Debug builds may use plain HTTP to `10.0.2.2` and `localhost` only
(`android/app/src/debug/res/xml/network_security_config.xml`); release builds
use HTTPS only.

Sync settings, also set at build time (values outside the range are
clamped):

| Define | Default | Range | Meaning |
| --- | --- | --- | --- |
| `FLOWWAVE_SYNC_MAX_BATCH_SIZE` | 200 | 1–200 | Operations or records per request, capped by each endpoint's own limit (100 for `/v1/sync/batch`). |
| `FLOWWAVE_SYNC_MAX_ATTEMPTS` | 8 | 1–50 | Failed attempts in a row before an operation stops retrying (dead letter). |
| `FLOWWAVE_SYNC_COMPRESS_ABOVE_BYTES` | 8192 | 1024–92160 | Request bodies above this size are gzip-compressed. |

## Check-ins and reminders

See [decision 0016](../../docs/architecture/0016-self-check-in.md).

- Today and the Check-in tab open the form with one tap. Energy, focus and
  overload (1–10) plus Save are the whole check-in; mood, sleepiness, stress
  (1–5) and the note are behind "More". Nothing is preselected.
- `DriftCheckInRepository` saves offline first. The check-in ID is created
  when the form opens and each saved edit raises the version, so a double tap
  or a retried upload cannot create a duplicate; a check-in can be edited for
  15 minutes. While signed in, the queued upload is replaced by each new
  version and sent with `PUT /v1/check-ins/{id}`.
- Reminders are off by default. Settings turns them on after asking for the
  `notifications` consent and Android's permission; up to four daily times.
  `ReminderService` keeps the scheduled notifications equal to the settings
  and the consent, at startup, on return to the foreground and after every
  change. A reminder carries only the route `/check-in/new`, which the app
  opens on top of Today, also when the reminder started the app.

## Lifestyle events

See [decision 0017](../../docs/architecture/0017-lifestyle-events.md).

- Today has a quick-log card. Recent choices come first and log the same
  again in one tap. A type button (meal, caffeine, exercise, rest) opens its
  choices and a choice saves at once with the time set to now: two taps.
  Exercise and rest are logged as just finished, using the duration last
  used for that choice or a default. Caffeine can take an optional amount in
  the same sheet. The focus button starts a session in one tap and stops it
  in one tap.
- Each log is confirmed with Undo. Today lists the day's events; tapping one
  opens the editor (`/events/:id/edit`) for the choice, date and time,
  duration or focus end, amount and note, with Delete and Undo.
- `DriftLifeEventRepository` keeps all five types in the `life_events` table.
  Every change raises the version; while signed in the queued upload is
  replaced by each new version and sent with `PUT /v1/life-events/{id}`. A
  deletion is a version with `deleted: true`; without an account the row is
  removed at once, with one it is removed when the server has the deletion.
- Times are shown as wall-clock times in the zone they were recorded in.
  Times computed or edited on the phone get the offset of their own moment
  from the `timezone` database (`core/time/zone_rules.dart`).
- Sleep is entered by hand from Today in two taps: "Sleep" opens the editor
  with last night prefilled (the last entry's bedtime and length, or 23:00 to
  07:00), and Save stores it as a `sleep` event with bedtime and wake time
  ([decision 0018](../../docs/architecture/0018-health-connect-import.md)).

## Health Connect

See [decision 0018](../../docs/architecture/0018-health-connect-import.md).

- Settings → Health Connect shows availability (install or update from
  Google Play), connects, opens Health Connect's permissions, disconnects
  (optionally deleting the imported data), shows the last successful sync,
  "Sync now", "Import older history" and each data type's state. Diagnostics
  show the import state without values, tokens or record IDs.
- `android/app/src/main/kotlin/.../HealthConnectPlugin.kt` is the only native
  code: a method channel (`eu.flowwave/health_connect`) over Google's
  `connect-client`. Dart uses it through `HealthConnectPlatform`, which tests
  replace with `test/support/fake_health_connect.dart`.
- `HealthImportService` reads only types with both the consent scope and the
  Health Connect permission, mirrors permissions switched off in Health
  Connect into the consent log, and imports incrementally with a changes token
  per type. Steps (per UTC hour) and heart rate (per 5 minutes) come from the
  aggregate API; sleep, exercise and resting heart rate are stored by record
  ID with the writing app's package. Rows are validated with the server's
  rules and stored in `health_records` before upload; nothing missing is
  stored as zero.
- Imports run at app start, on return to the foreground (at most every 15
  minutes) and on "Sync now". Uploads also run in the background sync job
  (step 10); reading Health Connect in the background is not implemented yet.
- While signed in, `HealthUploadSyncHandler` keeps one queued operation
  (`health-upload`) that sends waiting rows to `POST /v1/health-imports` in
  batches of up to 200 and marks each row by the server's per-record result.
- Testing on a phone with Mi Fitness:
  [checklist](../../docs/testing/health-connect-device-testing.md).

## Phone usage

See [decision 0019](../../docs/architecture/0019-device-usage-aggregation.md).

- Settings → Phone usage explains what is measured and never collected,
  records the `device_usage` consent and opens Android's usage access
  settings. It shows the missing-permission state until usage access is on,
  "Update now", the last measurement, and "Stop measuring" (optionally
  deleting the data). Switching the consent off in Data and privacy asks the
  same question.
- `android/app/src/main/kotlin/.../UsageStatsPlugin.kt` (method channel
  `eu.flowwave/usage_stats`) reads nine usage event types and schedules
  `UsageCollectionWorker`, a WorkManager job every three hours when the
  battery is not low. When the app is not running, the job starts a headless
  engine with the Dart entry point `deviceUsageBackgroundMain` in
  `lib/main.dart`. Tests replace the channel with
  `test/support/fake_usage_stats.dart`.
- `DeviceUsageService` maps package names to categories in memory
  (`categorizePackage`), aggregates 30-minute buckets (`aggregateUsage`) and
  stores only the totals in `device_usage_buckets`; package names are never
  stored. Collection also runs at app start and on return to the foreground
  (at most every 30 minutes).
- While signed in, `DeviceUsageUploadSyncHandler` keeps one queued operation
  (`device-usage-upload`) that sends waiting buckets to
  `POST /v1/device-usage` in batches of up to 200.
- Testing on a phone:
  [checklist](../../docs/testing/device-usage-device-testing.md).

## Localization and accessibility

English and Polish (`lib/l10n/*.arb`). The phone's language is used unless
the user picks one in Settings. Every icon-only control has a tooltip or
semantics label; `test/widget/accessibility_test.dart` checks Android tap
target size, labels, and text contrast on each screen.

## Tests

- `test/core`, `test/features/*`: repositories against an in-memory Drift
  database, the sync service and its reliability scenarios
  (`test/core/sync`: network loss, process termination, duplicates, partial
  batch failure, token expiry, compression), error mapping, the encrypted database (a real
  SQLite3MultipleCiphers file), and the consent, check-in, lifestyle event and
  Health Connect and device usage rules against the shared vectors in
  `packages/core/test-vectors`. `test/features/health_connect` runs the import
  and upload against the fake Health Connect: first import, changes,
  deletions, token expiry, revocation, consent missing, duplicates across
  apps, missing values, out-of-range values, history, time zones, batches,
  retries and rejections. `test/features/device_usage` covers aggregation,
  category mapping, and collection and upload against the fake usage
  platform: consent and permission missing, first and later runs, unchanged
  buckets, old gaps, withdrawal, batches, retries and rejections.
- `test/widget`: the app with a fake server (`test/support/test_app.dart`):
  first start, sign-in and registration, settings, data and privacy, startup
  failures, check-ins (four taps, offline save, retry, duplicates, the edit
  window, Polish labels), lifestyle events (two taps per type, recent first,
  focus start and stop, editing, delete and undo, offline save, retry, sign-out,
  Polish labels), manual sleep entry, Health Connect (availability, connect,
  revocation, metrics, sync now, diagnostics without values, disconnect, the
  rationale link), phone usage (education screen, settings link,
  missing-permission state, update, stop with deletion, the background
  request, Polish labels), reminders and opening the form from a reminder,
  and accessibility. Notifications are replaced by
  `test/support/fake_reminder_notifications.dart`.
