import 'device_usage_category.dart';
import 'usage_aggregation.dart';

/// One 30-minute bucket on this phone (decision 0019): either what was
/// measured or why nothing could be measured, never both (rules 11, 12).
class DeviceUsageBucket {
  const DeviceUsageBucket({
    required this.startUtc,
    required this.timeZone,
    required this.utcOffsetMinutes,
    required this.computedAt,
    this.measurement,
    this.missingReason,
    this.version = 1,
    this.syncedVersion,
    this.rejectedVersion,
    this.rejectedCode,
  }) : assert(
         (measurement == null) != (missingReason == null),
         'Either measured or missing',
       );

  /// :00 or :30 UTC.
  final DateTime startUtc;

  /// The phone's zone when the bucket was computed, and its offset at the
  /// bucket start (rule 9).
  final String timeZone;
  final int utcOffsetMinutes;

  /// When the phone computed the bucket; the server keeps the latest.
  final DateTime computedAt;

  final UsageMeasurement? measurement;

  /// `no_consent` or `source_unavailable`.
  final String? missingReason;

  final int version;
  final int? syncedVersion;
  final int? rejectedVersion;
  final String? rejectedCode;

  bool get isMissing => measurement == null;

  bool sameContent(DeviceUsageBucket other) =>
      other.startUtc.isAtSameMomentAs(startUtc) &&
      other.timeZone == timeZone &&
      other.utcOffsetMinutes == utcOffsetMinutes &&
      other.measurement == measurement &&
      other.missingReason == missingReason;

  DeviceUsageBucket copyWith({
    int? version,
    int? syncedVersion,
    int? rejectedVersion,
    String? rejectedCode,
  }) => DeviceUsageBucket(
    startUtc: startUtc,
    timeZone: timeZone,
    utcOffsetMinutes: utcOffsetMinutes,
    computedAt: computedAt,
    measurement: measurement,
    missingReason: missingReason,
    version: version ?? this.version,
    syncedVersion: syncedVersion ?? this.syncedVersion,
    rejectedVersion: rejectedVersion ?? this.rejectedVersion,
    rejectedCode: rejectedCode ?? this.rejectedCode,
  );

  /// The bucket as `POST /v1/device-usage` expects it. Categories only;
  /// nothing names an app.
  Map<String, Object?> toUploadJson() {
    final base = <String, Object?>{
      'bucketStart': {
        'utc': _iso(startUtc),
        'timeZone': timeZone,
        'utcOffsetMinutes': utcOffsetMinutes,
      },
      'computedAt': _iso(computedAt),
    };
    final measured = measurement;
    if (measured == null) {
      return {...base, 'status': 'missing', 'reason': missingReason};
    }
    return {
      ...base,
      'status': 'present',
      'screenOnSeconds': measured.screenOnSeconds,
      'unlockCount': measured.unlockCount,
      'appSwitchCount': measured.appSwitchCount,
      'categorySeconds': {
        for (final category in DeviceUsageCategory.values)
          category.wireName: measured.secondsIn(category),
      },
    };
  }

  static String _iso(DateTime instant) => DateTime.fromMillisecondsSinceEpoch(
    instant.millisecondsSinceEpoch,
    isUtc: true,
  ).toIso8601String();
}

/// Collection progress on this phone.
class DeviceUsageState {
  const DeviceUsageState({
    this.firstMeasuredAt,
    this.processedUntil,
    this.lastRunAt,
    this.lastSuccessAt,
    this.lastErrorCode,
  });

  /// The first time usage access was granted while the consent was given.
  final DateTime? firstMeasuredAt;

  /// End of the last bucket written; the next run continues from here.
  final DateTime? processedUntil;

  final DateTime? lastRunAt;
  final DateTime? lastSuccessAt;

  /// Stable code of the last failure; `null` after a success.
  final String? lastErrorCode;
}

/// Totals for the status screen. Counts and durations only.
class DeviceUsageSummary {
  const DeviceUsageSummary({
    required this.measuredBuckets,
    required this.missingBuckets,
    required this.waitingForUpload,
    this.latestBucketStart,
  });

  final int measuredBuckets;
  final int missingBuckets;
  final int waitingForUpload;
  final DateTime? latestBucketStart;
}
