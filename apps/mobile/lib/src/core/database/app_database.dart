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
    HealthRecords,
    HealthSyncStates,
    DeviceUsageBuckets,
    DeviceUsageStates,
    SyncCategoryStates,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  /// Version 2: check-ins and reminder settings (decision 0016). Version 3:
  /// lifestyle events (decision 0017). Version 4: Health Connect import,
  /// manual sleep and consent withdrawals that delete data (decision 0018).
  /// Version 5: device usage buckets and progress (decision 0019).
  /// Version 6: upload progress per data category and the `dead_letter`
  /// queue status, which needs no schema change (decision 0021).
  /// Every version's schema is kept in
  /// `drift_schemas/` and migrations are tested.
  @override
  int get schemaVersion => 6;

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
      if (from < 4) {
        await m.createTable(healthRecords);
        await m.createIndex(healthRecordsKindStart);
        await m.createTable(healthSyncStates);
        await m.addColumn(
          consentDecisions,
          consentDecisions.deleteCollectedData,
        );
        // Widens the type check to sleep; a version 3 table has no
        // sleep rows, so every row is copied as it is.
        if (from == 3) await m.alterTable(TableMigration(lifeEvents));
      }
      if (from < 5) {
        await m.createTable(deviceUsageBuckets);
        await m.createTable(deviceUsageStates);
      }
      if (from < 6) {
        await m.createTable(syncCategoryStates);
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
