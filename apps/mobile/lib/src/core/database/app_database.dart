import 'package:drift/drift.dart';

import 'tables.dart';

export 'tables.dart';

part 'app_database.g.dart';

/// The on-device source of truth (decision 0007). Opened encrypted by
/// `openEncryptedDatabase`; tests pass an in-memory executor.
@DriftDatabase(
  tables: [
    LocalSettings,
    ConsentDecisions,
    OutboxOperations,
    CheckIns,
    LifeEvents,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  /// Version 2: check-ins and reminder settings (decision 0016). Version 3:
  /// lifestyle events (decision 0017). Every version's schema is kept in
  /// `drift_schemas/` and migrations are tested.
  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await into(localSettings)
          .insert(const LocalSettingsCompanion(id: Value(1)));
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.createTable(checkIns);
        await m.addColumn(localSettings, localSettings.remindersEnabled);
        await m.addColumn(localSettings, localSettings.reminderTimes);
      }
      if (from < 3) {
        await m.createTable(lifeEvents);
        await m.createIndex(lifeEventsStartAt);
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  /// Deletes every row, for "delete data on this device". The single
  /// settings row is recreated with defaults.
  Future<void> deleteEverything() => transaction(() async {
    for (final table in allTables) {
      await delete(table).go();
    }
    await into(localSettings)
        .insert(const LocalSettingsCompanion(id: Value(1)));
  });
}
