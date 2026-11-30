import '../../consent/domain/consent_catalog.dart';
import '../../consent/domain/consent_repository.dart';
import '../../consent/domain/consent_status.dart';
import 'health_connect_platform.dart';
import 'health_import_service.dart';
import 'health_metric.dart';

/// Runs imports while the app is open (decision 0018): at startup and when
/// the app returns to the foreground, at most every
/// [healthResumeImportInterval]. Background imports arrive with step 10.
/// Only runs when the user allowed Health Connect in FlowWave.
class HealthAutoImport {
  HealthAutoImport({
    required this._service,
    required this._consent,
    DateTime Function()? now,
  }) : _now = now ?? (() => DateTime.now().toUtc());

  final HealthImportService _service;
  final ConsentRepository _consent;
  final DateTime Function() _now;
  DateTime? _lastRun;

  Future<void> onAppStarted() => _maybeImport(force: true);

  Future<void> onAppResumed() => _maybeImport(force: false);

  Future<void> _maybeImport({required bool force}) async {
    final now = _now();
    final last = _lastRun;
    if (!force &&
        last != null &&
        now.difference(last) < healthResumeImportInterval) {
      return;
    }
    try {
      final state = consentState(
        await _consent.log(),
        ConsentType.healthData,
        sourceId: healthConnectSourceId,
      );
      if (!state.isGranted) return;
      _lastRun = now;
      await _service.importNow();
    } on HealthConnectException {
      // Stored per data type and shown on the diagnostic screen.
    }
  }
}
