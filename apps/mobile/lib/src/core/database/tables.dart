import 'dart:convert';

import 'package:drift/drift.dart';

/// App preferences and first-start progress. Exactly one row (`id = 1`).
/// Not account data: kept at sign-out, removed by "delete data on this
/// device".
@DataClassName('LocalSettingsRow')
class LocalSettings extends Table {
  IntColumn get id => integer()();

  /// `system`, `light` or `dark`.
  TextColumn get themePreference =>
      text().withDefault(const Constant('system'))();

  /// `system`, `en` or `pl`.
  TextColumn get languagePreference =>
      text().withDefault(const Constant('system'))();

  /// When the user finished onboarding; `null` until then.
  DateTimeColumn get onboardingCompletedAtUtc => dateTime().nullable()();

  /// Check-in reminders (decision 0016); off by default.
  BoolColumn get remindersEnabled =>
      boolean().withDefault(const Constant(false))();

  /// Reminder times as minutes after local midnight, a JSON array of at
  /// most four values.
  TextColumn get reminderTimes =>
      text().withDefault(const Constant('[]')).map(const IntListConverter())();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => ['CHECK (id = 1)'];
}

/// Self check-ins of form version 2 (decision 0016). Account data: removed
/// at sign-out.
@DataClassName('CheckInRow')
class CheckIns extends Table {
  /// UUID generated when the form opens; also the outbox operation ID.
  TextColumn get id => text()();

  /// When the check-in was first saved. Never changes.
  DateTimeColumn get recordedAtUtc => dateTime()();
  TextColumn get recordedTimeZone => text()();
  IntColumn get recordedUtcOffsetMinutes => integer()();

  /// When the current version was saved; at most 15 minutes after
  /// `recorded_at_utc`.
  DateTimeColumn get changedAtUtc => dateTime()();
  TextColumn get changedTimeZone => text()();
  IntColumn get changedUtcOffsetMinutes => integer()();

  IntColumn get energyLevel => integer()();
  IntColumn get focusLevel => integer()();
  IntColumn get overloadLevel => integer()();

  /// Optional values; `null` means the user skipped them.
  IntColumn get moodLevel => integer().nullable()();
  IntColumn get sleepinessLevel => integer().nullable()();
  IntColumn get stressLevel => integer().nullable()();

  /// Trimmed free text, at most 280 characters; never empty.
  TextColumn get note => text().nullable()();

  /// 1 when created, plus one for each saved edit.
  IntColumn get version => integer()();

  /// The highest version the server confirmed; `null` until the first.
  IntColumn get syncedVersion => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    'CHECK (energy_level BETWEEN 1 AND 10)',
    'CHECK (focus_level BETWEEN 1 AND 10)',
    'CHECK (overload_level BETWEEN 1 AND 10)',
    'CHECK (mood_level BETWEEN 1 AND 5)',
    'CHECK (sleepiness_level BETWEEN 1 AND 5)',
    'CHECK (stress_level BETWEEN 1 AND 5)',
    'CHECK (note IS NULL OR length(note) > 0)',
    'CHECK (version >= 1)',
    'CHECK (synced_version IS NULL OR synced_version >= 1)',
  ];
}

/// Lifestyle events (decision 0017) and sleep entered by hand (decision
/// 0018); the server keeps one table per type. Account data: removed at
/// sign-out.
@DataClassName('LifeEventRow')
@TableIndex(name: 'life_events_start_at', columns: {#startAtUtc})
class LifeEvents extends Table {
  /// UUID generated when the event is logged; also the outbox operation ID.
  TextColumn get id => text()();

  /// `meal`, `caffeine`, `exercise`, `rest`, `focus` or `sleep`. Never
  /// changes.
  TextColumn get type => text()();

  /// Meal size, drink, exercise intensity or kind of rest; `null` for focus
  /// and sleep.
  TextColumn get choice => text().nullable()();

  /// Caffeine only; `null` when left out.
  TextColumn get amount => text().nullable()();

  /// When it happened, or started.
  DateTimeColumn get startAtUtc => dateTime()();
  TextColumn get startTimeZone => text()();
  IntColumn get startUtcOffsetMinutes => integer()();

  /// End of exercise, rest, sleep and a stopped focus session.
  DateTimeColumn get endAtUtc => dateTime().nullable()();
  TextColumn get endTimeZone => text().nullable()();
  IntColumn get endUtcOffsetMinutes => integer().nullable()();

  /// Trimmed free text, at most 280 characters; never empty.
  TextColumn get note => text().nullable()();

  /// Kept until the server has the deletion, so undo and sync work offline.
  BoolColumn get deleted => boolean().withDefault(const Constant(false))();

  /// 1 when logged, plus one for each saved change.
  IntColumn get version => integer()();

  /// The highest version the server confirmed; `null` until the first.
  IntColumn get syncedVersion => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    "CHECK (type IN ('meal', 'caffeine', 'exercise', 'rest', 'focus', "
        "'sleep'))",
    'CHECK ((end_at_utc IS NULL) = (end_time_zone IS NULL) '
        'AND (end_at_utc IS NULL) = (end_utc_offset_minutes IS NULL))',
    'CHECK (note IS NULL OR length(note) > 0)',
    'CHECK (version >= 1)',
    'CHECK (synced_version IS NULL OR synced_version >= 1)',
  ];
}

/// The user's consent decisions on this phone, an append-only log like the
/// server's `consent_decisions` (decision 0014). Account data: removed at
/// sign-out.
@DataClassName('ConsentDecisionRow')
class ConsentDecisions extends Table {
  /// UUID generated on the phone; also the idempotency key of the upload.
  TextColumn get id => text()();

  /// `health_data`, `device_usage`, `notifications` or `analytics`.
  TextColumn get consentType => text()();

  /// The external source for `health_data`, otherwise `null`.
  TextColumn get sourceId => text().nullable()();

  /// `granted` or `revoked`.
  TextColumn get state => text()();

  /// Granted scopes as a JSON array; empty for revocations and other types.
  TextColumn get scopes => text().map(const StringListConverter())();

  TextColumn get policyVersion => text()();

  DateTimeColumn get decidedAtUtc => dateTime()();
  TextColumn get decidedTimeZone => text()();
  IntColumn get decidedUtcOffsetMinutes => integer()();

  /// A withdrawal that also asks the server to delete the data collected
  /// under the consent (decision 0018, disconnecting Health Connect).
  BoolColumn get deleteCollectedData =>
      boolean().withDefault(const Constant(false))();

  /// When the server confirmed the decision; `null` while only on the phone.
  DateTimeColumn get syncedAtUtc => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// The offline write queue (decision 0007). Filled only while sync is on.
/// Account data: removed at sign-out.
@DataClassName('OutboxOperationRow')
class OutboxOperations extends Table {
  /// Operation ID, equal to the ID of the entity it uploads (rule 7).
  TextColumn get id => text()();

  /// Which transport sends it, for example `consent_decision`.
  TextColumn get kind => text()();

  /// The request body as JSON.
  TextColumn get payload => text()();

  DateTimeColumn get createdAtUtc => dateTime()();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  DateTimeColumn get nextAttemptAtUtc => dateTime()();

  /// `pending`; `rejected` when the API refused it for good; `dead_letter`
  /// after too many failed attempts (decision 0021).
  TextColumn get status => text().withDefault(const Constant('pending'))();

  /// Stable failure code of the last attempt, never a server message.
  TextColumn get lastError => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Data imported from Health Connect (decision 0018): steps per UTC hour,
/// heart rate per 5 minutes, resting heart rate, sleep sessions and exercise
/// sessions. A missing hour or night has no row; it is never stored as zero
/// (rules 11, 12). Account data: removed at sign-out.
@DataClassName('HealthRecordRow')
@TableIndex(name: 'health_records_kind_start', columns: {#kind, #startAtUtc})
class HealthRecords extends Table {
  /// The upload's idempotency key: `hc:<kind>:<bucket start>` for buckets,
  /// `hc:<kind>:<record ID>` for records.
  TextColumn get key => text()();

  /// `steps`, `heart_rate`, `resting_heart_rate`, `sleep_session` or
  /// `exercise_session`.
  TextColumn get kind => text()();

  /// `health_connect:aggregate` for buckets, otherwise
  /// `health_connect:<package of the app that wrote it>`.
  TextColumn get sourceKey => text()();

  /// Health Connect record ID; `null` for buckets. Never shown or logged.
  TextColumn get sourceRecordId => text().nullable()();

  /// When the source last changed the record, or when a bucket was
  /// aggregated; orders versions on the server.
  DateTimeColumn get sourceUpdatedAtUtc => dateTime()();

  /// Deleted in Health Connect; kept until the server has the deletion.
  BoolColumn get deleted => boolean().withDefault(const Constant(false))();

  /// Start of the bucket or session, or the time of a resting heart rate.
  DateTimeColumn get startAtUtc => dateTime()();
  TextColumn get startTimeZone => text()();
  IntColumn get startUtcOffsetMinutes => integer()();

  /// End of the bucket or session; equal to the start for resting heart
  /// rate.
  DateTimeColumn get endAtUtc => dateTime()();
  TextColumn get endTimeZone => text()();
  IntColumn get endUtcOffsetMinutes => integer()();

  /// Steps in the hour (0 is a measured value).
  IntColumn get stepCount => integer().nullable()();

  /// Heart rate in the 5 minutes, pooled over every app.
  RealColumn get minBpm => real().nullable()();
  RealColumn get avgBpm => real().nullable()();
  RealColumn get maxBpm => real().nullable()();
  IntColumn get sampleCount => integer().nullable()();

  /// Resting heart rate.
  RealColumn get bpm => real().nullable()();

  /// Packages that contributed to a bucket, as a JSON array.
  TextColumn get dataOrigins => text()
      .withDefault(const Constant('[]'))
      .map(const StringListConverter())();

  /// Sleep stages in whole minutes; `null` when the stage was not recorded.
  IntColumn get deepMinutes => integer().nullable()();
  IntColumn get lightMinutes => integer().nullable()();
  IntColumn get remMinutes => integer().nullable()();
  IntColumn get awakeMinutes => integer().nullable()();

  /// Set when a sleep session has no detailed stages (`source_unavailable`).
  TextColumn get stagesMissingReason => text().nullable()();

  /// Exercise type mapped to FlowWave's activity types.
  TextColumn get activityType => text().nullable()();

  /// 1 when imported, plus one for each change.
  IntColumn get version => integer()();

  /// The highest version the server confirmed; `null` until the first.
  IntColumn get syncedVersion => integer().nullable()();

  /// The version the server refused for good and its stable error code;
  /// not uploaded again until the record changes.
  IntColumn get rejectedVersion => integer().nullable()();
  TextColumn get rejectedCode => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {key};

  @override
  List<String> get customConstraints => [
    "CHECK (kind IN ('steps', 'heart_rate', 'resting_heart_rate', "
        "'sleep_session', 'exercise_session'))",
    'CHECK (end_at_utc >= start_at_utc)',
    'CHECK (step_count IS NULL OR step_count BETWEEN 0 AND 100000)',
    'CHECK (min_bpm IS NULL OR min_bpm BETWEEN 20 AND 250)',
    'CHECK (max_bpm IS NULL OR max_bpm BETWEEN 20 AND 250)',
    'CHECK (bpm IS NULL OR bpm BETWEEN 20 AND 250)',
    'CHECK (version >= 1)',
  ];
}

/// Import progress per Health Connect data type (decision 0018). Account
/// data: removed at sign-out.
@DataClassName('HealthSyncStateRow')
class HealthSyncStates extends Table {
  /// `steps`, `heart_rate`, `resting_heart_rate`, `sleep` or `exercise`.
  TextColumn get metric => text()();

  /// Health Connect changes token; never shown or logged.
  TextColumn get changesToken => text().nullable()();

  /// The earliest time read so far.
  DateTimeColumn get oldestImportedAtUtc => dateTime().nullable()();

  DateTimeColumn get lastAttemptAtUtc => dateTime().nullable()();
  DateTimeColumn get lastSuccessAtUtc => dateTime().nullable()();

  /// Stable code of the last failure; `null` after a success.
  TextColumn get lastErrorCode => text().nullable()();

  /// Values outside the allowed ranges skipped by the last import.
  IntColumn get skippedCount => integer().withDefault(const Constant(0))();

  @override
  Set<Column<Object>> get primaryKey => {metric};
}

class StringListConverter extends TypeConverter<List<String>, String> {
  const StringListConverter();

  @override
  List<String> fromSql(String fromDb) =>
      (jsonDecode(fromDb) as List<Object?>).cast<String>();

  @override
  String toSql(List<String> value) => jsonEncode(value);
}

class IntListConverter extends TypeConverter<List<int>, String> {
  const IntListConverter();

  @override
  List<int> fromSql(String fromDb) =>
      (jsonDecode(fromDb) as List<Object?>).cast<int>();

  @override
  String toSql(List<int> value) => jsonEncode(value);
}

/// Device usage per 30-minute bucket (decision 0019): screen-active time,
/// unlocks, app switches and seconds per category, or why the bucket could
/// not be measured. No package or app name is stored. Account data: removed
/// at sign-out.
@DataClassName('DeviceUsageBucketRow')
class DeviceUsageBuckets extends Table {
  /// :00 or :30 UTC; one row per bucket on this phone.
  DateTimeColumn get bucketStartUtc => dateTime()();
  TextColumn get bucketStartTimeZone => text()();
  IntColumn get bucketStartUtcOffsetMinutes => integer()();

  /// `no_consent` (no usage access) or `source_unavailable`; then every
  /// measurement is `null`.
  TextColumn get missingReason => text().nullable()();

  IntColumn get screenOnSeconds => integer().nullable()();
  IntColumn get unlockCount => integer().nullable()();
  IntColumn get appSwitchCount => integer().nullable()();
  IntColumn get workSeconds => integer().nullable()();
  IntColumn get communicationSeconds => integer().nullable()();
  IntColumn get socialSeconds => integer().nullable()();
  IntColumn get videoSeconds => integer().nullable()();
  IntColumn get gamesSeconds => integer().nullable()();
  IntColumn get browserSeconds => integer().nullable()();
  IntColumn get productivitySeconds => integer().nullable()();
  IntColumn get healthSeconds => integer().nullable()();
  IntColumn get navigationSeconds => integer().nullable()();
  IntColumn get otherSeconds => integer().nullable()();

  /// When the phone computed the bucket; the server keeps the latest.
  DateTimeColumn get computedAtUtc => dateTime()();

  /// 1 when written, plus one for each change.
  IntColumn get version => integer()();

  /// The highest version the server confirmed; `null` until the first.
  IntColumn get syncedVersion => integer().nullable()();

  /// The version the server refused for good and its stable error code.
  IntColumn get rejectedVersion => integer().nullable()();
  TextColumn get rejectedCode => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {bucketStartUtc};

  @override
  List<String> get customConstraints => [
    'CHECK (missing_reason IS NULL OR missing_reason IN '
        "('no_consent', 'source_unavailable'))",
    'CHECK ((missing_reason IS NULL) = (screen_on_seconds IS NOT NULL))',
    'CHECK (screen_on_seconds IS NULL OR screen_on_seconds BETWEEN 0 AND 1800)',
    'CHECK (version >= 1)',
  ];
}

/// Collection progress (decision 0019); a single row. Account data: removed
/// at sign-out.
@DataClassName('DeviceUsageStateRow')
class DeviceUsageStates extends Table {
  IntColumn get id => integer()();

  /// The first run with both the consent and usage access.
  DateTimeColumn get firstMeasuredAtUtc => dateTime().nullable()();

  /// End of the last bucket written.
  DateTimeColumn get processedUntilUtc => dateTime().nullable()();

  DateTimeColumn get lastRunAtUtc => dateTime().nullable()();
  DateTimeColumn get lastSuccessAtUtc => dateTime().nullable()();

  /// Stable code of the last failure; `null` after a success.
  TextColumn get lastErrorCode => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => ['CHECK (id = 1)'];
}

/// Upload progress per data category (decision 0021): `consents`,
/// `check_ins`, `life_events`, `health_data` or `device_usage`. Only times
/// and stable error codes; account data, removed at sign-out.
@DataClassName('SyncCategoryStateRow')
class SyncCategoryStates extends Table {
  TextColumn get category => text()();
  DateTimeColumn get lastAttemptAtUtc => dateTime().nullable()();
  DateTimeColumn get lastSuccessAtUtc => dateTime().nullable()();

  /// Stable code of the last failure; `null` after a success.
  TextColumn get lastErrorCode => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {category};
}
