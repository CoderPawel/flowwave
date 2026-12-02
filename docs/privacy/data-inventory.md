# Data inventory

Every piece of data FlowWave stores must be listed here with the feature that
needs it. A field without a row here must not exist in code or schema
(see [0003](../architecture/0003-privacy-and-consent.md)).
`apps/api/test/dataDictionary.test.ts` fails if a database column is missing
from this file or from the [data dictionary](../data/data-dictionary.md),
which describes types and units.

## Never collected

FlowWave never collects, stores, or transmits:

- window titles or active application names,
- URLs or browsing history,
- document contents,
- messages (chat, email, SMS) or notification contents,
- file names or paths,
- keystrokes, typed text or clipboard contents,
- screenshots or accessibility service data,
- package or app names of the apps whose usage is measured (only category
  totals per 30 minutes leave the phone),
- device hardware identifiers (IMEI, serial number, advertising ID),
- location or GPS routes.

`assertNoForbiddenFields` in `@flowwave/core` rejects payloads that contain
keys for these categories, and `db/tests/02_data_model.test.sql` fails if a
database column with such a name appears.

## Status

- **Collected**: written by implemented code.
- **Schema only (step N)**: the column exists so the data model is complete
  ([0012](../architecture/0012-data-model.md)), but nothing writes it until
  roadmap step N is implemented. Only the synthetic seed
  (`users.is_synthetic = true`) and tests write these tables before then.
  "Schema only (no step yet)" marks a column no planned step writes; a step
  that needs it adds it to its plan first.

## Bookkeeping columns

Present on most tables and listed again in each table below: `id` (UUID),
`user_id` (owner), `created_at_utc`, `updated_at_utc`, `deleted_at_utc`
(tombstone for sync), `version` (optimistic concurrency). Sensitivity: low;
source: generated; feature: storage and offline sync.

## Tables

### `users`

| Fields | Sensitivity | Source | Feature | Status | Why it is needed |
| --- | --- | --- | --- | --- | --- |
| `id` | Identifier | Generated | Account | Collected | Links a user's records together. |
| `home_time_zone` | Low | User / device | Local-day grouping | Collected | Default zone for showing days and scheduling. |
| `sleep_goal_minutes` | Health (user goal) | User | Energy estimate | Collected | Sleep is compared with the user's own goal, not a clinical norm. |
| `is_synthetic` | Low | Seed script | Testing | Collected | Keeps synthetic records out of pilot analysis. |
| `created_at_utc`, `updated_at_utc` | Low | Generated | Storage | Collected | Bookkeeping. |

### `user_credentials`

| Fields | Sensitivity | Source | Feature | Status | Why it is needed |
| --- | --- | --- | --- | --- | --- |
| `user_id`, `email` | Personal (contact) | User | Sign-in | Collected | Sign-in name. Not written to logs or audit events; no email is ever sent yet. |
| `password_hash` | Secret | Derived (Argon2id) | Sign-in | Collected | Checks the password without storing it. Never exported, logged, or returned. |
| `password_updated_at_utc` | Low | Server | Sign-in | Collected | When the password was set. |
| `created_at_utc`, `updated_at_utc` | Low | Generated | Storage | Collected | Bookkeeping. |

### `auth_sessions`

| Fields | Sensitivity | Source | Feature | Status | Why it is needed |
| --- | --- | --- | --- | --- | --- |
| `id`, `user_id`, `device_id` | Low | Server | Device sessions | Collected | One signed-in device that the user can sign out. |
| `expires_at_utc`, `last_refreshed_at_utc` | Behavior | Server | Device sessions | Collected | Ends idle sessions; shows when a device was last active. |
| `revoked_at_utc`, `revoked_reason` | Low | Server | Device sessions, security | Collected | Signed-out sessions stay unusable; reuse detection is visible. |
| `created_at_utc`, `updated_at_utc` | Low | Generated | Storage | Collected | Bookkeeping. Deleted 30 days after the session ended. |

### `auth_tokens`

| Fields | Sensitivity | Source | Feature | Status | Why it is needed |
| --- | --- | --- | --- | --- | --- |
| `id`, `user_id`, `session_id` | Low | Server | Sign-in | Collected | Links a token pair to its session. |
| `access_token_hash`, `refresh_token_hash` | Secret (hash) | Derived (SHA-256) | Sign-in | Collected | Recognizes tokens without storing them. Never exported or logged. |
| `access_expires_at_utc`, `refresh_expires_at_utc`, `rotated_at_utc` | Low | Server | Sign-in, reuse detection | Collected | Short-lived access; single-use refresh tokens. |
| `created_at_utc` | Low | Generated | Storage | Collected | Bookkeeping; deleted with the session. |

### `devices`

| Fields | Sensitivity | Source | Feature | Status | Why it is needed |
| --- | --- | --- | --- | --- | --- |
| `id`, `user_id`, `platform` | Low | App | Device sessions, sync | Collected | Which installation synchronizes and can be signed out. Created by sign-in. |
| `app_version` | Low | App | Sync | Collected | Detects clients that need a newer protocol. |
| `last_seen_at_utc` | Behavior | Server | Device sessions | Collected | Set at sign-in and token refresh; shows active devices so the user can revoke one. |
| `created_at_utc`, `updated_at_utc`, `deleted_at_utc` | Low | Generated | Storage | Collected | Bookkeeping; sign-out is a tombstone. |

### `consent_decisions`

| Fields | Sensitivity | Source | Feature | Status | Why it is needed |
| --- | --- | --- | --- | --- | --- |
| `id`, `user_id`, `consent_type`, `source_id`, `state`, `scopes`, `policy_version` | Low | User | Consent | Collected | Proof of what the user allowed, per consent type; required before collecting health data or device usage. |
| `decided_at_utc`, `decided_time_zone`, `decided_utc_offset_minutes` | Low | Device | Consent | Collected | When the decision was made, in UTC plus the original zone. |
| `created_at_utc` | Low | Generated | Storage | Collected | Bookkeeping. |

### `health_data_sources`

| Fields | Sensitivity | Source | Feature | Status | Why it is needed |
| --- | --- | --- | --- | --- | --- |
| `id`, `user_id`, `kind`, `source_key` | Low | App | Health import, lifestyle events | Collected | Groups records by origin: one per app that wrote to Health Connect, the aggregate source, and manual entries. |
| `provider_package` | Low (health app only) | Health Connect data origin | Explanations | Collected | Explanations say which health app a value came from (rule 10). |
| `provider_name` | Low | Health Connect data origin | Explanations | Schema only (no step yet) | The app names known packages itself. |
| `recording_device_type`, `recording_device_manufacturer`, `recording_device_model` | Low | Health Connect metadata | Explanations | Schema only (no step yet) | Would distinguish a band from a phone. Not read in step 8: the app that wrote the data is enough to explain a value ([0018](../architecture/0018-health-connect-import.md)). |
| `created_at_utc`, `updated_at_utc`, `deleted_at_utc` | Low | Generated | Storage | Collected | Bookkeeping; disconnecting is a tombstone. |

### `health_samples`

Written by the Health Connect import ([0018](../architecture/0018-health-connect-import.md)), with the consent scope of each metric.

| Fields | Sensitivity | Source | Feature | Status | Why it is needed |
| --- | --- | --- | --- | --- | --- |
| `id`, `user_id`, `data_source_id`, `metric`, `unit` | Health | Health Connect, with consent | Rhythm engine, scores | Collected | Identifies the aggregate and its unit. |
| `start_at_utc`, `start_time_zone`, `start_utc_offset_minutes`, `end_at_utc`, `end_time_zone`, `end_utc_offset_minutes` | Health | Health Connect | Rhythm engine | Collected | Interval of the aggregate (rule 9). |
| `value`, `min_value`, `max_value`, `sample_count` | Health | Health Connect | Rhythm engine, scores | Collected | Hourly steps, 5-minute heart rate, resting heart rate. |
| `value_missing_reason` | Low | Derived | Explanations | Schema only (no step yet) | The import stores no row for an interval without data, so this stays empty. |
| `data_origins` | Low (health apps only) | Health Connect data origins | Explanations | Collected | Which apps' data an hourly or 5-minute bucket combines (rule 10). |
| `source_record_id`, `source_updated_at_utc`, `idempotency_key` | Low | Health Connect, app | Idempotent import | Collected | Repeated imports never duplicate records (rule 7). |
| `created_at_utc`, `updated_at_utc`, `deleted_at_utc` | Low | Generated | Storage | Collected | Bookkeeping; source deletions become tombstones. |

### `sleep_sessions`

Health Connect sleep ([0018](../architecture/0018-health-connect-import.md)) and sleep entered by hand (life event type `sleep`).

| Fields | Sensitivity | Source | Feature | Status | Why it is needed |
| --- | --- | --- | --- | --- | --- |
| `id`, `user_id`, `data_source_id` | Low | App | Sleep | Collected | Ownership and origin (manual entry or the app that wrote it to Health Connect). |
| `start_at_utc`, `start_time_zone`, `start_utc_offset_minutes`, `end_at_utc`, `end_time_zone`, `end_utc_offset_minutes` | Health | User or Health Connect | Rhythm engine, scores | Collected | Sleep timing and duration. |
| `deep_sleep_minutes`, `light_sleep_minutes`, `rem_sleep_minutes`, `awake_minutes`, `stages_missing_reason` | Health | Health Connect | Rhythm engine | Collected | Sleep quality factors; explicit when the band reports no stages or the user entered the night by hand. |
| `note` | Sensitive (free text) | User, optional | Sleep history | Collected | Manual entries only. At most 280 characters; never logged, never sent to analytics, never used in calculations. |
| `source_record_id`, `source_updated_at_utc`, `idempotency_key`, `version` | Low | Health Connect, app | Idempotent import, sync | Collected | No duplicates; newer versions win. |
| `created_at_utc`, `updated_at_utc`, `deleted_at_utc` | Low | Generated | Storage | Collected | Bookkeeping and tombstones. |

### `activity_sessions`

Exercise logged on the phone ([0017](../architecture/0017-lifestyle-events.md)) and exercise sessions from Health Connect
([0018](../architecture/0018-health-connect-import.md)). Health Connect titles, notes and routes are never read.

| Fields | Sensitivity | Source | Feature | Status | Why it is needed |
| --- | --- | --- | --- | --- | --- |
| `id`, `user_id`, `data_source_id` | Health | User or Health Connect | Lifestyle events, rhythm engine | Collected | Ownership; logged exercise belongs to the user's `manual_entry` source, imported exercise to the app that wrote it. |
| `activity_type` | Health | Health Connect | Rhythm engine | Collected | Walking, running, cycling, strength training, sports or other: movement affects energy and recovery. The quick action does not ask for it. |
| `activity_type_missing_reason` | Low | Derived | Explanations | Collected | `not_recorded` for logged exercise: the type is explicitly unknown, never guessed. |
| `start_at_utc`, `start_time_zone`, `start_utc_offset_minutes`, `end_at_utc`, `end_time_zone`, `end_utc_offset_minutes` | Health | User or Health Connect | Lifestyle events, rhythm engine | Collected | Timing and duration of the exercise, in UTC plus the original zone. |
| `intensity`, `intensity_missing_reason` | Health | User | Lifestyle events, rhythm engine | Collected | Light, moderate or intense: hard sessions need more recovery. Missing (`source_unavailable`) for imported sessions. |
| `note` | Sensitive (free text) | User, optional | Event history | Collected | Logged exercise only. The user's own words, at most 280 characters; never logged, never sent to analytics, never used in calculations. |
| `source_record_id`, `source_updated_at_utc`, `idempotency_key`, `version` | Low | Health Connect, app | Idempotent import, sync | Collected | No duplicates; newer versions win. |
| `created_at_utc`, `updated_at_utc`, `deleted_at_utc` | Low | Generated | Storage | Collected | Bookkeeping and tombstones for deleted events. |

### `device_usage_buckets`

Requires the `device_usage` consent (checked by the import repository) and the Android usage access
permission. Uploaded by `POST /v1/device-usage` (decision
[0019](../architecture/0019-device-usage-aggregation.md)); the device is taken from the access
token. Package names are mapped to one of ten categories in memory on the phone and discarded:
neither the phone nor the server stores them, and the server refuses payloads that contain app
names or package names.

| Fields | Sensitivity | Source | Feature | Status | Why it is needed |
| --- | --- | --- | --- | --- | --- |
| `id`, `user_id`, `device_id` | Low | App | Usage aggregation | Collected | Ownership; which phone measured. |
| `bucket_start_at_utc`, `bucket_start_time_zone`, `bucket_start_utc_offset_minutes`, `bucket_duration_minutes` | Behavior | Phone | Rhythm engine | Collected | 30-minute slot. |
| `screen_on_seconds`, `unlock_count`, `app_switch_count` | Behavior | `UsageStatsManager` | Rhythm engine, overdrive detection | Collected | Fragmented attention and late screen use are rhythm factors. |
| `work_seconds`, `communication_seconds`, `social_seconds`, `video_seconds`, `games_seconds`, `browser_seconds`, `productivity_seconds`, `health_seconds`, `navigation_seconds`, `other_seconds` | Behavior | `UsageStatsManager`, categorized on the phone | Rhythm engine | Collected | What kind of use, without which apps. |
| `missing_reason` | Low | Derived | Explanations | Collected | Unmeasured slots are explicit, not zero. |
| `idempotency_key`, `source_updated_at_utc` | Low | App | Idempotent upload | Collected | Re-uploads never duplicate a slot. |
| `created_at_utc`, `updated_at_utc` | Low | Generated | Storage | Collected | Bookkeeping. |

### `check_ins`

| Fields | Sensitivity | Source | Feature | Status | Why it is needed |
| --- | --- | --- | --- | --- | --- |
| `id`, `user_id` | Identifier | Device | Check-in | Collected | Ownership; client-generated ID for offline sync. |
| `recorded_at_utc`, `recorded_time_zone`, `recorded_utc_offset_minutes` | Behavior | Device | Energy estimate | Collected | When the check-in happened, in UTC plus the original zone. |
| `self_reported_energy` | Health (self-report) | Manual check-in | Energy estimate | Collected | Main input of the estimate. |
| `sleep_duration_minutes` | Health | Manual check-in; Apple Health or Health Connect only with consent | Energy estimate | Collected | Secondary input of the estimate. |
| `sleep_duration_source` | Low | Derived | Energy estimate | Collected | Shows where the sleep value came from in explanations. |
| `self_reported_energy_missing_reason`, `sleep_duration_missing_reason` | Low | Derived | Energy estimate | Collected | Records why an input is absent instead of inventing it. |
| `form_version` | Low | Server | Check-in | Collected | Tells the earlier form (1) from the step 6 form (2) ([0016](../architecture/0016-self-check-in.md)). |
| `energy_level`, `focus_level`, `overload_level` | Health (self-report) | Manual check-in | Check-in; rhythm engine and energy estimate version 2 (step 12) | Collected | The three values of the 8-second check-in. |
| `mood_level`, `sleepiness_level`, `stress_level` | Health (self-report) | Manual check-in, optional | Check-in; rhythm engine (step 12) | Collected | Optional context the user can add. |
| `mood_missing_reason`, `sleepiness_missing_reason`, `stress_missing_reason` | Low | Derived | Explanations | Collected | A skipped value is recorded as skipped, never guessed (rules 11, 12). |
| `note` | Sensitive (free text) | Manual check-in, optional | Check-in history | Collected | The user's own words, at most 280 characters. Shown only to the user and included in export; never logged, never sent to analytics or telemetry, never used in calculations. Users are asked not to enter names or medication there. |
| `version`, `created_at_utc`, `updated_at_utc`, `deleted_at_utc` | Low | Generated | Sync | Collected | Optimistic concurrency and tombstones for offline sync; in form 2 the highest version wins. |

### `meal_events`

Lifestyle events are logged with the Today quick actions ([0017](../architecture/0017-lifestyle-events.md)).

| Fields | Sensitivity | Source | Feature | Status | Why it is needed |
| --- | --- | --- | --- | --- | --- |
| `id`, `user_id`, `size`, `size_missing_reason` | Health (lifestyle) | User | Lifestyle events, rhythm engine | Collected | Meal size (light, normal, heavy) affects energy dips. No food descriptions. |
| `meal_type`, `meal_type_missing_reason` | Health (lifestyle) | User | Rhythm engine | Collected (reason only) | The quick action does not ask which meal, so the reason is `not_recorded`. |
| `eaten_at_utc`, `eaten_time_zone`, `eaten_utc_offset_minutes` | Behavior | User | Lifestyle events, rhythm engine | Collected | When the meal was eaten. |
| `note` | Sensitive (free text) | User, optional | Event history | Collected | The user's own words, at most 280 characters. Shown only to the user and included in export; never logged, never sent to analytics or telemetry, never used in calculations. |
| `version`, `created_at_utc`, `updated_at_utc`, `deleted_at_utc` | Low | Generated | Sync | Collected | The highest version wins; deleted events are tombstones until purged. |

### `caffeine_events`

| Fields | Sensitivity | Source | Feature | Status | Why it is needed |
| --- | --- | --- | --- | --- | --- |
| `id`, `user_id`, `drink`, `drink_missing_reason` | Health (lifestyle) | User | Lifestyle events, rhythm engine, recommendations | Collected | Coffee, tea, energy drink or other: caffeine timing affects sleep and focus. No product names. |
| `amount`, `amount_missing_reason` | Health (lifestyle) | User, optional | Rhythm engine | Collected | Rough amount; `user_skipped` when left out. |
| `consumed_at_utc`, `consumed_time_zone`, `consumed_utc_offset_minutes` | Behavior | User | Lifestyle events, rhythm engine | Collected | When caffeine was consumed. |
| `note` | Sensitive (free text) | User, optional | Event history | Collected | The user's own words, at most 280 characters. Shown only to the user and included in export; never logged, never sent to analytics or telemetry, never used in calculations. |
| `version`, `created_at_utc`, `updated_at_utc`, `deleted_at_utc` | Low | Generated | Sync | Collected | The highest version wins; deleted events are tombstones until purged. |

### `rest_events`

| Fields | Sensitivity | Source | Feature | Status | Why it is needed |
| --- | --- | --- | --- | --- | --- |
| `id`, `user_id`, `rest_type` | Behavior | User | Lifestyle events, rhythm engine | Collected | Short breaks, walks, naps and screen-free rest support recovery. |
| `start_at_utc`, `start_time_zone`, `start_utc_offset_minutes`, `end_at_utc`, `end_time_zone`, `end_utc_offset_minutes` | Behavior | User | Lifestyle events, rhythm engine | Collected | Timing and duration of the rest. |
| `note` | Sensitive (free text) | User, optional | Event history | Collected | The user's own words, at most 280 characters. Shown only to the user and included in export; never logged, never sent to analytics or telemetry, never used in calculations. |
| `version`, `created_at_utc`, `updated_at_utc`, `deleted_at_utc` | Low | Generated | Sync | Collected | The highest version wins; deleted events are tombstones until purged. |

### `focus_sessions`

| Fields | Sensitivity | Source | Feature | Status | Why it is needed |
| --- | --- | --- | --- | --- | --- |
| `id`, `user_id`, `outcome` | Behavior | User | Focus sessions, rhythm engine | Collected | A session started and stopped by the user; `completed` when stopped. No task names. |
| `planned_duration_minutes` | Behavior | User | Focus sessions | Schema only (no step yet) | Planned versus actual focus; the quick action has no plan. |
| `start_at_utc`, `start_time_zone`, `start_utc_offset_minutes`, `end_at_utc`, `end_time_zone`, `end_utc_offset_minutes` | Behavior | Device | Focus sessions, rhythm engine | Collected | When focus happened; the end is empty while the session runs. |
| `self_rated_focus` | Health (self-report) | User | Rhythm engine | Schema only (no step yet) | How the session felt; the quick action asks no rating. |
| `self_rated_focus_missing_reason` | Low | Derived | Explanations | Collected | `not_recorded`: the quick action asks no rating. |
| `note` | Sensitive (free text) | User, optional | Event history | Collected | The user's own words, at most 280 characters. Shown only to the user and included in export; never logged, never sent to analytics or telemetry, never used in calculations. |
| `version`, `created_at_utc`, `updated_at_utc`, `deleted_at_utc` | Low | Generated | Sync | Collected | The highest version wins; deleted events are tombstones until purged. |

### `daily_scores`

| Fields | Sensitivity | Source | Feature | Status | Why it is needed |
| --- | --- | --- | --- | --- | --- |
| `id`, `user_id`, `local_date`, `time_zone`, `score_type` | Low | Derived | Energy Score, Intensity Debt | Schema only (step 12) | Which day and score. |
| `status`, `score_value`, `input_coverage_ratio` | Derived health | Calculated | Energy Score, Intensity Debt | Schema only (step 12) | The non-medical score and how complete its inputs were. |
| `calculation_version`, `explanation`, `computed_at_utc` | Low | Calculated | Explanations | Schema only (step 12) | Every result explains its factors (rule 10). |
| `created_at_utc`, `updated_at_utc` | Low | Generated | Storage | Schema only (step 12) | Bookkeeping. |

### `rhythm_buckets`

| Fields | Sensitivity | Source | Feature | Status | Why it is needed |
| --- | --- | --- | --- | --- | --- |
| `id`, `user_id`, `bucket_start_at_utc`, `bucket_start_time_zone`, `bucket_start_utc_offset_minutes`, `bucket_duration_minutes` | Low | Derived | Rhythm engine | Schema only (written once the engine runs in the API, step 12 or 13) | 30-minute slot of the day. |
| `status`, `state`, `energy_level`, `confidence_ratio` | Derived health | Calculated | Today dashboard | Schema only (written once the engine runs in the API, step 12 or 13) | Estimated rhythm state and its confidence. |
| `calculation_version`, `explanation`, `computed_at_utc` | Low | Calculated | Explanations | Schema only (written once the engine runs in the API, step 12 or 13) | Every result explains its factors (rule 10). |
| `created_at_utc`, `updated_at_utc` | Low | Generated | Storage | Schema only (written once the engine runs in the API, step 12 or 13) | Bookkeeping. |

### `recommendations`

| Fields | Sensitivity | Source | Feature | Status | Why it is needed |
| --- | --- | --- | --- | --- | --- |
| `id`, `user_id`, `kind`, `template_key`, `parameters` | Derived | Calculated | Recommendations | Schema only (step 14) | Which suggestion to show; rendered from a template, never generated text. |
| `explanation`, `calculation_version` | Low | Calculated | Explanations | Schema only (step 14) | Input factors behind the suggestion (rule 10). |
| `valid_from_at_utc`, `valid_from_time_zone`, `valid_from_utc_offset_minutes`, `valid_until_at_utc` | Low | Calculated | Recommendations | Schema only (step 14) | When the suggestion applies. |
| `status`, `responded_at_utc` | Behavior | User | Recommendations | Schema only (step 14) | Whether suggestions help, to tune rules. |
| `created_at_utc`, `updated_at_utc` | Low | Generated | Storage | Schema only (step 14) | Bookkeeping. |

### `sync_checkpoints`

| Fields | Sensitivity | Source | Feature | Status | Why it is needed |
| --- | --- | --- | --- | --- | --- |
| `id`, `user_id`, `device_id`, `stream`, `cursor`, `last_synced_at_utc` | Low | Server | Sync | Schema only (step 10) | Where each device continues pulling changes. |
| `created_at_utc`, `updated_at_utc` | Low | Generated | Storage | Schema only (step 10) | Bookkeeping. |

### `applied_sync_operations`

| Fields | Sensitivity | Source | Feature | Status | Why it is needed |
| --- | --- | --- | --- | --- | --- |
| `operation_id`, `user_id`, `entity_type`, `entity_id`, `payload_fingerprint`, `result`, `applied_at_utc` | Low (contains result, not payload) | Generated | Sync | Collected | Makes retried operations idempotent. |

### `audit_events`

| Fields | Sensitivity | Source | Feature | Status | Why it is needed |
| --- | --- | --- | --- | --- | --- |
| `id`, `user_id`, `action`, `entity_type`, `entity_id` | Low | Server | Accountability, security | Collected | Proves sign-ins, sign-outs, consent changes, exports and deletions happened. |
| `metadata` | Low (no health values) | Server | Accountability | Collected | Non-health context, e.g. the consent policy version. Never tokens, passwords, emails, or IP addresses. |
| `occurred_at_utc`, `created_at_utc` | Low | Server | Accountability | Collected | When it happened. |

### `data_export_jobs`

| Fields | Sensitivity | Source | Feature | Status | Why it is needed |
| --- | --- | --- | --- | --- | --- |
| `id`, `user_id`, `status`, `requested_at_utc`, `started_at_utc`, `completed_at_utc`, `expires_at_utc`, `failure_code` | Low | Server | Data export | Collected | Tracks the export the user asked for. |
| `result`, `result_bytes` | Health (copy of all account data) | Server | Data export | Collected | The export file. Removed 7 days after completion; the job row after 30 days. |
| `created_at_utc`, `updated_at_utc` | Low | Generated | Storage | Collected | Bookkeeping. |

## Consent types

Decision [0014](../architecture/0014-consent-types-export-and-deletion.md):

| Consent type | Covers | Stores data |
| --- | --- | --- |
| `health_data` | One external source (`health_connect`, `apple_health`) with scopes `sleep_duration` (sleep sessions and stages), `steps`, `heart_rate`, `resting_heart_rate`, and for Health Connect `exercise_sessions` | Imported health records |
| `device_usage` | Usage aggregates from the phone | `device_usage_buckets` |
| `notifications` | Reminders and suggestions as notifications | Nothing; the phone keeps the reminder times in `local_settings` |
| `analytics` | Product analytics (none is collected yet) | Nothing |

The import repositories refuse new data the moment the matching consent is
missing, withdrawn, or granted under an older consent text. Withdrawing can
also delete the data already collected for that type.

## On the phone

The Android app keeps its own encrypted SQLite database
([0015](../architecture/0015-flutter-app-architecture.md)). The file is
encrypted with SQLite3MultipleCiphers (ChaCha20-Poly1305); Android backup is
disabled, so neither the database nor its key leaves the phone. "Delete data
on this phone" in the app signs out and empties every table below; the
database key, which protects nothing once the tables are empty, stays. Signing
out removes the account data (consent decisions, check-ins, lifestyle events,
Health Connect imports, device usage buckets and the write queue) and keeps the
preferences.
`apps/mobile/test/core/database/data_inventory_test.dart` fails if a local
column is missing here.

### Phone table `local_settings`

| Fields | Sensitivity | Source | Feature | Status | Why it is needed |
| --- | --- | --- | --- | --- | --- |
| `id` | Low | App | Storage | Collected | Always 1: the table has exactly one row. |
| `theme_preference`, `language_preference` | Low | User | Settings | Collected | Light or dark theme and app language, or "follow the system". |
| `onboarding_completed_at_utc` | Low | App | First start | Collected | Shows the welcome flow only once. |
| `reminders_enabled`, `reminder_times` | Low | User | Check-in reminders | Collected | Whether reminders are on and at which local times (minutes after midnight, at most four). Off by default; never uploaded. |

### Phone table `check_ins`

Account data: removed at sign-out. Decision [0016](../architecture/0016-self-check-in.md).

| Fields | Sensitivity | Source | Feature | Status | Why it is needed |
| --- | --- | --- | --- | --- | --- |
| `id`, `version` | Low | App | Check-in, sync | Collected | Created when the form opens; the version counts saved edits so the server keeps the latest. |
| `recorded_at_utc`, `recorded_time_zone`, `recorded_utc_offset_minutes` | Behavior | Device clock and time zone | Check-in | Collected | When the check-in was made (rule 9). |
| `changed_at_utc`, `changed_time_zone`, `changed_utc_offset_minutes` | Low | Device clock and time zone | Check-in editing | Collected | When the last edit was made; edits are allowed for 15 minutes. |
| `energy_level`, `focus_level`, `overload_level` | Health (self-report) | User | Check-in | Collected | The three values of the check-in. Same as the server table. |
| `mood_level`, `sleepiness_level`, `stress_level` | Health (self-report) | User, optional | Check-in | Collected | Optional values; `null` when skipped. |
| `note` | Sensitive (free text) | User, optional | Check-in history | Collected | At most 280 characters; never logged and never sent anywhere except the user's own account. |
| `synced_version` | Low | App | Sync | Collected | The latest version the server confirmed. |

### Phone table `life_events`

Account data: removed at sign-out. Decisions [0017](../architecture/0017-lifestyle-events.md) and [0018](../architecture/0018-health-connect-import.md) (sleep). One table
for all six event types; the server stores each type in its own table.

| Fields | Sensitivity | Source | Feature | Status | Why it is needed |
| --- | --- | --- | --- | --- | --- |
| `id`, `version` | Low | App | Lifestyle events, sync | Collected | Created when the event is logged; the version counts saved changes so the server keeps the latest. |
| `type`, `choice`, `amount` | Health (lifestyle) | User | Lifestyle events | Collected | What was logged: meal size, drink and optional amount, exercise intensity, kind of rest, a focus session, or sleep entered by hand. Also used to show recent choices first. |
| `start_at_utc`, `start_time_zone`, `start_utc_offset_minutes` | Behavior | Device clock and time zone | Lifestyle events | Collected | When it happened or started (rule 9). |
| `end_at_utc`, `end_time_zone`, `end_utc_offset_minutes` | Behavior | Device clock and time zone | Lifestyle events | Collected | End of exercise, rest, sleep (wake time) and stopped focus sessions; empty for meals, caffeine and a running session. |
| `note` | Sensitive (free text) | User, optional | Event history | Collected | At most 280 characters; never logged and never sent anywhere except the user's own account. |
| `deleted` | Low | User | Undo and delete | Collected | A deleted event stays until the server has the deletion, so undo and sync work offline. |
| `synced_version` | Low | App | Sync | Collected | The latest version the server confirmed. |

### Phone table `consent_decisions`

| Fields | Sensitivity | Source | Feature | Status | Why it is needed |
| --- | --- | --- | --- | --- | --- |
| `id`, `consent_type`, `source_id`, `state`, `scopes`, `policy_version` | Consent record | User | Consent | Collected | The user's decisions, applied on the phone at once and uploaded when signed in. Same fields as the server table. |
| `decided_at_utc`, `decided_time_zone`, `decided_utc_offset_minutes` | Low | Device clock and time zone | Consent | Collected | When the decision was made (rule 9). |
| `delete_collected_data` | Low | User | Disconnecting Health Connect | Collected | A withdrawal that also asks the server to delete the data collected under the consent. |
| `synced_at_utc` | Low | App | Sync | Collected | Whether the server has the decision. |

### Phone table `health_records`

Account data: removed at sign-out. Decision [0018](../architecture/0018-health-connect-import.md). Data read from Health
Connect after both the consent scope and the Health Connect permission are
granted, stored before any upload. A missing hour or night has no row; it is
never stored as zero.

| Fields | Sensitivity | Source | Feature | Status | Why it is needed |
| --- | --- | --- | --- | --- | --- |
| `key`, `kind`, `source_key` | Low | App | Health Connect import, sync | Collected | Idempotency key of the upload, the record kind, and the source: `health_connect:aggregate` for buckets or `health_connect:<package>` of the app that wrote the record. |
| `source_record_id` | Low | Health Connect | Health Connect import | Collected | Health Connect's record ID, to apply changes and deletions; never shown or logged. |
| `source_updated_at_utc` | Low | Health Connect | Sync | Collected | When the source last changed the record, or when a bucket was aggregated; orders versions on the server. |
| `deleted` | Low | Health Connect | Sync | Collected | Deleted in Health Connect; kept until the server has the deletion. |
| `start_at_utc`, `start_time_zone`, `start_utc_offset_minutes`, `end_at_utc`, `end_time_zone`, `end_utc_offset_minutes` | Behavior | Health Connect | Health Connect import | Collected | When the bucket, session or measurement happened, with the recorded offset (rule 9). |
| `step_count` | Health | Health Connect | Rhythm inputs | Collected | Steps per UTC hour from Health Connect's aggregate, which counts steps written by several apps once. |
| `min_bpm`, `avg_bpm`, `max_bpm`, `sample_count` | Health | Health Connect | Rhythm inputs | Collected | Heart rate pooled over every app per 5 minutes. |
| `bpm` | Health | Health Connect | Rhythm inputs | Collected | Resting heart rate. |
| `data_origins` | Low | Health Connect | Duplicates and diagnostics | Collected | Packages that contributed to a bucket. |
| `deep_minutes`, `light_minutes`, `rem_minutes`, `awake_minutes`, `stages_missing_reason` | Health | Health Connect | Sleep | Collected | Sleep stages in minutes, each `null` when not recorded; the reason says why stages are missing. |
| `activity_type` | Health (lifestyle) | Health Connect | Exercise | Collected | The exercise type mapped to walking, running, cycling, strength training, sports or other. Titles, notes and routes are never read. |
| `version`, `synced_version` | Low | App | Sync | Collected | Changes since import and the latest version the server confirmed. |
| `rejected_version`, `rejected_code` | Low | App | Sync and diagnostics | Collected | The version the server refused for good and its stable error code; not sent again until the record changes. |

### Phone table `health_sync_states`

Account data: removed at sign-out. One row per Health Connect data type.

| Fields | Sensitivity | Source | Feature | Status | Why it is needed |
| --- | --- | --- | --- | --- | --- |
| `metric` | Low | App | Health Connect import | Collected | The data type. |
| `changes_token` | Low | Health Connect | Incremental import | Collected | Health Connect's changes token, to read only what changed; never shown or logged. |
| `oldest_imported_at_utc` | Low | App | Incremental import | Collected | The earliest time read, for re-aggregation and the history import. |
| `last_attempt_at_utc`, `last_success_at_utc`, `last_error_code` | Low | App | Diagnostics | Collected | When the import ran and succeeded, and the stable code of the last failure. |
| `skipped_count` | Low | App | Diagnostics | Collected | Values outside the allowed ranges skipped by the last import (never clamped). |

### Phone table `device_usage_buckets`

Account data: removed at sign-out. Written only while the `device_usage` consent is given
([0019](../architecture/0019-device-usage-aggregation.md)). One row per 30-minute bucket;
no package or app name is stored.

| Fields | Sensitivity | Source | Feature | Status | Why it is needed |
| --- | --- | --- | --- | --- | --- |
| `bucket_start_utc`, `bucket_start_time_zone`, `bucket_start_utc_offset_minutes` | Behavior | Phone | Usage aggregation | Collected | The half hour, in UTC plus the zone and offset (rule 9). |
| `missing_reason` | Low | Derived | Explanations | Collected | `no_consent` while usage access is off, `source_unavailable` for time Android no longer had events for; then no measurement is stored (rules 11, 12). |
| `screen_on_seconds`, `unlock_count`, `app_switch_count` | Behavior | `UsageStatsManager` | Rhythm engine | Collected | Screen-active time, unlocks and switches between apps. |
| `work_seconds`, `communication_seconds`, `social_seconds`, `video_seconds`, `games_seconds`, `browser_seconds`, `productivity_seconds`, `health_seconds`, `navigation_seconds`, `other_seconds` | Behavior | `UsageStatsManager`, categorized on the phone | Rhythm engine | Collected | Time per category; the package names behind it are discarded after categorizing. |
| `computed_at_utc`, `version`, `synced_version`, `rejected_version`, `rejected_code` | Low | App | Idempotent upload | Collected | Which computation is newest, what the server has, and buckets it refused. |

### Phone table `device_usage_states`

Account data: removed at sign-out. A single row.

| Fields | Sensitivity | Source | Feature | Status | Why it is needed |
| --- | --- | --- | --- | --- | --- |
| `id` | Low | App | Usage aggregation | Collected | Always 1. |
| `first_measured_at_utc`, `processed_until_utc` | Low | App | Usage aggregation | Collected | Where measuring started and where the next run continues. |
| `last_run_at_utc`, `last_success_at_utc`, `last_error_code` | Low | App | Diagnostics | Collected | When collection ran and succeeded, and the stable code of the last failure. |

### Phone table `outbox_operations`

| Fields | Sensitivity | Source | Feature | Status | Why it is needed |
| --- | --- | --- | --- | --- | --- |
| `id`, `kind`, `payload` | Same as the queued record | App | Offline write queue | Collected | A change waiting for upload; the ID is the record ID, so uploads are idempotent. Consent decisions, check-ins and lifestyle events are queued; for a check-in or an event only its latest version waits. Health Connect rows wait in `health_records`; one operation (`health-upload`, payload only an import-run marker) uploads them in batches. Device usage buckets wait in `device_usage_buckets` and are uploaded the same way by `device-usage-upload`. |
| `created_at_utc`, `attempts`, `next_attempt_at_utc`, `status` | Low | App | Offline write queue | Collected | Order, retry with backoff and jitter, refused changes (`rejected`) and changes given up after too many failed attempts (`dead_letter`, [0021](../architecture/0021-offline-first-synchronization.md)). |
| `last_error` | Low | App | Offline write queue | Collected | A stable error code such as `validation_failed:scopes`; never a server message or record content. |

### Phone table `sync_category_states`

Account data: removed at sign-out ([0021](../architecture/0021-offline-first-synchronization.md)).
One row per data category; only times and codes, no record content.

| Fields | Sensitivity | Source | Feature | Status | Why it is needed |
| --- | --- | --- | --- | --- | --- |
| `category` | Low | App | Sync status | Collected | `consents`, `check_ins`, `life_events`, `health_data` or `device_usage`. |
| `last_attempt_at_utc`, `last_success_at_utc`, `last_error_code` | Low | App | Sync status | Collected | When uploads of the category last ran and succeeded, and the stable code of the last failure, shown on the data and privacy screen. |

### Phone secure storage

Kept in `flutter_secure_storage` (Android Keystore), never in preferences or
files:

| Key | Contents | Removed |
| --- | --- | --- |
| `flowwave.auth.tokens.v1` | Access and refresh token with their expiry times | At sign-out and account deletion. |
| `flowwave.database.key.v1` | Random 256-bit key of the local database | When local data is deleted after a lost key; otherwise kept with the app. |

## Held in memory only

Package names of the apps used on the phone exist only in memory while one
batch of usage events is categorized (decision
[0019](../architecture/0019-device-usage-aggregation.md)); they are never
stored, logged or uploaded. Of each usage event only the type, the time and,
for activity events, the package are read.

The rate limiter keeps a counter per client IP address and per hashed email
for at most one limit window (decision 0013). IP addresses are not written to
the database, audit events, or logs.

## Declared external sources

| Source | Scopes FlowWave may request | Status |
| --- | --- | --- |
| Apple Health | `sleep_duration`, `steps`, `heart_rate`, `resting_heart_rate` | Declared only; no adapter exists, nothing is collected. |

Health Connect is integrated since step 8 ([0018](../architecture/0018-health-connect-import.md)). It
is never asked for active or total calories, distance, HRV or oxygen
saturation: no FlowWave feature uses them, so their permissions are not
declared.

## Deletion

Deleting a user row cascades to every table that has a `user_id`, except
`audit_events`, where `user_id` becomes NULL and the event stays without
personal data. Covered by `db/tests/01_ported_constraints.test.sql` and
`db/tests/02_data_model.test.sql`.

`DELETE /v1/account` (current password required) deletes the user row in one
transaction and returns the ID of the `account_deleted` audit event as a
receipt. There is no grace period. Covered by `apps/api/test/account.test.ts`.

An hourly retention job removes ended sessions after 30 days, export files
after 7 days, export jobs after 30 days, and tombstones (`deleted_at_utc`) of
records and events after 90 days. Devices and data sources are kept while the
account exists, because records refer to them.
