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

/// Lifestyle events of all five types (decision 0017); the server keeps one
/// table per type. Account data: removed at sign-out.
@DataClassName('LifeEventRow')
@TableIndex(name: 'life_events_start_at', columns: {#startAtUtc})
class LifeEvents extends Table {
  /// UUID generated when the event is logged; also the outbox operation ID.
  TextColumn get id => text()();

  /// `meal`, `caffeine`, `exercise`, `rest` or `focus`. Never changes.
  TextColumn get type => text()();

  /// Meal size, drink, exercise intensity or kind of rest; `null` for focus.
  TextColumn get choice => text().nullable()();

  /// Caffeine only; `null` when left out.
  TextColumn get amount => text().nullable()();

  /// When it happened, or started.
  DateTimeColumn get startAtUtc => dateTime()();
  TextColumn get startTimeZone => text()();
  IntColumn get startUtcOffsetMinutes => integer()();

  /// End of exercise, rest and a stopped focus session.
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
    "CHECK (type IN ('meal', 'caffeine', 'exercise', 'rest', 'focus'))",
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

  /// `pending`, or `rejected` when the API refused it for good.
  TextColumn get status => text().withDefault(const Constant('pending'))();

  /// Stable failure code of the last attempt, never a server message.
  TextColumn get lastError => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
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
