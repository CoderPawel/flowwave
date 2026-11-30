import 'package:flutter/foundation.dart';

import '../../../core/time/zoned_timestamp.dart';
import 'health_import_rules.dart';

/// One imported row (decision 0018): an aggregated bucket or a Health
/// Connect record, with the values of its kind. Values a kind does not have
/// are `null`; a missing hour or night has no record at all.
class HealthRecord {
  const HealthRecord({
    required this.key,
    required this.kind,
    required this.sourceKey,
    required this.sourceUpdatedAt,
    required this.start,
    required this.end,
    this.sourceRecordId,
    this.deleted = false,
    this.stepCount,
    this.minBpm,
    this.avgBpm,
    this.maxBpm,
    this.sampleCount,
    this.bpm,
    this.dataOrigins = const [],
    this.deepMinutes,
    this.lightMinutes,
    this.remMinutes,
    this.awakeMinutes,
    this.stagesMissingReason,
    this.activityType,
    this.version = 1,
    this.syncedVersion,
    this.rejectedVersion,
    this.rejectedCode,
  });

  /// Idempotency key of the upload.
  final String key;
  final String kind;
  final String sourceKey;

  /// Health Connect record ID; `null` for buckets.
  final String? sourceRecordId;
  final DateTime sourceUpdatedAt;
  final bool deleted;
  final ZonedTimestamp start;

  /// Equal to [start] for resting heart rate.
  final ZonedTimestamp end;
  final int? stepCount;
  final num? minBpm;
  final num? avgBpm;
  final num? maxBpm;
  final int? sampleCount;
  final num? bpm;
  final List<String> dataOrigins;
  final int? deepMinutes;
  final int? lightMinutes;
  final int? remMinutes;
  final int? awakeMinutes;
  final String? stagesMissingReason;
  final String? activityType;
  final int version;
  final int? syncedVersion;
  final int? rejectedVersion;
  final String? rejectedCode;

  static String bucketKey(String kind, DateTime start) =>
      'hc:$kind:${start.toUtc().toIso8601String()}';

  static String recordKey(String kind, String recordId) => 'hc:$kind:$recordId';

  /// The package that wrote a record, or `null` for buckets.
  String? get providerPackage => sourceKey == healthConnectAggregateSourceKey
      ? null
      : sourceKey.substring(healthConnectSourceKeyPrefix.length);

  bool get isWaitingForUpload =>
      (syncedVersion == null || syncedVersion! < version) &&
      rejectedVersion != version;

  bool get isRejected => rejectedVersion == version;

  /// Whether [other] holds the same data, ignoring when it was read and its
  /// upload state.
  bool sameContent(HealthRecord other) =>
      kind == other.kind &&
      sourceKey == other.sourceKey &&
      sourceRecordId == other.sourceRecordId &&
      deleted == other.deleted &&
      start == other.start &&
      end == other.end &&
      stepCount == other.stepCount &&
      minBpm == other.minBpm &&
      avgBpm == other.avgBpm &&
      maxBpm == other.maxBpm &&
      sampleCount == other.sampleCount &&
      bpm == other.bpm &&
      listEquals(dataOrigins, other.dataOrigins) &&
      deepMinutes == other.deepMinutes &&
      lightMinutes == other.lightMinutes &&
      remMinutes == other.remMinutes &&
      awakeMinutes == other.awakeMinutes &&
      stagesMissingReason == other.stagesMissingReason &&
      activityType == other.activityType;

  HealthRecord copyWith({
    DateTime? sourceUpdatedAt,
    bool? deleted,
    int? version,
    int? syncedVersion,
  }) => HealthRecord(
    key: key,
    kind: kind,
    sourceKey: sourceKey,
    sourceRecordId: sourceRecordId,
    sourceUpdatedAt: sourceUpdatedAt ?? this.sourceUpdatedAt,
    deleted: deleted ?? this.deleted,
    start: start,
    end: end,
    stepCount: stepCount,
    minBpm: minBpm,
    avgBpm: avgBpm,
    maxBpm: maxBpm,
    sampleCount: sampleCount,
    bpm: bpm,
    dataOrigins: dataOrigins,
    deepMinutes: deepMinutes,
    lightMinutes: lightMinutes,
    remMinutes: remMinutes,
    awakeMinutes: awakeMinutes,
    stagesMissingReason: stagesMissingReason,
    activityType: activityType,
    version: version ?? this.version,
    syncedVersion: syncedVersion ?? this.syncedVersion,
  );

  /// One record of `POST /v1/health-imports`. A deletion carries only its
  /// identity.
  Map<String, Object?> toUploadJson() {
    final identity = <String, Object?>{
      'kind': kind,
      'sourceKey': sourceKey,
      'idempotencyKey': key,
      if (sourceRecordId != null) 'sourceRecordId': sourceRecordId,
      'sourceUpdatedAt': sourceUpdatedAt.toUtc().toIso8601String(),
      'deleted': deleted,
    };
    if (deleted) return identity;
    return {
      ...identity,
      ...switch (kind) {
        'steps' => {
          'start': start.toJson(),
          'end': end.toJson(),
          'count': stepCount,
          'dataOrigins': dataOrigins,
        },
        'heart_rate' => {
          'start': start.toJson(),
          'end': end.toJson(),
          'minBpm': minBpm,
          'avgBpm': avgBpm,
          'maxBpm': maxBpm,
          'sampleCount': sampleCount,
          'dataOrigins': dataOrigins,
        },
        'resting_heart_rate' => {'at': start.toJson(), 'bpm': bpm},
        'sleep_session' => {
          'start': start.toJson(),
          'end': end.toJson(),
          'stages': stagesMissingReason != null
              ? {'status': 'missing', 'reason': stagesMissingReason}
              : {
                  'status': 'present',
                  'deepMinutes': deepMinutes,
                  'lightMinutes': lightMinutes,
                  'remMinutes': remMinutes,
                  'awakeMinutes': awakeMinutes,
                },
        },
        'exercise_session' => {
          'start': start.toJson(),
          'end': end.toJson(),
          'activityType': activityType,
        },
        _ => const <String, Object?>{},
      },
    };
  }
}

/// Import progress of one data type. The changes token is kept by the store
/// only; this view says whether one exists.
class HealthSyncState {
  const HealthSyncState({
    required this.metric,
    this.hasChangesToken = false,
    this.oldestImportedAt,
    this.lastAttemptAt,
    this.lastSuccessAt,
    this.lastErrorCode,
    this.skippedCount = 0,
  });

  final String metric;
  final bool hasChangesToken;
  final DateTime? oldestImportedAt;
  final DateTime? lastAttemptAt;
  final DateTime? lastSuccessAt;
  final String? lastErrorCode;
  final int skippedCount;
}

/// Counts and the latest data of one record kind, for the metrics and
/// diagnostic screens. No values.
class HealthKindSummary {
  const HealthKindSummary({
    required this.kind,
    this.stored = 0,
    this.waiting = 0,
    this.rejected = 0,
    this.latestStart,
    this.latestSources = const [],
  });

  final String kind;

  /// Rows that are not deleted.
  final int stored;
  final int waiting;
  final int rejected;

  /// Start of the newest stored row and the packages of that day.
  final ZonedTimestamp? latestStart;
  final List<String> latestSources;
}
