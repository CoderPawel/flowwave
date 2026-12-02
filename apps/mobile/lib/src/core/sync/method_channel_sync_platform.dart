import 'dart:async';

import 'package:flutter/services.dart';

import 'sync_platform.dart';

/// Talks to `SyncPlugin.kt` (decision 0021). When the plugin is missing, for
/// example in an engine started by another plugin, the lock falls back to
/// one per isolate and the network counts as available.
class MethodChannelSyncPlatform
    implements ProcessLock, NetworkMonitor, BackgroundSync {
  MethodChannelSyncPlatform({
    this._channel = const MethodChannel('eu.flowwave/sync'),
    this._network = const EventChannel('eu.flowwave/sync/network'),
  });

  final MethodChannel _channel;
  final EventChannel _network;
  final LocalProcessLock _fallbackLock = LocalProcessLock();
  final StreamController<bool> _changes = StreamController<bool>.broadcast();
  StreamSubscription<Object?>? _networkSubscription;
  bool _online = true;
  bool _pluginMissing = false;

  @override
  Future<String?> tryAcquire(
    String name,
    Duration lease, {
    String? token,
  }) async {
    if (_pluginMissing) {
      return _fallbackLock.tryAcquire(name, lease, token: token);
    }
    try {
      return await _channel.invokeMethod<String>('tryLock', {
        'name': name,
        'leaseMs': lease.inMilliseconds,
        'token': token,
      });
    } on MissingPluginException {
      _pluginMissing = true;
      return _fallbackLock.tryAcquire(name, lease, token: token);
    }
  }

  @override
  Future<void> release(String name, String token) async {
    if (_pluginMissing) return _fallbackLock.release(name, token);
    try {
      await _channel.invokeMethod<void>('unlock', {
        'name': name,
        'token': token,
      });
    } on MissingPluginException {
      _pluginMissing = true;
      await _fallbackLock.release(name, token);
    }
  }

  @override
  bool get isOnline => _online;

  @override
  Stream<bool> get changes => _changes.stream;

  @override
  Future<void> start() async {
    if (_networkSubscription != null) return;
    try {
      _online = await _channel.invokeMethod<bool>('isOnline') ?? true;
    } on MissingPluginException {
      _pluginMissing = true;
      return;
    } on PlatformException {
      _online = true;
    }
    _networkSubscription = _network.receiveBroadcastStream().listen((event) {
      if (event is! bool || event == _online) return;
      _online = event;
      _changes.add(event);
    }, onError: (Object _) {});
  }

  @override
  Future<void> schedule(Duration delay) =>
      _invoke('scheduleBackgroundSync', {'delayMs': delay.inMilliseconds});

  @override
  Future<void> cancel() => _invoke('cancelBackgroundSync');

  @override
  void setSyncHandler(Future<void> Function() handler) {
    _channel.setMethodCallHandler((call) async {
      if (call.method != 'sync') throw MissingPluginException(call.method);
      await handler();
      return null;
    });
  }

  /// Tells `SyncWorker.kt` that the headless run ended; [nextDelay] is
  /// `null` when nothing is left to send.
  Future<void> reportBackgroundFinished({
    required bool ok,
    Duration? nextDelay,
  }) => _invoke('backgroundFinished', {
    'ok': ok,
    'nextDelayMs': nextDelay?.inMilliseconds,
  });

  Future<void> _invoke(String method, [Map<String, Object?>? arguments]) async {
    if (_pluginMissing) return;
    try {
      await _channel.invokeMethod<void>(method, arguments);
    } on MissingPluginException {
      _pluginMissing = true;
    } on PlatformException {
      // WorkManager refused; the app still syncs on start and resume.
    }
  }
}
