import 'device_usage_service.dart';

/// Collects while the app is open (decision 0019): at startup and when the
/// app returns to the foreground, at most every
/// [usageResumeCollectInterval]. The background job covers the rest. The
/// service itself does nothing without the device usage consent.
class DeviceUsageAutoCollect {
  DeviceUsageAutoCollect({required this._service, DateTime Function()? now})
    : _now = now ?? (() => DateTime.now().toUtc());

  final DeviceUsageService _service;
  final DateTime Function() _now;
  DateTime? _lastRun;

  Future<void> onAppStarted() => _maybeCollect(force: true);

  Future<void> onAppResumed() => _maybeCollect(force: false);

  Future<void> _maybeCollect({required bool force}) async {
    final now = _now();
    final last = _lastRun;
    if (!force &&
        last != null &&
        now.difference(last) < usageResumeCollectInterval) {
      return;
    }
    _lastRun = now;
    // Failures are stored in the collection state and shown on the screen.
    await _service.collectNow();
  }
}
