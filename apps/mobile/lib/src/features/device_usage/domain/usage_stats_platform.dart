import 'usage_event.dart';

/// A failure of the usage channel, with a stable code and no details.
class UsageStatsException implements Exception {
  const UsageStatsException(this.code);

  /// `unavailable` when there is no usage channel (not Android, or a test
  /// without a fake), `no_access` when usage access was taken away, or the
  /// channel's own code.
  final String code;

  @override
  String toString() => 'UsageStatsException($code)';
}

/// Packages that matter for categorizing a batch.
class UsageSystemPackages {
  const UsageSystemPackages({
    required this.ownPackage,
    this.launchers = const {},
  });

  final String ownPackage;

  /// Home screen apps.
  final Set<String> launchers;
}

/// Android's usage statistics, through `UsageStatsPlugin.kt` (decision
/// 0019). Read-only. Tests replace it with a fake.
abstract interface class UsageStatsPlatform {
  /// Whether the user granted FlowWave usage access in Android's settings.
  /// `false` on platforms without it.
  Future<bool> hasUsageAccess();

  /// Opens Android's usage access settings for FlowWave, or the general
  /// list when the phone has no per-app page. Returns whether a settings
  /// screen opened.
  Future<bool> openUsageAccessSettings();

  /// The nine event types of [UsageEventType] in [[from], [to]), oldest
  /// first. Throws [UsageStatsException] `no_access` without usage access.
  Future<List<UsageEvent>> queryEvents(DateTime from, DateTime to);

  Future<UsageSystemPackages> systemPackages();

  /// The category each of [packages] declares to Android, for those that
  /// declare one FlowWave uses. Packages are only looked up, never listed.
  Future<Map<String, String>> declaredCategories(Set<String> packages);

  /// Keeps the periodic background job scheduled. Safe to repeat.
  Future<void> scheduleBackgroundCollection();

  Future<void> cancelBackgroundCollection();

  /// Called when the background job asks the running app to collect.
  void setCollectHandler(Future<void> Function()? handler);
}
