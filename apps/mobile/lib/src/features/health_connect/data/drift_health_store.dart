import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/time/zone_rules.dart';
import '../../../core/time/zoned_timestamp.dart';
import '../domain/health_metric.dart';
import '../domain/health_record.dart';
import '../domain/health_store.dart';

class DriftHealthStore implements HealthStore {
  DriftHealthStore({required this._db, required this._isSyncEnabled});

  final AppDatabase _db;
  final bool Function() _isSyncEnabled;

  $HealthRecordsTable get _records => _db.healthRecords;
  $HealthSyncStatesTable get _states => _db.healthSyncStates;

  @override
  Future<T> transaction<T>(Future<T> Function() action) =>
      _db.transaction(action);

  @override
  Future<HealthRecord?> find(String key) async {
    final row = await (_db.select(
      _records,
    )..where((t) => t.key.equals(key))).getSingleOrNull();
    return row == null ? null : _toDomain(row);
  }

  @override
  Future<List<HealthRecord>> inRange(
    String kind,
    DateTime from,
    DateTime to,
  ) async {
    final rows =
        await (_db.select(_records)..where(
              (t) =>
                  t.kind.equals(kind) &
                  t.deleted.equals(false) &
                  t.startAtUtc.isBiggerOrEqualValue(from.toUtc()) &
                  t.startAtUtc.isSmallerThanValue(to.toUtc()),
            ))
            .get();
    return rows.map(_toDomain).toList();
  }

  @override
  Future<bool> upsert(HealthRecord record) => _db.transaction(() async {
    final existing = await find(record.key);
    if (existing != null && existing.sameContent(record)) return false;
    await _db
        .into(_records)
        .insertOnConflictUpdate(
          _toRow(
            record.copyWith(
              version: (existing?.version ?? 0) + 1,
              syncedVersion: existing?.syncedVersion,
            ),
          ),
        );
    return true;
  });

  @override
  Future<bool> markDeleted(String key, DateTime at) =>
      _db.transaction(() async {
        final existing = await find(key);
        if (existing == null || existing.deleted) return false;
        if (!_isSyncEnabled()) {
          await (_db.delete(_records)..where((t) => t.key.equals(key))).go();
          return true;
        }
        await _db
            .into(_records)
            .insertOnConflictUpdate(
              _toRow(
                existing.copyWith(
                  deleted: true,
                  sourceUpdatedAt: at.isAfter(existing.sourceUpdatedAt)
                      ? at
                      : existing.sourceUpdatedAt.add(
                          const Duration(milliseconds: 1),
                        ),
                  version: existing.version + 1,
                ),
              ),
            );
        return true;
      });

  Expression<bool> _waiting($HealthRecordsTable t) =>
      (t.syncedVersion.isNull() | t.syncedVersion.isSmallerThan(t.version)) &
      (t.rejectedVersion.isNull() |
          t.rejectedVersion.equalsExp(t.version).not());

  @override
  Future<List<HealthRecord>> pendingUpload({int limit = 200}) async {
    final rows =
        await (_db.select(_records)
              ..where(_waiting)
              ..orderBy([
                (t) => OrderingTerm.asc(t.startAtUtc),
                (t) => OrderingTerm.asc(t.key),
              ])
              ..limit(limit))
            .get();
    return rows.map(_toDomain).toList();
  }

  @override
  Future<bool> hasPendingUpload() async =>
      (await pendingUpload(limit: 1)).isNotEmpty;

  @override
  Future<void> markUploaded(String key, int version) =>
      _db.transaction(() async {
        await (_db.update(_records)..where(
              (t) =>
                  t.key.equals(key) &
                  (t.syncedVersion.isNull() |
                      t.syncedVersion.isSmallerThanValue(version)),
            ))
            .write(HealthRecordsCompanion(syncedVersion: Value(version)));
        await (_db.delete(_records)..where(
              (t) =>
                  t.key.equals(key) &
                  t.deleted.equals(true) &
                  t.syncedVersion.isBiggerOrEqual(t.version),
            ))
            .go();
      });

  @override
  Future<void> markRejected(String key, int version, String code) =>
      (_db.update(
        _records,
      )..where((t) => t.key.equals(key) & t.version.equals(version))).write(
        HealthRecordsCompanion(
          rejectedVersion: Value(version),
          rejectedCode: Value(code),
        ),
      );

  Future<HealthSyncStateRow?> _stateRow(HealthMetric metric) => (_db.select(
    _states,
  )..where((t) => t.metric.equals(metric.channelType))).getSingleOrNull();

  @override
  Future<HealthSyncState> state(HealthMetric metric) async {
    final row = await _stateRow(metric);
    return row == null
        ? HealthSyncState(metric: metric.channelType)
        : _stateOf(row);
  }

  @override
  Future<String?> changesToken(HealthMetric metric) async =>
      (await _stateRow(metric))?.changesToken;

  @override
  Future<void> saveState(
    HealthMetric metric, {
    String? changesToken,
    DateTime? oldestImportedAt,
    DateTime? lastAttemptAt,
    DateTime? lastSuccessAt,
    required String? lastErrorCode,
    int? skippedCount,
  }) => _db.transaction(() async {
    final existing = await _stateRow(metric);
    await _db
        .into(_states)
        .insertOnConflictUpdate(
          HealthSyncStatesCompanion(
            metric: Value(metric.channelType),
            changesToken: Value(changesToken ?? existing?.changesToken),
            oldestImportedAtUtc: Value(
              oldestImportedAt?.toUtc() ?? existing?.oldestImportedAtUtc,
            ),
            lastAttemptAtUtc: Value(
              lastAttemptAt?.toUtc() ?? existing?.lastAttemptAtUtc,
            ),
            lastSuccessAtUtc: Value(
              lastSuccessAt?.toUtc() ?? existing?.lastSuccessAtUtc,
            ),
            lastErrorCode: Value(lastErrorCode),
            skippedCount: Value(skippedCount ?? existing?.skippedCount ?? 0),
          ),
        );
  });

  @override
  Future<void> clearChangesToken(HealthMetric metric) =>
      (_db.update(_states)..where((t) => t.metric.equals(metric.channelType)))
          .write(const HealthSyncStatesCompanion(changesToken: Value(null)));

  @override
  Future<void> clearStates() => _db.delete(_states).go();

  @override
  Stream<List<HealthSyncState>> watchStates() =>
      _db.select(_states).watch().map((rows) => rows.map(_stateOf).toList());

  @override
  Stream<List<HealthKindSummary>> watchSummaries() {
    final query = _db.customSelect(
      'SELECT kind, '
      'SUM(CASE WHEN deleted = 0 THEN 1 ELSE 0 END) AS stored, '
      'SUM(CASE WHEN (synced_version IS NULL OR synced_version < version) '
      'AND (rejected_version IS NULL OR rejected_version <> version) '
      'THEN 1 ELSE 0 END) AS waiting, '
      'SUM(CASE WHEN rejected_version = version THEN 1 ELSE 0 END) '
      'AS rejected '
      'FROM health_records GROUP BY kind',
      readsFrom: {_records},
    );
    return query.watch().asyncMap((rows) async {
      final summaries = <HealthKindSummary>[];
      for (final row in rows) {
        final kind = row.read<String>('kind');
        final stored = row.read<int>('stored');
        final latest = stored == 0 ? null : await _latest(kind);
        summaries.add(
          HealthKindSummary(
            kind: kind,
            stored: stored,
            waiting: row.read<int>('waiting'),
            rejected: row.read<int>('rejected'),
            latestStart: latest?.start,
            latestSources: latest?.sources ?? const [],
          ),
        );
      }
      return summaries;
    });
  }

  /// The newest row of [kind] and the packages of its local day.
  Future<({ZonedTimestamp start, List<String> sources})?> _latest(
    String kind,
  ) async {
    final newest =
        await (_db.select(_records)
              ..where((t) => t.kind.equals(kind) & t.deleted.equals(false))
              ..orderBy([(t) => OrderingTerm.desc(t.startAtUtc)])
              ..limit(1))
            .getSingleOrNull();
    if (newest == null) return null;
    final start = _zoned(
      newest.startAtUtc,
      newest.startTimeZone,
      newest.startUtcOffsetMinutes,
    );
    final wall = wallClockOf(start);
    final dayStart = zonedTimestampFromWallClock(
      start.timeZone,
      DateTime.utc(wall.year, wall.month, wall.day),
      fallbackOffsetMinutes: start.utcOffsetMinutes,
    ).instant;
    final day = await inRange(
      kind,
      dayStart,
      dayStart.add(const Duration(days: 1)),
    );
    final sources = <String>{
      for (final record in day) ...[
        ...record.dataOrigins,
        ?record.providerPackage,
      ],
    }.toList()..sort();
    return (start: start, sources: sources);
  }

  @override
  Future<void> deleteAll() => _db.transaction(() async {
    await _db.delete(_records).go();
    await _db.delete(_states).go();
  });

  static HealthSyncState _stateOf(HealthSyncStateRow row) => HealthSyncState(
    metric: row.metric,
    hasChangesToken: row.changesToken != null,
    oldestImportedAt: row.oldestImportedAtUtc,
    lastAttemptAt: row.lastAttemptAtUtc,
    lastSuccessAt: row.lastSuccessAtUtc,
    lastErrorCode: row.lastErrorCode,
    skippedCount: row.skippedCount,
  );

  static ZonedTimestamp _zoned(DateTime utc, String zone, int offset) =>
      ZonedTimestamp.at(utc, timeZone: zone, utcOffsetMinutes: offset);

  static HealthRecordsCompanion _toRow(HealthRecord r) =>
      HealthRecordsCompanion(
        key: Value(r.key),
        kind: Value(r.kind),
        sourceKey: Value(r.sourceKey),
        sourceRecordId: Value(r.sourceRecordId),
        sourceUpdatedAtUtc: Value(r.sourceUpdatedAt.toUtc()),
        deleted: Value(r.deleted),
        startAtUtc: Value(r.start.instant),
        startTimeZone: Value(r.start.timeZone),
        startUtcOffsetMinutes: Value(r.start.utcOffsetMinutes),
        endAtUtc: Value(r.end.instant),
        endTimeZone: Value(r.end.timeZone),
        endUtcOffsetMinutes: Value(r.end.utcOffsetMinutes),
        stepCount: Value(r.stepCount),
        minBpm: Value(r.minBpm?.toDouble()),
        avgBpm: Value(r.avgBpm?.toDouble()),
        maxBpm: Value(r.maxBpm?.toDouble()),
        sampleCount: Value(r.sampleCount),
        bpm: Value(r.bpm?.toDouble()),
        dataOrigins: Value(r.dataOrigins),
        deepMinutes: Value(r.deepMinutes),
        lightMinutes: Value(r.lightMinutes),
        remMinutes: Value(r.remMinutes),
        awakeMinutes: Value(r.awakeMinutes),
        stagesMissingReason: Value(r.stagesMissingReason),
        activityType: Value(r.activityType),
        version: Value(r.version),
        syncedVersion: Value(r.syncedVersion),
        rejectedVersion: const Value(null),
        rejectedCode: const Value(null),
      );

  static num? _number(double? value) =>
      value == null || value != value.roundToDouble() ? value : value.toInt();

  static HealthRecord _toDomain(HealthRecordRow row) => HealthRecord(
    key: row.key,
    kind: row.kind,
    sourceKey: row.sourceKey,
    sourceRecordId: row.sourceRecordId,
    sourceUpdatedAt: row.sourceUpdatedAtUtc,
    deleted: row.deleted,
    start: _zoned(row.startAtUtc, row.startTimeZone, row.startUtcOffsetMinutes),
    end: _zoned(row.endAtUtc, row.endTimeZone, row.endUtcOffsetMinutes),
    stepCount: row.stepCount,
    minBpm: _number(row.minBpm),
    avgBpm: _number(row.avgBpm),
    maxBpm: _number(row.maxBpm),
    sampleCount: row.sampleCount,
    bpm: _number(row.bpm),
    dataOrigins: row.dataOrigins,
    deepMinutes: row.deepMinutes,
    lightMinutes: row.lightMinutes,
    remMinutes: row.remMinutes,
    awakeMinutes: row.awakeMinutes,
    stagesMissingReason: row.stagesMissingReason,
    activityType: row.activityType,
    version: row.version,
    syncedVersion: row.syncedVersion,
    rejectedVersion: row.rejectedVersion,
    rejectedCode: row.rejectedCode,
  );
}
