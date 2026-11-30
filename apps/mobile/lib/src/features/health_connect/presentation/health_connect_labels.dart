import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../app/providers.dart';
import '../domain/health_connect_platform.dart';
import '../domain/health_import_service.dart';
import '../domain/health_metric.dart';
import '../domain/health_record.dart';

String healthMetricLabel(AppLocalizations l10n, HealthMetric metric) =>
    switch (metric) {
      HealthMetric.steps => l10n.consentScopeSteps,
      HealthMetric.heartRate => l10n.consentScopeHeartRate,
      HealthMetric.restingHeartRate => l10n.consentScopeRestingHeartRate,
      HealthMetric.sleep => l10n.consentScopeSleepDuration,
      HealthMetric.exercise => l10n.consentScopeExerciseSessions,
    };

/// What FlowWave uses the type for, shown before connecting and on the
/// rationale screen.
String healthMetricPurpose(AppLocalizations l10n, HealthMetric metric) =>
    switch (metric) {
      HealthMetric.steps => l10n.healthPurposeSteps,
      HealthMetric.heartRate => l10n.healthPurposeHeartRate,
      HealthMetric.restingHeartRate => l10n.healthPurposeRestingHeartRate,
      HealthMetric.sleep => l10n.healthPurposeSleep,
      HealthMetric.exercise => l10n.healthPurposeExercise,
    };

IconData healthMetricIcon(HealthMetric metric) => switch (metric) {
  HealthMetric.steps => Icons.directions_walk,
  HealthMetric.heartRate => Icons.monitor_heart_outlined,
  HealthMetric.restingHeartRate => Icons.favorite_border,
  HealthMetric.sleep => Icons.bedtime_outlined,
  HealthMetric.exercise => Icons.fitness_center,
};

String unusedHealthMetricLabel(
  AppLocalizations l10n,
  UnusedHealthMetric metric,
) => switch (metric) {
  UnusedHealthMetric.activeCalories => l10n.healthMetricActiveCalories,
  UnusedHealthMetric.totalCalories => l10n.healthMetricTotalCalories,
  UnusedHealthMetric.distance => l10n.healthMetricDistance,
  UnusedHealthMetric.heartRateVariability => l10n.healthMetricHrv,
  UnusedHealthMetric.oxygenSaturation => l10n.healthMetricOxygenSaturation,
};

/// A moment in the phone's current zone, for sync times.
String formatSyncTime(BuildContext context, DateTime at) =>
    DateFormat.yMMMd(Localizations.localeOf(context).toLanguageTag())
        .add_Hm()
        .format(at.toLocal());

/// Health Connect's state on this phone, and what FlowWave may read.
class HealthConnectStatus {
  const HealthConnectStatus({
    required this.availability,
    required this.features,
    required this.access,
  });

  final HealthConnectAvailability availability;

  /// `null` unless Health Connect is available.
  final HealthConnectFeatures? features;
  final HealthAccess access;

  bool get isAvailable => availability == HealthConnectAvailability.available;

  /// At least one type can be read.
  bool get isConnected =>
      isAvailable && HealthMetric.values.any(access.canRead);
}

/// Read again after each action and whenever the consent log changes.
final healthConnectStatusProvider =
    FutureProvider.autoDispose<HealthConnectStatus>((ref) async {
      ref.watch(consentLogProvider);
      final platform = ref.watch(healthConnectPlatformProvider);
      final service = ref.watch(healthImportServiceProvider);
      final availability = await platform.availability();
      final available = availability == HealthConnectAvailability.available;
      return HealthConnectStatus(
        availability: availability,
        features: available ? await platform.features() : null,
        access: await service.access(),
      );
    });

/// The newest successful import over all types.
DateTime? lastSuccessfulSync(List<HealthSyncState> states) {
  DateTime? latest;
  for (final state in states) {
    final at = state.lastSuccessAt;
    if (at != null && (latest == null || at.isAfter(latest))) latest = at;
  }
  return latest;
}

/// A stable error code as a sentence; codes come from the platform channel
/// and the server and never contain values.
String healthErrorMessage(AppLocalizations l10n, String code) => switch (code) {
  'permission_denied' => l10n.healthErrorPermission,
  'rate_limited' => l10n.healthErrorRateLimited,
  'unavailable' => l10n.healthErrorUnavailable,
  _ => l10n.healthErrorOther(code),
};
