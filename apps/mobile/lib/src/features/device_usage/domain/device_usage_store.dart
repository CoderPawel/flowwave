import 'device_usage_bucket.dart';

/// Device usage buckets and collection progress on this phone, the source of
/// truth before upload (decision 0019, rule 8).
abstract interface class DeviceUsageStore {
  /// Runs [action] in one database transaction.
  Future<T> transaction<T>(Future<T> Function() action);

  /// Buckets starting in [[from], [to]).
  Future<List<DeviceUsageBucket>> inRange(DateTime from, DateTime to);

  /// Stores [bucket] unless one with the same content exists. A changed
  /// bucket gets the next version and waits for upload again. Returns
  /// whether anything was written.
  Future<bool> upsert(DeviceUsageBucket bucket);

  /// Buckets waiting for upload, oldest first.
  Future<List<DeviceUsageBucket>> pendingUpload({int limit});

  Future<bool> hasPendingUpload();

  /// Records that the server has [version] of the bucket at [start].
  Future<void> markUploaded(DateTime start, int version);

  /// Records that the server refused [version] of the bucket for good.
  Future<void> markRejected(DateTime start, int version, String code);

  Future<DeviceUsageState> state();

  /// Saves progress. A `null` argument keeps the stored value, except
  /// [lastErrorCode], which is replaced.
  Future<void> saveState({
    DateTime? firstMeasuredAt,
    DateTime? processedUntil,
    DateTime? lastRunAt,
    DateTime? lastSuccessAt,
    required String? lastErrorCode,
  });

  Stream<DeviceUsageState> watchState();

  Stream<DeviceUsageSummary> watchSummary();

  /// Deletes every bucket and the progress.
  Future<void> deleteAll();
}
