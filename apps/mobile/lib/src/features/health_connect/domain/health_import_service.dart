import 'dart:async';

import '../../../core/ids.dart';
import '../../../core/time/zoned_clock.dart';
import '../../../core/time/zoned_timestamp.dart';
import '../../consent/domain/consent_catalog.dart';
import '../../consent/domain/consent_decision.dart';
import '../../consent/domain/consent_repository.dart';
import '../../consent/domain/consent_status.dart';
import 'health_connect_platform.dart';
import 'health_import_rules.dart';
import 'health_metric.dart';
import 'health_record.dart';
import 'health_store.dart';

/// Queues the upload of waiting rows while sync is on.
abstract interface class HealthUploadQueue {
  Future<void> schedule();
}

/// What one import did, per data type. Counts only, never values.
class HealthImportReport {
  const HealthImportReport({
    required this.availability,
    this.read = const {},
    this.changed = 0,
    this.skipped = 0,
    this.errors = const {},
    this.revoked = const {},
  });

  final HealthConnectAvailability availability;

  /// Types that were read (consent and permission present).
  final Set<HealthMetric> read;

  /// Rows written or marked deleted.
  final int changed;

  /// Values outside the allowed ranges, skipped.
  final int skipped;

  /// Error code per type that failed.
  final Map<HealthMetric, String> errors;

  /// Types whose permission was switched off in Health Connect, so their
  /// consent scope was withdrawn by this import.
  final Set<HealthMetric> revoked;
}

/// Whether FlowWave may read each type: its consent scope and its Health
/// Connect permission.
class HealthAccess {
  const HealthAccess({
    required this.consentStatus,
    required this.consentedScopes,
    required this.grantedPermissions,
  });

  final ConsentStatus consentStatus;

  /// Active scopes; empty unless the consent is granted.
  final Set<String> consentedScopes;
  final Set<String> grantedPermissions;

  bool consented(HealthMetric metric) =>
      consentedScopes.contains(metric.consentScope);

  bool permitted(HealthMetric metric) =>
      grantedPermissions.contains(metric.permission);

  bool canRead(HealthMetric metric) => consented(metric) && permitted(metric);

  bool get historyGranted =>
      grantedPermissions.contains(healthHistoryPermission);
}

class _Counts {
  int changed = 0;
  int skipped = 0;
}

/// Reads Health Connect into the phone's database (decision 0018): the
/// first import reads a window after taking a changes token; later imports
/// read the changes; steps and heart rate are aggregated per bucket. Every
/// read checks the consent scope and the permission first. Missing data is
/// never written as zero, and values outside the allowed ranges are skipped.
class HealthImportService {
  HealthImportService({
    required this._platform,
    required this._store,
    required this._consent,
    required this._clock,
    required this._uploads,
  });

  final HealthConnectPlatform _platform;
  final HealthStore _store;
  final ConsentRepository _consent;
  final ZonedClock _clock;
  final HealthUploadQueue _uploads;

  Future<HealthImportReport>? _running;

  /// The consent and permission state, without reading data.
  Future<HealthAccess> access() async {
    final granted =
        await _platform.availability() == HealthConnectAvailability.available
        ? await _platform.grantedPermissions()
        : const <String>{};
    return _accessWith(granted);
  }

  Future<HealthAccess> _accessWith(Set<String> granted) async {
    final state = consentState(
      await _consent.log(),
      ConsentType.healthData,
      sourceId: healthConnectSourceId,
    );
    return HealthAccess(
      consentStatus: state.status,
      consentedScopes: state.scopes.toSet(),
      grantedPermissions: granted,
    );
  }

  /// Opens Health Connect's dialog for [metrics] and records consent for
  /// exactly the types allowed there, together with types already allowed.
  /// Allowing none records nothing. Then imports. Returns the access after.
  Future<HealthAccess> connect(Set<HealthMetric> metrics) async {
    final granted = await _platform.requestPermissions({
      for (final metric in metrics) metric.permission,
    });
    final before = await _accessWith(granted);
    final scopes = {
      for (final metric in HealthMetric.values)
        if (granted.contains(metric.permission) &&
            (metrics.contains(metric) || before.consented(metric)))
          metric.consentScope,
    };
    final unchanged =
        before.consentStatus == ConsentStatus.granted &&
        before.consentedScopes.length == scopes.length &&
        before.consentedScopes.containsAll(scopes);
    if (scopes.isNotEmpty && !unchanged) {
      await _consent.record(
        ConsentDecision.create(
          id: newUuid(),
          type: ConsentType.healthData,
          sourceId: healthConnectSourceId,
          state: ConsentState.granted,
          scopes: scopes,
          decidedAt: await _clock.now(),
        ),
      );
    }
    if (scopes.isNotEmpty) await importNow();
    return _accessWith(granted);
  }

  /// Asks for the history permission and, when granted, imports up to
  /// [healthHistoryWindow] back. Returns whether it was granted.
  Future<bool> importHistory() async {
    final granted = await _platform.requestPermissions({
      healthHistoryPermission,
    });
    if (!granted.contains(healthHistoryPermission)) return false;
    await importNow(history: true);
    return true;
  }

  /// Withdraws the consent, asks Health Connect to revoke FlowWave's
  /// permissions and forgets the import state. With [deleteData] the
  /// imported rows are deleted here and, through the withdrawal, on the
  /// server.
  Future<void> disconnect({required bool deleteData}) async {
    final access = await _accessWith(const {});
    if (access.consentStatus != ConsentStatus.revoked &&
        access.consentStatus != ConsentStatus.notAsked) {
      await _consent.record(
        ConsentDecision.create(
          id: newUuid(),
          type: ConsentType.healthData,
          sourceId: healthConnectSourceId,
          state: ConsentState.revoked,
          decidedAt: await _clock.now(),
          deleteCollectedData: deleteData,
        ),
      );
    }
    try {
      await _platform.revokeAllPermissions();
    } on HealthConnectException {
      // Health Connect is unavailable; without consent nothing is read.
    }
    if (deleteData) {
      await _store.deleteAll();
    } else {
      await _store.clearStates();
    }
  }

  /// Imports what changed. Concurrent calls share the run in progress.
  /// [readEverythingAgain] forgets the tokens and repeats the first import;
  /// [history] also reads back to [healthHistoryWindow].
  Future<HealthImportReport> importNow({
    bool readEverythingAgain = false,
    bool history = false,
  }) => _running ??= _run(
    readEverythingAgain: readEverythingAgain,
    history: history,
  ).whenComplete(() => _running = null);

  Future<HealthImportReport> _run({
    required bool readEverythingAgain,
    required bool history,
  }) async {
    final availability = await _platform.availability();
    if (availability != HealthConnectAvailability.available) {
      return HealthImportReport(availability: availability);
    }
    final granted = await _platform.grantedPermissions();
    final revoked = await _mirrorRevocations(granted);
    final access = await _accessWith(granted);
    final now = _clock.nowUtc();
    final zone = await _clock.timeZone();
    final offset = (await _clock.now()).utcOffsetMinutes;
    final read = <HealthMetric>{};
    final errors = <HealthMetric, String>{};
    var changed = 0;
    var skipped = 0;
    for (final metric in HealthMetric.values) {
      if (!access.canRead(metric)) continue;
      read.add(metric);
      final counts = _Counts();
      final reader = _MetricReader(
        metric: metric,
        platform: _platform,
        store: _store,
        now: now,
        phoneZone: zone,
        phoneOffsetMinutes: offset,
        counts: counts,
      );
      try {
        final state = await _store.state(metric);
        final token = await _store.changesToken(metric);
        final historyStart = now.subtract(healthHistoryWindow);
        String nextToken;
        DateTime? oldest = state.oldestImportedAt;
        if (token == null || readEverythingAgain) {
          final from = history
              ? historyStart
              : now.subtract(healthFirstImportWindow);
          nextToken = await _platform.changesToken(metric);
          await reader.readWindow(from, now);
          oldest = oldest == null || from.isBefore(oldest) ? from : oldest;
        } else {
          nextToken = await reader.readChanges(
            token,
            oldestImported: oldest ?? now.subtract(healthFirstImportWindow),
            lastSuccess: state.lastSuccessAt,
          );
          if (history && (oldest == null || historyStart.isBefore(oldest))) {
            await reader.readWindow(historyStart, oldest ?? now);
            oldest = historyStart;
          }
        }
        await _store.saveState(
          metric,
          changesToken: nextToken,
          oldestImportedAt: oldest,
          lastAttemptAt: now,
          lastSuccessAt: now,
          lastErrorCode: null,
          skippedCount: counts.skipped,
        );
      } on HealthConnectException catch (error) {
        errors[metric] = error.code;
        await _store.saveState(
          metric,
          lastAttemptAt: now,
          lastErrorCode: error.code,
          skippedCount: counts.skipped,
        );
      }
      changed += counts.changed;
      skipped += counts.skipped;
    }
    if (await _store.hasPendingUpload()) await _uploads.schedule();
    return HealthImportReport(
      availability: availability,
      read: read,
      changed: changed,
      skipped: skipped,
      errors: errors,
      revoked: revoked,
    );
  }

  /// A type allowed in FlowWave but switched off in Health Connect gets a
  /// new consent decision without its scope, or a withdrawal when none is
  /// left, and its token is forgotten. Imported rows stay.
  Future<Set<HealthMetric>> _mirrorRevocations(Set<String> granted) async {
    final access = await _accessWith(granted);
    if (access.consentStatus != ConsentStatus.granted) return const {};
    final revoked = {
      for (final metric in HealthMetric.values)
        if (access.consented(metric) && !access.permitted(metric)) metric,
    };
    if (revoked.isEmpty) return revoked;
    final remaining = access.consentedScopes.difference({
      for (final metric in revoked) metric.consentScope,
    });
    await _consent.record(
      ConsentDecision.create(
        id: newUuid(),
        type: ConsentType.healthData,
        sourceId: healthConnectSourceId,
        state: remaining.isEmpty ? ConsentState.revoked : ConsentState.granted,
        scopes: remaining,
        decidedAt: await _clock.now(),
      ),
    );
    for (final metric in revoked) {
      await _store.clearChangesToken(metric);
    }
    return revoked;
  }
}

/// Reads one data type in one import run.
class _MetricReader {
  _MetricReader({
    required this.metric,
    required this.platform,
    required this.store,
    required this.now,
    required this.phoneZone,
    required this.phoneOffsetMinutes,
    required this.counts,
  });

  final HealthMetric metric;
  final HealthConnectPlatform platform;
  final HealthStore store;
  final DateTime now;
  final String phoneZone;
  final int phoneOffsetMinutes;
  final _Counts counts;

  Duration get _bucket =>
      Duration(minutes: HealthImportLimits.bucketMinutes[metric.recordKind]!);

  /// Reads [[from], [to]): buckets are aggregated again; records are stored,
  /// and stored records of the window that Health Connect no longer has are
  /// marked deleted.
  Future<void> readWindow(DateTime from, DateTime to) async {
    if (metric.isAggregated) {
      await _refreshBuckets(from, to);
      return;
    }
    final seen = <String>{};
    String? pageToken;
    do {
      final page = await platform.readRecords(
        metric,
        start: from,
        end: to,
        pageToken: pageToken,
      );
      await store.transaction(() async {
        for (final record in page.records) {
          final built = _recordOf(record);
          if (built == null) continue;
          seen.add(built.key);
          if (await store.upsert(built)) counts.changed += 1;
        }
      });
      pageToken = page.nextPageToken;
    } while (pageToken != null);
    await store.transaction(() async {
      for (final stored in await store.inRange(metric.recordKind, from, to)) {
        if (!seen.contains(stored.key) &&
            await store.markDeleted(stored.key, now)) {
          counts.changed += 1;
        }
      }
    });
  }

  /// Applies the changes since [token] and returns the next token. An
  /// expired token is replaced and the recent window read again.
  Future<String> readChanges(
    String token, {
    required DateTime oldestImported,
    required DateTime? lastSuccess,
  }) async {
    var current = token;
    final windows = <(DateTime, DateTime)>[];
    var refreshAll = false;
    while (true) {
      final result = await platform.changes(current);
      if (result.tokenExpired) {
        final fresh = await platform.changesToken(metric);
        final earliest = now.subtract(healthFirstImportWindow);
        final overlap = lastSuccess?.subtract(healthTokenExpiredOverlap);
        await readWindow(
          overlap == null || overlap.isBefore(earliest) ? earliest : overlap,
          now,
        );
        return fresh;
      }
      await store.transaction(() async {
        for (final change in result.changes) {
          final record = change.record;
          if (record is HealthConnectIntervalRecord) {
            windows.add((record.start, record.end));
          } else if (record != null) {
            final built = _recordOf(record);
            if (built != null && await store.upsert(built)) counts.changed += 1;
          } else if (metric.isAggregated) {
            // A deleted record has no time: aggregate the whole window.
            refreshAll = true;
          } else if (await store.markDeleted(
            HealthRecord.recordKey(metric.recordKind, change.deletedId!),
            now,
          )) {
            counts.changed += 1;
          }
        }
      });
      current = result.nextToken;
      if (!result.hasMore) break;
    }
    if (refreshAll) {
      await _refreshBuckets(oldestImported, now);
    } else {
      for (final (start, end) in _merge(windows)) {
        await _refreshBuckets(start, end);
      }
    }
    return current;
  }

  DateTime _floor(DateTime at) {
    final size = _bucket.inMilliseconds;
    return DateTime.fromMillisecondsSinceEpoch(
      at.millisecondsSinceEpoch ~/ size * size,
      isUtc: true,
    );
  }

  DateTime _ceil(DateTime at) {
    final floor = _floor(at);
    return floor.isAtSameMomentAs(at) ? floor : floor.add(_bucket);
  }

  /// Merges overlapping bucket-aligned windows.
  List<(DateTime, DateTime)> _merge(List<(DateTime, DateTime)> windows) {
    final aligned = [
      for (final (start, end) in windows)
        (_floor(start), _ceil(end.isAfter(start) ? end : start.add(_bucket))),
    ]..sort((a, b) => a.$1.compareTo(b.$1));
    final merged = <(DateTime, DateTime)>[];
    for (final window in aligned) {
      if (merged.isNotEmpty && !window.$1.isAfter(merged.last.$2)) {
        final last = merged.removeLast();
        merged.add((last.$1, window.$2.isAfter(last.$2) ? window.$2 : last.$2));
      } else {
        merged.add(window);
      }
    }
    return merged;
  }

  /// Aggregates [[from], [to]) again, a day per call, and writes new,
  /// changed and emptied buckets.
  Future<void> _refreshBuckets(DateTime from, DateTime to) async {
    final start = _floor(from);
    final latest = _ceil(now);
    final end = _ceil(to).isAfter(latest) ? latest : _ceil(to);
    if (!end.isAfter(start)) return;
    final built = <String, HealthRecord>{};
    for (
      var chunk = start;
      chunk.isBefore(end);
      chunk = chunk.add(const Duration(days: 1))
    ) {
      final chunkEnd = chunk.add(const Duration(days: 1));
      final buckets = await platform.aggregate(
        metric,
        start: chunk,
        end: chunkEnd.isAfter(end) ? end : chunkEnd,
        bucket: _bucket,
      );
      for (final bucket in buckets) {
        final record = _bucketOf(bucket);
        if (record != null) built[record.key] = record;
      }
    }
    await store.transaction(() async {
      for (final record in built.values) {
        if (await store.upsert(record)) counts.changed += 1;
      }
      for (final stored in await store.inRange(metric.recordKind, start, end)) {
        if (!built.containsKey(stored.key) &&
            await store.markDeleted(stored.key, now)) {
          counts.changed += 1;
        }
      }
    });
  }

  ZonedTimestamp? _zoned(DateTime instant, int? offsetSeconds) =>
      zonedTimestampForOffset(
        instant,
        offsetSeconds,
        phoneZone: phoneZone,
        phoneOffsetMinutes: phoneOffsetMinutes,
      );

  /// Runs the upload rules on [record]; an invalid one is counted and
  /// skipped instead of queued.
  HealthRecord? _checked(HealthRecord record) {
    try {
      validateHealthImportRecord(record.toUploadJson(), {
        record.sourceKey,
      }, now);
      return record;
    } on HealthRecordViolation {
      counts.skipped += 1;
      return null;
    }
  }

  HealthRecord? _bucketOf(HealthConnectBucket bucket) {
    final origins = {
      for (final origin in bucket.dataOrigins)
        if (isAndroidPackage(origin)) origin,
    }.toList()..sort();
    final hasData = switch (metric) {
      HealthMetric.steps => bucket.count != null,
      _ => (bucket.sampleCount ?? 0) > 0 && bucket.minBpm != null,
    };
    if (!hasData) return null;
    final start = _zoned(bucket.start, bucket.offsetSeconds);
    final end = _zoned(bucket.start.add(_bucket), bucket.offsetSeconds);
    if (start == null || end == null || origins.isEmpty) {
      counts.skipped += 1;
      return null;
    }
    return _checked(
      HealthRecord(
        key: HealthRecord.bucketKey(metric.recordKind, bucket.start),
        kind: metric.recordKind,
        sourceKey: healthConnectAggregateSourceKey,
        sourceUpdatedAt: now,
        start: start,
        end: end,
        stepCount: bucket.count,
        minBpm: bucket.minBpm,
        avgBpm: bucket.avgBpm,
        maxBpm: bucket.maxBpm,
        sampleCount: bucket.sampleCount,
        dataOrigins: origins.take(HealthImportLimits.maxDataOrigins).toList(),
      ),
    );
  }

  HealthRecord? _recordOf(HealthConnectRecord record) {
    if (!isAndroidPackage(record.origin)) {
      counts.skipped += 1;
      return null;
    }
    final sourceKey = '$healthConnectSourceKeyPrefix${record.origin}';
    final key = HealthRecord.recordKey(metric.recordKind, record.id);
    switch (record) {
      case HealthConnectRestingHeartRate():
        final at = _zoned(record.time, record.offsetSeconds);
        if (at == null) break;
        return _checked(
          HealthRecord(
            key: key,
            kind: metric.recordKind,
            sourceKey: sourceKey,
            sourceRecordId: record.id,
            sourceUpdatedAt: record.lastModified,
            start: at,
            end: at,
            bpm: record.bpm,
          ),
        );
      case HealthConnectSleepSession():
        final start = _zoned(record.start, record.startOffsetSeconds);
        final end = _zoned(record.end, record.endOffsetSeconds);
        if (start == null || end == null) break;
        final stages = sleepStageMinutes(record.start, record.end, [
          for (final stage in record.stages)
            (start: stage.start, end: stage.end, stage: stage.stage),
        ]);
        return _checked(
          HealthRecord(
            key: key,
            kind: metric.recordKind,
            sourceKey: sourceKey,
            sourceRecordId: record.id,
            sourceUpdatedAt: record.lastModified,
            start: start,
            end: end,
            deepMinutes: stages?.deep,
            lightMinutes: stages?.light,
            remMinutes: stages?.rem,
            awakeMinutes: stages?.awake,
            stagesMissingReason: stages == null ? 'source_unavailable' : null,
          ),
        );
      case HealthConnectExerciseSession():
        final start = _zoned(record.start, record.startOffsetSeconds);
        final end = _zoned(record.end, record.endOffsetSeconds);
        if (start == null || end == null) break;
        return _checked(
          HealthRecord(
            key: key,
            kind: metric.recordKind,
            sourceKey: sourceKey,
            sourceRecordId: record.id,
            sourceUpdatedAt: record.lastModified,
            start: start,
            end: end,
            activityType: activityTypeOf(record.exerciseType),
          ),
        );
      case HealthConnectIntervalRecord():
        return null;
    }
    counts.skipped += 1;
    return null;
  }
}
