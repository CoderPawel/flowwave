/// The Health Connect data types FlowWave reads (decision 0018). Each needs
/// its consent scope in FlowWave's log and its read permission in Health
/// Connect.
enum HealthMetric {
  steps(
    permission: 'android.permission.health.READ_STEPS',
    consentScope: 'steps',
    recordKind: 'steps',
  ),
  heartRate(
    permission: 'android.permission.health.READ_HEART_RATE',
    consentScope: 'heart_rate',
    recordKind: 'heart_rate',
  ),
  restingHeartRate(
    permission: 'android.permission.health.READ_RESTING_HEART_RATE',
    consentScope: 'resting_heart_rate',
    recordKind: 'resting_heart_rate',
  ),
  sleep(
    permission: 'android.permission.health.READ_SLEEP',
    consentScope: 'sleep_duration',
    recordKind: 'sleep_session',
  ),
  exercise(
    permission: 'android.permission.health.READ_EXERCISE',
    consentScope: 'exercise_sessions',
    recordKind: 'exercise_session',
  );

  const HealthMetric({
    required this.permission,
    required this.consentScope,
    required this.recordKind,
  });

  /// The Health Connect read permission.
  final String permission;

  /// The scope in the health data consent for Health Connect.
  final String consentScope;

  /// The `kind` of its upload records and stored rows.
  final String recordKind;

  /// The record type name used by the platform channel, and the key of its
  /// import state.
  String get channelType => switch (this) {
    steps => 'steps',
    heartRate => 'heart_rate',
    restingHeartRate => 'resting_heart_rate',
    sleep => 'sleep',
    exercise => 'exercise',
  };

  /// Steps and heart rate are read as aggregated buckets.
  bool get isAggregated => this == steps || this == heartRate;

  static HealthMetric? forScope(String scope) {
    for (final metric in values) {
      if (metric.consentScope == scope) return metric;
    }
    return null;
  }

  static HealthMetric? forChannelType(String type) {
    for (final metric in values) {
      if (metric.channelType == type) return metric;
    }
    return null;
  }
}

/// Types the prompt lists that FlowWave does not read yet, because no
/// implemented feature uses them (rule 4). Their permissions are not
/// declared; the metrics screen lists them so the user sees the full list.
enum UnusedHealthMetric {
  activeCalories,
  totalCalories,
  distance,
  heartRateVariability,
  oxygenSaturation,
}

/// Lets Health Connect show data from before the first permission grant.
const String healthHistoryPermission =
    'android.permission.health.READ_HEALTH_DATA_HISTORY';

/// Days read on the first import: what Health Connect allows before the
/// first grant without the history permission.
const Duration healthFirstImportWindow = Duration(days: 30);

/// Days read by "Import older history".
const Duration healthHistoryWindow = Duration(days: 90);

/// After an expired changes token, read again from one day before the last
/// success, but at most this far back.
const Duration healthTokenExpiredOverlap = Duration(days: 1);

/// Imports on returning to the app run at most this often.
const Duration healthResumeImportInterval = Duration(minutes: 15);
