import 'package:drift/drift.dart';

import '../database/app_database.dart';
import 'sync_category.dart';

/// Upload progress of one data category.
class SyncCategoryState {
  const SyncCategoryState({
    required this.category,
    this.lastAttemptAt,
    this.lastSuccessAt,
    this.lastErrorCode,
  });

  final SyncCategory category;
  final DateTime? lastAttemptAt;
  final DateTime? lastSuccessAt;

  /// Stable code of the last failure; `null` after a success.
  final String? lastErrorCode;
}

/// `sync_category_states` (decision 0021).
abstract interface class SyncStateRepository {
  Future<void> recordSuccess(SyncCategory category, DateTime at);

  Future<void> recordFailure(SyncCategory category, DateTime at, String code);

  Stream<List<SyncCategoryState>> watchAll();

  Future<void> deleteAll();
}

class DriftSyncStateRepository implements SyncStateRepository {
  DriftSyncStateRepository(this._db);

  final AppDatabase _db;

  $SyncCategoryStatesTable get _table => _db.syncCategoryStates;

  @override
  Future<void> recordSuccess(SyncCategory category, DateTime at) => _db
      .into(_table)
      .insertOnConflictUpdate(
        SyncCategoryStatesCompanion.insert(
          category: category.storedName,
          lastAttemptAtUtc: Value(at.toUtc()),
          lastSuccessAtUtc: Value(at.toUtc()),
          lastErrorCode: const Value(null),
        ),
      );

  @override
  Future<void> recordFailure(SyncCategory category, DateTime at, String code) =>
      _db.transaction(() async {
        final existing =
            await (_db.select(_table)
                  ..where((t) => t.category.equals(category.storedName)))
                .getSingleOrNull();
        await _db
            .into(_table)
            .insertOnConflictUpdate(
              SyncCategoryStatesCompanion.insert(
                category: category.storedName,
                lastAttemptAtUtc: Value(at.toUtc()),
                lastSuccessAtUtc: Value(existing?.lastSuccessAtUtc),
                lastErrorCode: Value(code),
              ),
            );
      });

  @override
  Stream<List<SyncCategoryState>> watchAll() => _db
      .select(_table)
      .watch()
      .map(
        (rows) => [
          for (final row in rows)
            if (SyncCategory.fromStored(row.category) case final category?)
              SyncCategoryState(
                category: category,
                lastAttemptAt: row.lastAttemptAtUtc?.toUtc(),
                lastSuccessAt: row.lastSuccessAtUtc?.toUtc(),
                lastErrorCode: row.lastErrorCode,
              ),
        ],
      );

  @override
  Future<void> deleteAll() => _db.delete(_table).go();
}
