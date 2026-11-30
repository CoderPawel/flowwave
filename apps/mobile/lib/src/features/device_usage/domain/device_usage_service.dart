import '../../../core/ids.dart';
import '../../../core/time/zone_rules.dart';
import '../../../core/time/zoned_clock.dart';
import '../../consent/domain/consent_catalog.dart';
import '../../consent/domain/consent_decision.dart';
import '../../consent/domain/consent_repository.dart';
import '../../consent/domain/consent_status.dart';
import 'device_usage_bucket.dart';
import 'device_usage_category.dart';
import 'device_usage_rules.dart';
import 'device_usage_store.dart';
import 'usage_aggregation.dart';
import 'usage_stats_platform.dart';

/// Queues the upload of waiting buckets.
abstract interface class DeviceUsageUploadQueue {
  Future<void> schedule();
}

/// Events before the first bucket that are read to know which app and
/// screen state were active when it started.
const Duration usageReplayWindow = Duration(hours: 4);

/// Buckets already written that are computed again, for late events.
const Duration usageRecomputeWindow = Duration(hours: 1);

/// Android keeps usage events for a few days; older time that was never
/// processed is recorded as `source_unavailable`.
const Duration usageEventRetention = Duration(days: 3);

/// Collection when the app returns to the foreground runs at most this often.
const Duration usageResumeCollectInterval = Duration(minutes: 30);

enum DeviceUsageCollectOutcome {
  /// The device usage consent is not given: nothing was read or written.
  noConsent,

  /// Usage access is not granted: buckets were recorded as missing.
  noAccess,

  /// Buckets were measured.
  measured,

  /// No complete bucket since the last run.
  upToDate,

  /// Reading failed; see [DeviceUsageCollectReport.errorCode].
  failed,
}

/// What one collection did. Counts only.
class DeviceUsageCollectReport {
  const DeviceUsageCollectReport(
    this.outcome, {
    this.written = 0,
    this.errorCode,
  });

  final DeviceUsageCollectOutcome outcome;

  /// Buckets that were new or changed.
  final int written;

  final String? errorCode;
}

/// Whether collection may run, for the screen.
class DeviceUsageAccess {
  const DeviceUsageAccess({
    required this.consentStatus,
    required this.hasUsageAccess,
  });

  final ConsentStatus consentStatus;
  final bool hasUsageAccess;

  bool get consented => consentStatus == ConsentStatus.granted;

  /// The consent is given but Android's usage access is not.
  bool get missingPermission => consented && !hasUsageAccess;
}

/// Measures phone use per 30-minute bucket (decision 0019). Package names
/// exist only in memory during [collectNow]; only categories are stored.
class DeviceUsageService {
  DeviceUsageService({
    required this._platform,
    required this._store,
    required this._consent,
    required this._clock,
    required this._uploads,
  });

  final UsageStatsPlatform _platform;
  final DeviceUsageStore _store;
  final ConsentRepository _consent;
  final ZonedClock _clock;
  final DeviceUsageUploadQueue _uploads;
  Future<DeviceUsageCollectReport>? _running;

  Future<ConsentSubjectState> _consentState() async =>
      consentState(await _consent.log(), ConsentType.deviceUsage);

  Future<bool> _hasAccess() async {
    try {
      return await _platform.hasUsageAccess();
    } on UsageStatsException {
      return false;
    }
  }

  Future<DeviceUsageAccess> access() async => DeviceUsageAccess(
    consentStatus: (await _consentState()).status,
    hasUsageAccess: await _hasAccess(),
  );

  /// Records the consent, schedules the background job and opens Android's
  /// usage access settings. Returns whether the settings opened.
  Future<bool> allow() async {
    if (!(await _consentState()).isGranted) {
      await _consent.record(
        ConsentDecision.create(
          id: newUuid(),
          type: ConsentType.deviceUsage,
          state: ConsentState.granted,
          decidedAt: await _clock.now(),
        ),
      );
    }
    await _schedule(granted: true);
    return openSettings();
  }

  Future<bool> openSettings() async {
    try {
      return await _platform.openUsageAccessSettings();
    } on UsageStatsException {
      return false;
    }
  }

  /// Withdraws the consent, stops the background job and, with
  /// [deleteData], deletes the buckets here and, through the withdrawal, on
  /// the server. Usage access stays granted in Android until the user
  /// removes it there.
  Future<void> withdraw({required bool deleteData}) async {
    final status = (await _consentState()).status;
    if (status != ConsentStatus.revoked && status != ConsentStatus.notAsked) {
      await _consent.record(
        ConsentDecision.create(
          id: newUuid(),
          type: ConsentType.deviceUsage,
          state: ConsentState.revoked,
          decidedAt: await _clock.now(),
          deleteCollectedData: deleteData,
        ),
      );
    }
    await _schedule(granted: false);
    if (deleteData) await _store.deleteAll();
  }

  /// Keeps the background job equal to the consent.
  Future<void> applySchedule() async =>
      _schedule(granted: (await _consentState()).isGranted);

  Future<void> _schedule({required bool granted}) async {
    try {
      if (granted) {
        await _platform.scheduleBackgroundCollection();
      } else {
        await _platform.cancelBackgroundCollection();
      }
    } on UsageStatsException {
      // No usage channel on this platform: there is no job either.
    }
  }

  /// Computes the complete buckets since the last run. Concurrent calls
  /// share the run in progress.
  Future<DeviceUsageCollectReport> collectNow() =>
      _running ??= _collect().whenComplete(() => _running = null);

  Future<DeviceUsageCollectReport> _collect() async {
    final consent = await _consentState();
    if (!consent.isGranted) {
      return const DeviceUsageCollectReport(
        DeviceUsageCollectOutcome.noConsent,
      );
    }
    final now = _clock.nowUtc();
    final end = usageBucketFloor(now);
    // Only time after the consent is measured.
    final coverageStart = usageBucketCeil(consent.latest!.decidedAt.instant);
    final state = await _store.state();
    var processed = state.processedUntil;
    // Processed before a withdrawal: the new consent starts a new coverage.
    if (processed != null && processed.isBefore(coverageStart)) {
      processed = null;
    }
    final unprocessedFrom = processed ?? coverageStart;
    final retentionStart = usageBucketCeil(now.subtract(usageEventRetention));
    final zone = await _clock.timeZone();
    final hasAccess = await _hasAccess();

    final buckets = <DeviceUsageBucket>[];
    DeviceUsageBucket bucket(
      DateTime start, {
      UsageMeasurement? measurement,
      String? missingReason,
    }) {
      final offset = offsetMinutesAt(zone, start);
      return DeviceUsageBucket(
        startUtc: start,
        timeZone: offset == null ? 'UTC' : zone,
        utcOffsetMinutes: offset ?? 0,
        computedAt: now,
        measurement: measurement,
        missingReason: missingReason,
      );
    }

    DateTime latest(DateTime a, DateTime b) => a.isAfter(b) ? a : b;
    DateTime earliest(DateTime a, DateTime b) => a.isBefore(b) ? a : b;

    for (final start in usageBucketStarts(
      unprocessedFrom,
      earliest(retentionStart, end),
    )) {
      buckets.add(bucket(start, missingReason: deviceUsageUnavailableReason));
    }

    final measurable = latest(unprocessedFrom, retentionStart);
    if (!hasAccess) {
      for (final start in usageBucketStarts(measurable, end)) {
        buckets.add(bucket(start, missingReason: deviceUsageNoAccessReason));
      }
      final written = await _write(buckets);
      await _store.saveState(
        processedUntil: latest(unprocessedFrom, end),
        lastRunAt: now,
        lastErrorCode: null,
      );
      return DeviceUsageCollectReport(
        DeviceUsageCollectOutcome.noAccess,
        written: written,
      );
    }

    // Recompute the last hour for late events, and any bucket recorded as
    // missing for lack of access while Android still has its events.
    var measureFrom = processed == null
        ? measurable
        : latest(
            latest(processed.subtract(usageRecomputeWindow), coverageStart),
            retentionStart,
          );
    final earliestNoAccess = (await _store.inRange(
      latest(coverageStart, retentionStart),
      end,
    )).where((b) => b.missingReason == deviceUsageNoAccessReason).firstOrNull;
    if (earliestNoAccess != null) {
      measureFrom = earliest(measureFrom, earliestNoAccess.startUtc);
    }

    try {
      if (measureFrom.isBefore(end)) {
        final events = await _platform.queryEvents(
          measureFrom.subtract(usageReplayWindow),
          end,
        );
        final context = await _packageContext({
          for (final event in events) ?event.package,
        });
        final measured = aggregateUsage(
          events: events,
          from: measureFrom,
          to: end,
          categoryOf: (package) => categorizePackage(package, context),
        );
        for (final MapEntry(key: start, value: measurement)
            in measured.entries) {
          buckets.add(bucket(start, measurement: measurement));
        }
      }
    } on UsageStatsException catch (error) {
      final written = await _write(buckets);
      await _store.saveState(lastRunAt: now, lastErrorCode: error.code);
      return DeviceUsageCollectReport(
        DeviceUsageCollectOutcome.failed,
        written: written,
        errorCode: error.code,
      );
    }

    final written = await _write(buckets);
    await _store.saveState(
      firstMeasuredAt: state.firstMeasuredAt ?? now,
      processedUntil: latest(unprocessedFrom, end),
      lastRunAt: now,
      lastSuccessAt: now,
      lastErrorCode: null,
    );
    return DeviceUsageCollectReport(
      buckets.isEmpty
          ? DeviceUsageCollectOutcome.upToDate
          : DeviceUsageCollectOutcome.measured,
      written: written,
    );
  }

  Future<UsagePackageContext> _packageContext(Set<String> packages) async {
    if (packages.isEmpty) return const UsagePackageContext();
    final system = await _platform.systemPackages();
    final unknown = {
      for (final package in packages)
        if (!isCategorizedByTable(package) &&
            package != system.ownPackage &&
            !system.launchers.contains(package))
          package,
    };
    return UsagePackageContext(
      ownPackage: system.ownPackage,
      launcherPackages: system.launchers,
      declaredCategories: await _platform.declaredCategories(unknown),
    );
  }

  Future<int> _write(List<DeviceUsageBucket> buckets) async {
    if (buckets.isEmpty) return 0;
    var written = 0;
    await _store.transaction(() async {
      for (final bucket in buckets) {
        if (await _store.upsert(bucket)) written++;
      }
    });
    if (written > 0) await _uploads.schedule();
    return written;
  }
}
