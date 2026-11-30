import 'health_metric.dart';

/// Whether Health Connect can be used on this phone.
enum HealthConnectAvailability {
  available,

  /// Not installed (Android 13 and older) or not supported on this phone.
  notInstalled,

  /// Installed, but too old for FlowWave.
  updateRequired,
}

/// Optional Health Connect features, which depend on its version.
class HealthConnectFeatures {
  const HealthConnectFeatures({
    required this.backgroundRead,
    required this.historyRead,
  });

  /// Reading while the app is in the background (used from step 10).
  final bool backgroundRead;

  /// Reading data from before the first permission grant.
  final bool historyRead;
}

/// A failure of a Health Connect call, with a stable code and never a value
/// from a record: `unavailable`, `permission_denied`, `rate_limited`,
/// `invalid_argument`, `no_activity`, `request_in_progress` or `unknown`.
class HealthConnectException implements Exception {
  const HealthConnectException(this.code);

  final String code;

  @override
  String toString() => 'HealthConnectException($code)';
}

/// A record as the channel returns it: only the fields of decision 0018.
sealed class HealthConnectRecord {
  const HealthConnectRecord({
    required this.id,
    required this.origin,
    required this.lastModified,
  });

  /// Health Connect record ID. Never shown or logged.
  final String id;

  /// Package of the app that wrote it.
  final String origin;
  final DateTime lastModified;
}

/// A changed steps or heart rate record: only its time window, because the
/// values come from the aggregate API.
class HealthConnectIntervalRecord extends HealthConnectRecord {
  const HealthConnectIntervalRecord({
    required super.id,
    required super.origin,
    required super.lastModified,
    required this.metric,
    required this.start,
    required this.end,
  });

  final HealthMetric metric;
  final DateTime start;
  final DateTime end;
}

class HealthConnectRestingHeartRate extends HealthConnectRecord {
  const HealthConnectRestingHeartRate({
    required super.id,
    required super.origin,
    required super.lastModified,
    required this.time,
    required this.offsetSeconds,
    required this.bpm,
  });

  final DateTime time;

  /// `null` when the writing app did not record one.
  final int? offsetSeconds;
  final num bpm;
}

/// One sleep stage segment. [stage] uses Health Connect's numbers.
class HealthConnectSleepStage {
  const HealthConnectSleepStage({
    required this.start,
    required this.end,
    required this.stage,
  });

  final DateTime start;
  final DateTime end;
  final int stage;
}

class HealthConnectSleepSession extends HealthConnectRecord {
  const HealthConnectSleepSession({
    required super.id,
    required super.origin,
    required super.lastModified,
    required this.start,
    required this.end,
    required this.startOffsetSeconds,
    required this.endOffsetSeconds,
    required this.stages,
  });

  final DateTime start;
  final DateTime end;
  final int? startOffsetSeconds;
  final int? endOffsetSeconds;
  final List<HealthConnectSleepStage> stages;
}

class HealthConnectExerciseSession extends HealthConnectRecord {
  const HealthConnectExerciseSession({
    required super.id,
    required super.origin,
    required super.lastModified,
    required this.start,
    required this.end,
    required this.startOffsetSeconds,
    required this.endOffsetSeconds,
    required this.exerciseType,
  });

  final DateTime start;
  final DateTime end;
  final int? startOffsetSeconds;
  final int? endOffsetSeconds;

  /// Health Connect's exercise type number.
  final int exerciseType;
}

/// One change since a changes token: an inserted or updated record, or the
/// ID of a deleted one.
class HealthConnectChange {
  const HealthConnectChange.upsert(HealthConnectRecord this.record)
    : deletedId = null;

  const HealthConnectChange.deletion(String this.deletedId) : record = null;

  final HealthConnectRecord? record;
  final String? deletedId;
}

class HealthConnectChanges {
  const HealthConnectChanges({
    required this.changes,
    required this.nextToken,
    required this.hasMore,
    required this.tokenExpired,
  });

  final List<HealthConnectChange> changes;
  final String nextToken;
  final bool hasMore;

  /// The token was unused for too long; nothing was returned.
  final bool tokenExpired;
}

class HealthConnectPage {
  const HealthConnectPage({required this.records, this.nextPageToken});

  final List<HealthConnectRecord> records;
  final String? nextPageToken;
}

/// One aggregated bucket. Values are `null` when no app wrote data in it.
class HealthConnectBucket {
  const HealthConnectBucket({
    required this.start,
    required this.end,
    required this.offsetSeconds,
    required this.dataOrigins,
    this.count,
    this.minBpm,
    this.avgBpm,
    this.maxBpm,
    this.sampleCount,
  });

  final DateTime start;
  final DateTime end;
  final int offsetSeconds;
  final List<String> dataOrigins;
  final int? count;
  final num? minBpm;
  final num? avgBpm;
  final num? maxBpm;
  final int? sampleCount;
}

/// The Health Connect calls FlowWave makes, implemented by the Kotlin
/// channel `eu.flowwave/health_connect` and replaced by a fake in tests.
/// Read-only: nothing is ever written to Health Connect.
abstract interface class HealthConnectPlatform {
  Future<HealthConnectAvailability> availability();

  Future<HealthConnectFeatures> features();

  /// Opens Health Connect in the Play Store to install or update it.
  /// Returns whether a store could be opened.
  Future<bool> openInstallOrUpdate();

  /// Opens Health Connect's settings for FlowWave's permissions.
  Future<bool> openSettings();

  Future<Set<String>> grantedPermissions();

  /// Shows Health Connect's permission dialog and returns every permission
  /// granted afterwards.
  Future<Set<String>> requestPermissions(Set<String> permissions);

  Future<void> revokeAllPermissions();

  Future<String> changesToken(HealthMetric metric);

  Future<HealthConnectChanges> changes(String token);

  Future<HealthConnectPage> readRecords(
    HealthMetric metric, {
    required DateTime start,
    required DateTime end,
    String? pageToken,
  });

  /// Buckets of [bucket] length starting at [start]; only steps and heart
  /// rate.
  Future<List<HealthConnectBucket>> aggregate(
    HealthMetric metric, {
    required DateTime start,
    required DateTime end,
    required Duration bucket,
  });

  /// The action Health Connect opened FlowWave with, once:
  /// `show_permissions_rationale` or `null`.
  Future<String?> takeLaunchAction();

  /// Actions received while the app runs.
  Stream<String> get launchActions;
}
