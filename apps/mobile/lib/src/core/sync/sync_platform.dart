import 'dart:async';

import '../errors/app_failure.dart';

/// A lock shared by every Flutter engine in the app's Android process
/// (decision 0021): the app and the headless engine of a background job.
/// A holder that dies cannot block the others: each hold is a lease that
/// ends after its duration unless renewed.
abstract interface class ProcessLock {
  /// Takes [name] for [lease] and returns a token, or `null` when another
  /// holder has it. With the current [token], extends the lease instead.
  Future<String?> tryAcquire(String name, Duration lease, {String? token});

  /// Releases [name] if [token] still holds it.
  Future<void> release(String name, String token);
}

/// Runs [body] while holding [name], waiting up to [wait] for it. Throws
/// `AppFailure.network` when the lock stays taken, so callers retry later as
/// for any transient failure.
Future<T> withProcessLock<T>(
  ProcessLock lock,
  String name,
  Future<T> Function() body, {
  Duration lease = const Duration(seconds: 30),
  Duration wait = const Duration(seconds: 35),
  Duration poll = const Duration(milliseconds: 100),
  DateTime Function()? now,
}) async {
  final clock = now ?? DateTime.now;
  final giveUpAt = clock().add(wait);
  String? token;
  while ((token = await lock.tryAcquire(name, lease)) == null) {
    if (!clock().isBefore(giveUpAt)) throw const AppFailure.network();
    await Future<void>.delayed(poll);
  }
  try {
    return await body();
  } finally {
    await lock.release(name, token!);
  }
}

/// A [ProcessLock] for one isolate: tests, and platforms without the native
/// lock. Two engines would each have their own.
class LocalProcessLock implements ProcessLock {
  LocalProcessLock({DateTime Function()? now}) : _now = now ?? DateTime.now;

  final DateTime Function() _now;
  final Map<String, ({String token, DateTime until})> _held = {};
  int _issued = 0;

  @override
  Future<String?> tryAcquire(
    String name,
    Duration lease, {
    String? token,
  }) async {
    final now = _now();
    final current = _held[name];
    final free = current == null || !current.until.isAfter(now);
    if (!free && current.token != token) return null;
    final granted = free ? 'local-${++_issued}' : current.token;
    _held[name] = (token: granted, until: now.add(lease));
    return granted;
  }

  @override
  Future<void> release(String name, String token) async {
    if (_held[name]?.token == token) _held.remove(name);
  }
}

/// Whether the phone has a validated internet connection.
abstract interface class NetworkMonitor {
  /// The last known state; `true` until the platform says otherwise.
  bool get isOnline;

  /// Emits the new state whenever it changes.
  Stream<bool> get changes;

  /// Reads the current state and starts listening. Safe to call twice.
  Future<void> start();
}

/// For platforms without a network channel: always online, so sync simply
/// tries and maps the failure.
class AlwaysOnlineNetworkMonitor implements NetworkMonitor {
  const AlwaysOnlineNetworkMonitor();

  @override
  bool get isOnline => true;

  @override
  Stream<bool> get changes => const Stream.empty();

  @override
  Future<void> start() async {}
}

/// The one-time background job that syncs while FlowWave is closed
/// (decision 0021).
abstract interface class BackgroundSync {
  /// Runs a sync after [delay] once a network is connected. Replaces the
  /// previous schedule.
  Future<void> schedule(Duration delay);

  Future<void> cancel();

  /// While the app runs, the job asks it to sync through [handler] instead
  /// of starting a second engine.
  void setSyncHandler(Future<void> Function() handler);
}

class NoBackgroundSync implements BackgroundSync {
  const NoBackgroundSync();

  @override
  Future<void> schedule(Duration delay) async {}

  @override
  Future<void> cancel() async {}

  @override
  void setSyncHandler(Future<void> Function() handler) {}
}
