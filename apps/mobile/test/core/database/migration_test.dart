import 'package:drift/drift.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flowwave_mobile/src/core/database/app_database.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../generated_migrations/schema.dart';
import '../../generated_migrations/schema_v1.dart' as v1;
import '../../generated_migrations/schema_v2.dart' as v2;

/// Every schema version is kept in `drift_schemas/`; the helpers in
/// `test/generated_migrations/` are generated from it
/// (`dart run drift_dev schema generate drift_schemas/ test/generated_migrations/`).
void main() {
  late SchemaVerifier verifier;

  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    verifier = SchemaVerifier(GeneratedHelper());
  });

  for (final (from, to) in [(1, 2), (1, 3), (2, 3)]) {
    test('upgrading from version $from gives the version $to schema', () async {
      final connection = await verifier.startAt(from);
      final db = AppDatabase(connection);
      addTearDown(db.close);
      await verifier.migrateAndValidate(db, to);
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
    await verifier.migrateAndValidate(db, 3);

    final settings = await db.select(db.localSettings).getSingle();
    expect(settings.languagePreference, 'pl');
    expect(settings.remindersEnabled, isFalse, reason: 'reminders start off');
    expect(settings.reminderTimes, isEmpty);
    expect(await db.select(db.outboxOperations).get(), hasLength(1));
    expect(await db.select(db.checkIns).get(), isEmpty);
  });

  test('upgrading to version 3 keeps check-ins and adds no events', () async {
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
    await verifier.migrateAndValidate(db, 3);

    expect(
      (await db.select(db.localSettings).getSingle()).remindersEnabled,
      isTrue,
    );
    expect(await db.select(db.checkIns).get(), hasLength(1));
    expect(await db.select(db.lifeEvents).get(), isEmpty);
  });
}
