import 'health_metric.dart';
import 'health_record.dart';

/// Imported Health Connect data and import progress on this phone, the
/// source of truth before upload (decision 0018, rule 8).
abstract interface class HealthStore {
  /// Runs [action] in one database transaction.
  Future<T> transaction<T>(Future<T> Function() action);

  Future<HealthRecord?> find(String key);

  /// Rows of [kind] that are not deleted and start in [[from], [to]).
  Future<List<HealthRecord>> inRange(String kind, DateTime from, DateTime to);

  /// Stores [record] unless a row with the same content exists. A changed
  /// row gets the next version and waits for upload again. Returns whether
  /// anything was written.
  Future<bool> upsert(HealthRecord record);

  /// Marks row [key] as deleted in Health Connect at [at]. Without sync the
  /// row is removed, because the server never had it. Returns whether
  /// anything changed.
  Future<bool> markDeleted(String key, DateTime at);

  /// Rows waiting for upload, oldest first.
  Future<List<HealthRecord>> pendingUpload({int limit});

  Future<bool> hasPendingUpload();

  /// Records that the server has [version] of row [key]. A deletion the
  /// server has is removed from the phone.
  Future<void> markUploaded(String key, int version);

  /// Records that the server refused [version] of row [key] for good.
  Future<void> markRejected(String key, int version, String code);

  Future<HealthSyncState> state(HealthMetric metric);

  /// The changes token of [metric]; never shown or logged.
  Future<String?> changesToken(HealthMetric metric);

  /// Saves progress of [metric]. A `null` argument keeps the stored value,
  /// except [lastErrorCode], which is replaced.
  Future<void> saveState(
    HealthMetric metric, {
    String? changesToken,
    DateTime? oldestImportedAt,
    DateTime? lastAttemptAt,
    DateTime? lastSuccessAt,
    required String? lastErrorCode,
    int? skippedCount,
  });

  /// Forgets the changes token of [metric], so the next import reads the
  /// window again.
  Future<void> clearChangesToken(HealthMetric metric);

  /// Forgets every token and import state, for disconnecting.
  Future<void> clearStates();

  Stream<List<HealthSyncState>> watchStates();

  Stream<List<HealthKindSummary>> watchSummaries();

  /// Deletes every imported row and import state.
  Future<void> deleteAll();
}
