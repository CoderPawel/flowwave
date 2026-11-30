import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';

import '../domain/health_connect_platform.dart';
import '../domain/health_metric.dart';

/// [HealthConnectPlatform] over the Kotlin channel `HealthConnectPlugin.kt`.
/// On other platforms Health Connect is reported as not installed.
class MethodChannelHealthConnectPlatform implements HealthConnectPlatform {
  MethodChannelHealthConnectPlatform({
    this._channel = const MethodChannel(channelName),
    bool? isAndroid,
  }) : _isAndroid = isAndroid ?? Platform.isAndroid {
    if (_isAndroid) {
      _channel.setMethodCallHandler((call) async {
        if (call.method == 'launchAction' && call.arguments is String) {
          _launchActions.add(call.arguments as String);
        }
      });
    }
  }

  static const String channelName = 'eu.flowwave/health_connect';

  final MethodChannel _channel;
  final bool _isAndroid;
  final StreamController<String> _launchActions =
      StreamController<String>.broadcast();

  Future<T?> _call<T>(String method, [Map<String, Object?>? arguments]) async {
    try {
      return await _channel.invokeMethod<T>(method, arguments);
    } on PlatformException catch (error) {
      throw HealthConnectException(error.code);
    } on MissingPluginException {
      throw const HealthConnectException('unavailable');
    }
  }

  @override
  Future<HealthConnectAvailability> availability() async {
    if (!_isAndroid) return HealthConnectAvailability.notInstalled;
    return switch (await _call<String>('getSdkStatus')) {
      'available' => HealthConnectAvailability.available,
      'update_required' => HealthConnectAvailability.updateRequired,
      _ => HealthConnectAvailability.notInstalled,
    };
  }

  @override
  Future<HealthConnectFeatures> features() async {
    final map = await _call<Map<Object?, Object?>>('getFeatureStatus') ?? {};
    return HealthConnectFeatures(
      backgroundRead: map['backgroundRead'] == true,
      historyRead: map['historyRead'] == true,
    );
  }

  @override
  Future<bool> openInstallOrUpdate() async =>
      _isAndroid && (await _call<bool>('openInstallOrUpdate') ?? false);

  @override
  Future<bool> openSettings() async =>
      _isAndroid && (await _call<bool>('openSettings') ?? false);

  @override
  Future<Set<String>> grantedPermissions() async =>
      {...?await _call<List<Object?>>('getGrantedPermissions')}.cast<String>();

  @override
  Future<Set<String>> requestPermissions(Set<String> permissions) async => {
    ...?await _call<List<Object?>>('requestPermissions', {
      'permissions': permissions.toList(),
    }),
  }.cast<String>();

  @override
  Future<void> revokeAllPermissions() => _call<void>('revokeAllPermissions');

  @override
  Future<String> changesToken(HealthMetric metric) async =>
      await _call<String>('getChangesToken', {'type': metric.channelType}) ??
      (throw const HealthConnectException('unknown'));

  @override
  Future<HealthConnectChanges> changes(String token) async {
    final map =
        await _call<Map<Object?, Object?>>('getChanges', {'token': token}) ??
        (throw const HealthConnectException('unknown'));
    final changes = <HealthConnectChange>[];
    for (final item in (map['changes'] as List<Object?>? ?? const [])) {
      final change = item! as Map<Object?, Object?>;
      final deletedId = change['deletedId'];
      if (deletedId is String) {
        changes.add(HealthConnectChange.deletion(deletedId));
        continue;
      }
      final record = parseHealthConnectRecord(
        change['upsert'] as Map<Object?, Object?>?,
      );
      if (record != null) changes.add(HealthConnectChange.upsert(record));
    }
    return HealthConnectChanges(
      changes: changes,
      nextToken: map['nextToken']! as String,
      hasMore: map['hasMore'] == true,
      tokenExpired: map['tokenExpired'] == true,
    );
  }

  @override
  Future<HealthConnectPage> readRecords(
    HealthMetric metric, {
    required DateTime start,
    required DateTime end,
    String? pageToken,
  }) async {
    final map =
        await _call<Map<Object?, Object?>>('readRecords', {
          'type': metric.channelType,
          'startMs': start.millisecondsSinceEpoch,
          'endMs': end.millisecondsSinceEpoch,
          'pageToken': pageToken,
        }) ??
        (throw const HealthConnectException('unknown'));
    final token = map['nextPageToken'];
    return HealthConnectPage(
      records: [
        for (final item in (map['records'] as List<Object?>? ?? const []))
          ?parseHealthConnectRecord(item as Map<Object?, Object?>?),
      ],
      nextPageToken: token is String && token.isNotEmpty ? token : null,
    );
  }

  @override
  Future<List<HealthConnectBucket>> aggregate(
    HealthMetric metric, {
    required DateTime start,
    required DateTime end,
    required Duration bucket,
  }) async {
    final list =
        await _call<List<Object?>>('aggregate', {
          'metric': metric.channelType,
          'startMs': start.millisecondsSinceEpoch,
          'endMs': end.millisecondsSinceEpoch,
          'bucketMinutes': bucket.inMinutes,
        }) ??
        const [];
    return [for (final item in list) _bucket(item! as Map<Object?, Object?>)];
  }

  @override
  Future<String?> takeLaunchAction() async =>
      _isAndroid ? await _call<String>('takeLaunchAction') : null;

  @override
  Stream<String> get launchActions => _launchActions.stream;
}

DateTime _time(Object? millis) =>
    DateTime.fromMillisecondsSinceEpoch((millis! as num).toInt(), isUtc: true);

HealthConnectBucket _bucket(Map<Object?, Object?> map) => HealthConnectBucket(
  start: _time(map['startMs']),
  end: _time(map['endMs']),
  offsetSeconds: (map['offsetSeconds'] as num?)?.toInt() ?? 0,
  dataOrigins: [
    for (final origin in (map['dataOrigins'] as List<Object?>? ?? const []))
      origin! as String,
  ],
  count: (map['count'] as num?)?.toInt(),
  minBpm: map['minBpm'] as num?,
  avgBpm: map['avgBpm'] as num?,
  maxBpm: map['maxBpm'] as num?,
  sampleCount: (map['sampleCount'] as num?)?.toInt(),
);

HealthConnectSleepStage _stage(Map<Object?, Object?> map) =>
    HealthConnectSleepStage(
      start: _time(map['startMs']),
      end: _time(map['endMs']),
      stage: (map['stage']! as num).toInt(),
    );

/// Parses a record map from the channel; unknown types give `null`.
HealthConnectRecord? parseHealthConnectRecord(Map<Object?, Object?>? map) {
  if (map == null) return null;
  final id = map['id']! as String;
  final origin = map['origin']! as String;
  final lastModified = _time(map['lastModifiedMs']);
  int? offset(String key) => (map[key] as num?)?.toInt();
  switch (map['type']) {
    case 'steps' || 'heart_rate':
      return HealthConnectIntervalRecord(
        id: id,
        origin: origin,
        lastModified: lastModified,
        metric: HealthMetric.forChannelType(map['type']! as String)!,
        start: _time(map['startMs']),
        end: _time(map['endMs']),
      );
    case 'resting_heart_rate':
      return HealthConnectRestingHeartRate(
        id: id,
        origin: origin,
        lastModified: lastModified,
        time: _time(map['timeMs']),
        offsetSeconds: offset('offsetSeconds'),
        bpm: map['bpm']! as num,
      );
    case 'sleep':
      return HealthConnectSleepSession(
        id: id,
        origin: origin,
        lastModified: lastModified,
        start: _time(map['startMs']),
        end: _time(map['endMs']),
        startOffsetSeconds: offset('startOffsetSeconds'),
        endOffsetSeconds: offset('endOffsetSeconds'),
        stages: [
          for (final item in (map['stages'] as List<Object?>? ?? const []))
            _stage(item! as Map<Object?, Object?>),
        ],
      );
    case 'exercise':
      return HealthConnectExerciseSession(
        id: id,
        origin: origin,
        lastModified: lastModified,
        start: _time(map['startMs']),
        end: _time(map['endMs']),
        startOffsetSeconds: offset('startOffsetSeconds'),
        endOffsetSeconds: offset('endOffsetSeconds'),
        exerciseType: (map['exerciseType']! as num).toInt(),
      );
  }
  return null;
}
