import 'dart:async';
import 'dart:math';

import 'package:flowwave_mobile/src/core/sync/sync_platform.dart';

/// A network the test switches on and off.
class FakeNetworkMonitor implements NetworkMonitor {
  FakeNetworkMonitor({bool online = true})
    : _online = online; // ignore: prefer_initializing_formals

  final StreamController<bool> _changes = StreamController<bool>.broadcast();
  bool _online;

  @override
  bool get isOnline => _online;

  set online(bool value) {
    if (value == _online) return;
    _online = value;
    _changes.add(value);
  }

  @override
  Stream<bool> get changes => _changes.stream;

  @override
  Future<void> start() async {}
}

/// Records what the scheduler asked of the background job.
class RecordingBackgroundSync implements BackgroundSync {
  final List<Duration> scheduled = [];
  int cancels = 0;
  Future<void> Function()? handler;

  @override
  Future<void> schedule(Duration delay) async => scheduled.add(delay);

  @override
  Future<void> cancel() async => cancels += 1;

  @override
  void setSyncHandler(Future<void> Function() handler) =>
      this.handler = handler;
}

/// Returns the same value every time, so backoff with jitter is exact.
class FixedRandom implements Random {
  FixedRandom(this.value);

  double value;

  @override
  double nextDouble() => value;

  @override
  int nextInt(int max) => (value * max).floor();

  @override
  bool nextBool() => value >= 0.5;
}
