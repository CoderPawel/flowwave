import 'dart:io';

import 'package:flutter/services.dart';

import '../domain/usage_event.dart';
import '../domain/usage_stats_platform.dart';

/// [UsageStatsPlatform] over the Kotlin channel `UsageStatsPlugin.kt`. On
/// other platforms there is no usage access and nothing to read.
class MethodChannelUsageStatsPlatform implements UsageStatsPlatform {
  MethodChannelUsageStatsPlatform({
    this._channel = const MethodChannel(channelName),
    bool? isAndroid,
  }) : _isAndroid = isAndroid ?? Platform.isAndroid {
    if (_isAndroid) {
      _channel.setMethodCallHandler((call) async {
        if (call.method == 'collect') await _collect?.call();
        return null;
      });
    }
  }

  static const String channelName = 'eu.flowwave/usage_stats';

  final MethodChannel _channel;
  final bool _isAndroid;
  Future<void> Function()? _collect;

  /// Tells the background job that the headless run is done.
  static Future<void> reportBackgroundFinished({required bool ok}) async {
    try {
      await const MethodChannel(channelName)
          .invokeMethod<void>('backgroundFinished', {'ok': ok});
    } on MissingPluginException {
      // Not started by the background job.
    } on PlatformException {
      // The job ends at its timeout instead.
    }
  }

  Future<T?> _call<T>(String method, [Map<String, Object?>? arguments]) async {
    if (!_isAndroid) throw const UsageStatsException('unavailable');
    try {
      return await _channel.invokeMethod<T>(method, arguments);
    } on PlatformException catch (error) {
      throw UsageStatsException(error.code);
    } on MissingPluginException {
      throw const UsageStatsException('unavailable');
    }
  }

  @override
  Future<bool> hasUsageAccess() async =>
      _isAndroid && (await _call<bool>('hasUsageAccess') ?? false);

  @override
  Future<bool> openUsageAccessSettings() async =>
      _isAndroid && (await _call<bool>('openUsageAccessSettings') ?? false);

  @override
  Future<List<UsageEvent>> queryEvents(DateTime from, DateTime to) async {
    final map = await _call<Map<Object?, Object?>>('queryEvents', {
      'from': from.millisecondsSinceEpoch,
      'to': to.millisecondsSinceEpoch,
    });
    if (map == null) return const [];
    final packages = (map['packages'] as List<Object?>? ?? const [])
        .cast<String>();
    final types = map['types'] as List<int>? ?? const [];
    final times = map['times'] as List<int>? ?? const [];
    final indexes = map['packageIndexes'] as List<int>? ?? const [];
    if (types.length != times.length || types.length != indexes.length) {
      throw const UsageStatsException('read_failed');
    }
    final events = <UsageEvent>[];
    for (var i = 0; i < types.length; i++) {
      final type = UsageEventType.fromCode(types[i]);
      if (type == null) continue;
      final index = indexes[i];
      events.add(
        UsageEvent(
          type,
          DateTime.fromMillisecondsSinceEpoch(times[i], isUtc: true),
          index >= 0 && index < packages.length ? packages[index] : null,
        ),
      );
    }
    return events;
  }

  @override
  Future<UsageSystemPackages> systemPackages() async {
    final map = await _call<Map<Object?, Object?>>('systemPackages') ?? {};
    return UsageSystemPackages(
      ownPackage: map['own'] as String? ?? '',
      launchers: {
        ...(map['launchers'] as List<Object?>? ?? const []).cast<String>(),
      },
    );
  }

  @override
  Future<Map<String, String>> declaredCategories(Set<String> packages) async {
    if (packages.isEmpty) return const {};
    final map = await _call<Map<Object?, Object?>>('declaredCategories', {
      'packages': packages.toList(),
    });
    return {...?map?.cast<String, String>()};
  }

  @override
  Future<void> scheduleBackgroundCollection() async {
    if (_isAndroid) await _call<void>('scheduleBackgroundCollection');
  }

  @override
  Future<void> cancelBackgroundCollection() async {
    if (_isAndroid) await _call<void>('cancelBackgroundCollection');
  }

  @override
  void setCollectHandler(Future<void> Function()? handler) =>
      _collect = handler;
}
