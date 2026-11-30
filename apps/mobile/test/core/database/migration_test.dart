import 'package:drift/drift.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flowwave_mobile/src/core/database/app_database.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../generated_migrations/schema.dart';
import '../../generated_migrations/schema_v1.dart' as v1;

/// Every schema version is kept in `drift_schemas/`; the helpers in
/// `test/generated_migrations/` are generated from it
/// (`dart run drift_dev schema generate drift_schemas/ test/generated_migrations/`).
void main() {
  late SchemaVerifier verifier;

  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    verifier = SchemaVerifier(GeneratedHelper());
  });

  test('upgrading from version 1 gives the version 2 schema', () async {
    final connection = await verifier.startAt(1);
    final db = AppDatabase(connection);
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 2);
  });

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
    await verifier.migrateAndValidate(db, 2);

    final settings = await db.select(db.localSettings).getSingle();
    expect(settings.languagePreference, 'pl');
    expect(settings.remindersEnabled, isFalse, reason: 'reminders start off');
    expect(settings.reminderTimes, isEmpty);
    expect(await db.select(db.outboxOperations).get(), hasLength(1));
    expect(await db.select(db.checkIns).get(), isEmpty);
  });
}
