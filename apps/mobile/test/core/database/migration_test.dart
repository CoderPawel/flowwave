import 'package:drift/drift.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flowwave_mobile/src/core/database/app_database.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../generated_migrations/schema.dart';
import '../../generated_migrations/schema_v1.dart' as v1;
import '../../generated_migrations/schema_v2.dart' as v2;
import '../../generated_migrations/schema_v3.dart' as v3;
import '../../generated_migrations/schema_v4.dart' as v4;
import '../../generated_migrations/schema_v5.dart' as v5;

/// Every schema version is kept in `drift_schemas/`; the helpers in
/// `test/generated_migrations/` are generated from it
/// (`dart run drift_dev schema generate drift_schemas/ test/generated_migrations/`).
/// The app always migrates to the newest version, so every older version is
/// checked against it.
void main() {
  late SchemaVerifier verifier;

  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    verifier = SchemaVerifier(GeneratedHelper());
  });

  const latest = 6;

  for (final from in [1, 2, 3, 4, 5]) {
    test('upgrading from version $from gives the newest schema', () async {
      final connection = await verifier.startAt(from);
      final db = AppDatabase(connection);
      addTearDown(db.close);
      expect(db.schemaVersion, latest);
      await verifier.migrateAndValidate(db, latest);
    });
  }

  test('upgrading keeps settings and queued uploads', () async {
    final schema = await verifier.schemaAt(1);
    final old = v1.DatabaseAtV1(schema.newConnection());
    await old.customStatement(
      "INSERT INTO local_settings (id, language_preference) VALUES (1, 'pl')",
    );
    await old.customStatement(
      'INSERT INTO outbox_operations '
      '(id, kind, payload, created_at_utc, next_attempt_at_utc) '
      "VALUES ('op-1', 'consent_decision', '{}', "
      "'2026-11-28T09:00:00.000Z', '2026-11-28T09:00:00.000Z')",
    );
    await old.close();

    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, latest);

    final settings = await db.select(db.localSettings).getSingle();
    expect(settings.languagePreference, 'pl');
    expect(settings.remindersEnabled, isFalse, reason: 'reminders start off');
    expect(settings.reminderTimes, isEmpty);
    expect(await db.select(db.outboxOperations).get(), hasLength(1));
    expect(await db.select(db.checkIns).get(), isEmpty);
  });

  test('upgrading from version 2 keeps check-ins and adds no events', () async {
    final schema = await verifier.schemaAt(2);
    final old = v2.DatabaseAtV2(schema.newConnection());
    await old.customStatement(
      'INSERT INTO local_settings (id, reminders_enabled) VALUES (1, 1)',
    );
    await old.customStatement(
      'INSERT INTO check_ins (id, recorded_at_utc, recorded_time_zone, '
      'recorded_utc_offset_minutes, changed_at_utc, changed_time_zone, '
      'changed_utc_offset_minutes, energy_level, focus_level, overload_level, '
      'version) '
      "VALUES ('c-1', '2026-11-29T09:00:00.000Z', 'Europe/Warsaw', 60, "
      "'2026-11-29T09:00:00.000Z', 'Europe/Warsaw', 60, 7, 5, 3, 1)",
    );
    await old.close();

    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, latest);

    expect(
      (await db.select(db.localSettings).getSingle()).remindersEnabled,
      isTrue,
    );
    expect(await db.select(db.checkIns).get(), hasLength(1));
    expect(await db.select(db.lifeEvents).get(), isEmpty);
  });

  test('upgrading from version 3 keeps events and consent, and allows '
      'sleep', () async {
    final schema = await verifier.schemaAt(3);
    final old = v3.DatabaseAtV3(schema.newConnection());
    await old.customStatement('INSERT INTO local_settings (id) VALUES (1)');
    await old.customStatement(
      'INSERT INTO life_events (id, type, choice, start_at_utc, '
      'start_time_zone, start_utc_offset_minutes, version) '
      "VALUES ('e-1', 'meal', 'small', '2026-11-29T12:00:00.000Z', "
      "'Europe/Warsaw', 60, 1)",
    );
    await old.customStatement(
      'INSERT INTO consent_decisions (id, consent_type, source_id, state, '
      'scopes, policy_version, decided_at_utc, decided_time_zone, '
      'decided_utc_offset_minutes) '
      "VALUES ('d-1', 'health_data', 'health_connect', 'granted', "
      "'[\"steps\"]', '2026-11-28', '2026-11-28T09:00:00.000Z', "
      "'Europe/Warsaw', 60)",
    );
    await old.close();

    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, latest);

    final events = await db.select(db.lifeEvents).get();
    expect(events.single.choice, 'small');
    final decision = await db.select(db.consentDecisions).getSingle();
    expect(decision.deleteCollectedData, isFalse);
    expect(await db.select(db.healthRecords).get(), isEmpty);
    expect(await db.select(db.healthSyncStates).get(), isEmpty);
    await db.customStatement(
      'INSERT INTO life_events (id, type, start_at_utc, start_time_zone, '
      'start_utc_offset_minutes, end_at_utc, end_time_zone, '
      'end_utc_offset_minutes, version) '
      "VALUES ('s-1', 'sleep', '2026-11-29T22:00:00.000Z', 'Europe/Warsaw', "
      "60, '2026-11-30T06:00:00.000Z', 'Europe/Warsaw', 60, 1)",
    );
    expect(await db.select(db.lifeEvents).get(), hasLength(2));
  });

  test('upgrading from version 4 keeps Health Connect rows and adds empty '
      'device usage tables', () async {
    final schema = await verifier.schemaAt(4);
    final old = v4.DatabaseAtV4(schema.newConnection());
    await old.customStatement('INSERT INTO local_settings (id) VALUES (1)');
    await old.customStatement(
      'INSERT INTO health_sync_states (metric, skipped_count) '
      "VALUES ('steps', 0)",
    );
    await old.close();

    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, latest);

    expect(await db.select(db.healthSyncStates).get(), hasLength(1));
    expect(await db.select(db.deviceUsageBuckets).get(), isEmpty);
    expect(await db.select(db.deviceUsageStates).get(), isEmpty);
    await expectLater(
      db.customStatement(
        'INSERT INTO device_usage_buckets (bucket_start_utc, '
        'bucket_start_time_zone, bucket_start_utc_offset_minutes, '
        'missing_reason, screen_on_seconds, computed_at_utc, version) '
        "VALUES ('2026-11-30T08:00:00.000Z', 'Europe/Warsaw', 60, "
        "'no_consent', 10, '2026-11-30T09:00:00.000Z', 1)",
      ),
      throwsA(anything),
      reason: 'a missing bucket has no measurements',
    );
  });

  test('upgrading from version 5 keeps the queue and adds empty sync '
      'states', () async {
    final schema = await verifier.schemaAt(5);
    final old = v5.DatabaseAtV5(schema.newConnection());
    await old.customStatement('INSERT INTO local_settings (id) VALUES (1)');
    await old.customStatement(
      'INSERT INTO outbox_operations '
      '(id, kind, payload, created_at_utc, next_attempt_at_utc, attempts, '
      'status, last_error) '
      "VALUES ('op-1', 'check_in', '{}', '2026-11-28T09:00:00.000Z', "
      "'2026-11-28T09:30:00.000Z', 2, 'pending', 'network')",
    );
    await old.close();

    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, latest);

    final operation = await db.select(db.outboxOperations).getSingle();
    expect(operation.attempts, 2);
    expect(operation.lastError, 'network');
    expect(await db.select(db.syncCategoryStates).get(), isEmpty);
  });
}
