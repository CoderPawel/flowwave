import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../domain/device_usage_bucket.dart';
import '../domain/device_usage_category.dart';
import '../domain/device_usage_store.dart';
import '../domain/usage_aggregation.dart';

class DriftDeviceUsageStore implements DeviceUsageStore {
  DriftDeviceUsageStore(this._db);

  final AppDatabase _db;

  $DeviceUsageBucketsTable get _buckets => _db.deviceUsageBuckets;
  $DeviceUsageStatesTable get _states => _db.deviceUsageStates;

  @override
  Future<T> transaction<T>(Future<T> Function() action) =>
      _db.transaction(action);

  Future<DeviceUsageBucket?> _find(DateTime start) async {
    final row = await (_db.select(
      _buckets,
    )..where((t) => t.bucketStartUtc.equals(start.toUtc()))).getSingleOrNull();
    return row == null ? null : _toDomain(row);
  }

  @override
  Future<List<DeviceUsageBucket>> inRange(DateTime from, DateTime to) async {
    final rows =
        await (_db.select(_buckets)
              ..where(
                (t) =>
                    t.bucketStartUtc.isBiggerOrEqualValue(from.toUtc()) &
                    t.bucketStartUtc.isSmallerThanValue(to.toUtc()),
              )
              ..orderBy([(t) => OrderingTerm.asc(t.bucketStartUtc)]))
            .get();
    return rows.map(_toDomain).toList();
  }

  @override
  Future<bool> upsert(DeviceUsageBucket bucket) => _db.transaction(() async {
    final existing = await _find(bucket.startUtc);
    if (existing != null && existing.sameContent(bucket)) return false;
    await _db
        .into(_buckets)
        .insertOnConflictUpdate(
          _toRow(
            bucket,
            version: (existing?.version ?? 0) + 1,
            syncedVersion: existing?.syncedVersion,
          ),
        );
    return true;
  });

  Expression<bool> _waiting($DeviceUsageBucketsTable t) =>
      (t.syncedVersion.isNull() | t.syncedVersion.isSmallerThan(t.version)) &
      (t.rejectedVersion.isNull() |
          t.rejectedVersion.equalsExp(t.version).not());

  @override
  Future<List<DeviceUsageBucket>> pendingUpload({int limit = 200}) async {
    final rows =
        await (_db.select(_buckets)
              ..where(_waiting)
              ..orderBy([(t) => OrderingTerm.asc(t.bucketStartUtc)])
              ..limit(limit))
            .get();
    return rows.map(_toDomain).toList();
  }

  @override
  Future<bool> hasPendingUpload() async =>
      (await pendingUpload(limit: 1)).isNotEmpty;

  @override
  Future<void> markUploaded(DateTime start, int version) =>
      (_db.update(_buckets)..where(
            (t) =>
                t.bucketStartUtc.equals(start.toUtc()) &
                (t.syncedVersion.isNull() |
                    t.syncedVersion.isSmallerThanValue(version)),
          ))
          .write(DeviceUsageBucketsCompanion(syncedVersion: Value(version)));

  @override
  Future<void> markRejected(DateTime start, int version, String code) =>
      (_db.update(_buckets)..where(
            (t) =>
                t.bucketStartUtc.equals(start.toUtc()) &
                t.version.equals(version),
          ))
          .write(
            DeviceUsageBucketsCompanion(
              rejectedVersion: Value(version),
              rejectedCode: Value(code),
            ),
          );

  Future<DeviceUsageStateRow?> _stateRow() =>
      (_db.select(_states)..where((t) => t.id.equals(1))).getSingleOrNull();

  static DeviceUsageState _stateOf(DeviceUsageStateRow? row) =>
      DeviceUsageState(
        firstMeasuredAt: row?.firstMeasuredAtUtc,
        processedUntil: row?.processedUntilUtc,
        lastRunAt: row?.lastRunAtUtc,
        lastSuccessAt: row?.lastSuccessAtUtc,
        lastErrorCode: row?.lastErrorCode,
      );

  @override
  Future<DeviceUsageState> state() async => _stateOf(await _stateRow());

  @override
  Future<void> saveState({
    DateTime? firstMeasuredAt,
    DateTime? processedUntil,
    DateTime? lastRunAt,
    DateTime? lastSuccessAt,
    required String? lastErrorCode,
  }) => _db.transaction(() async {
    final existing = await _stateRow();
    await _db
        .into(_states)
        .insertOnConflictUpdate(
          DeviceUsageStatesCompanion(
            id: const Value(1),
            firstMeasuredAtUtc: Value(
              firstMeasuredAt?.toUtc() ?? existing?.firstMeasuredAtUtc,
            ),
            processedUntilUtc: Value(
              processedUntil?.toUtc() ?? existing?.processedUntilUtc,
            ),
            lastRunAtUtc: Value(lastRunAt?.toUtc() ?? existing?.lastRunAtUtc),
            lastSuccessAtUtc: Value(
              lastSuccessAt?.toUtc() ?? existing?.lastSuccessAtUtc,
            ),
            lastErrorCode: Value(lastErrorCode),
          ),
        );
  });

  @override
  Stream<DeviceUsageState> watchState() => (_db.select(
    _states,
  )..where((t) => t.id.equals(1))).watchSingleOrNull().map(_stateOf);

  @override
  Stream<DeviceUsageSummary> watchSummary() {
    final measured = _buckets.missingReason.isNull();
    final measuredCount = _buckets.bucketStartUtc.count(filter: measured);
    final missingCount = _buckets.bucketStartUtc.count(filter: measured.not());
    final waiting = _buckets.bucketStartUtc.count(filter: _waiting(_buckets));
    final latest = _buckets.bucketStartUtc.max(filter: measured);
    final query = _db.selectOnly(_buckets)
      ..addColumns([measuredCount, missingCount, waiting, latest]);
    return query.watchSingle().map(
      (row) => DeviceUsageSummary(
        measuredBuckets: row.read(measuredCount) ?? 0,
        missingBuckets: row.read(missingCount) ?? 0,
        waitingForUpload: row.read(waiting) ?? 0,
        latestBucketStart: row.read(latest)?.toUtc(),
      ),
    );
  }

  @override
  Future<void> deleteAll() => _db.transaction(() async {
    await _db.delete(_buckets).go();
    await _db.delete(_states).go();
  });

  static DeviceUsageBucket _toDomain(DeviceUsageBucketRow row) {
    final screen = row.screenOnSeconds;
    return DeviceUsageBucket(
      startUtc: row.bucketStartUtc.toUtc(),
      timeZone: row.bucketStartTimeZone,
      utcOffsetMinutes: row.bucketStartUtcOffsetMinutes,
      computedAt: row.computedAtUtc.toUtc(),
      missingReason: row.missingReason,
      measurement: screen == null || row.missingReason != null
          ? null
          : UsageMeasurement(
              screenOnSeconds: screen,
              unlockCount: row.unlockCount ?? 0,
              appSwitchCount: row.appSwitchCount ?? 0,
              categorySeconds: {
                for (final (category, seconds) in [
                  (DeviceUsageCategory.work, row.workSeconds),
                  (DeviceUsageCategory.communication, row.communicationSeconds),
                  (DeviceUsageCategory.social, row.socialSeconds),
                  (DeviceUsageCategory.video, row.videoSeconds),
                  (DeviceUsageCategory.games, row.gamesSeconds),
                  (DeviceUsageCategory.browser, row.browserSeconds),
                  (DeviceUsageCategory.productivity, row.productivitySeconds),
                  (DeviceUsageCategory.health, row.healthSeconds),
                  (DeviceUsageCategory.navigation, row.navigationSeconds),
                  (DeviceUsageCategory.other, row.otherSeconds),
                ])
                  if (seconds != null && seconds > 0) category: seconds,
              },
            ),
      version: row.version,
      syncedVersion: row.syncedVersion,
      rejectedVersion: row.rejectedVersion,
      rejectedCode: row.rejectedCode,
    );
  }

  static DeviceUsageBucketsCompanion _toRow(
    DeviceUsageBucket bucket, {
    required int version,
    required int? syncedVersion,
  }) {
    final m = bucket.measurement;
    Value<int?> seconds(DeviceUsageCategory category) =>
        Value(m?.secondsIn(category));
    return DeviceUsageBucketsCompanion(
      bucketStartUtc: Value(bucket.startUtc.toUtc()),
      bucketStartTimeZone: Value(bucket.timeZone),
      bucketStartUtcOffsetMinutes: Value(bucket.utcOffsetMinutes),
      missingReason: Value(m == null ? bucket.missingReason : null),
      screenOnSeconds: Value(m?.screenOnSeconds),
      unlockCount: Value(m?.unlockCount),
      appSwitchCount: Value(m?.appSwitchCount),
      workSeconds: seconds(DeviceUsageCategory.work),
      communicationSeconds: seconds(DeviceUsageCategory.communication),
      socialSeconds: seconds(DeviceUsageCategory.social),
      videoSeconds: seconds(DeviceUsageCategory.video),
      gamesSeconds: seconds(DeviceUsageCategory.games),
      browserSeconds: seconds(DeviceUsageCategory.browser),
      productivitySeconds: seconds(DeviceUsageCategory.productivity),
      healthSeconds: seconds(DeviceUsageCategory.health),
      navigationSeconds: seconds(DeviceUsageCategory.navigation),
      otherSeconds: seconds(DeviceUsageCategory.other),
      computedAtUtc: Value(bucket.computedAt.toUtc()),
      version: Value(version),
      syncedVersion: Value(syncedVersion),
      rejectedVersion: const Value(null),
      rejectedCode: const Value(null),
    );
  }
}
