import 'package:flowwave_mobile/src/features/device_usage/domain/usage_event.dart';
import 'package:flowwave_mobile/src/features/device_usage/domain/usage_stats_platform.dart';

const String fakeOwnPackage = 'eu.flowwave.flowwave_mobile';
const String fakeLauncher = 'com.android.launcher3';

/// An in-memory Android usage statistics service: usage access, a list of
/// events and declared categories, with call records for assertions.
class FakeUsageStats implements UsageStatsPlatform {
  bool access = false;
  bool settingsAvailable = true;
  final List<UsageEvent> events = [];
  Map<String, String> declared = {};
  Set<String> launchers = {fakeLauncher};

  /// Thrown by the next [queryEvents] calls while set.
  String? failQueriesWith;

  int settingsOpened = 0;
  int scheduleCalls = 0;
  int cancelCalls = 0;
  bool scheduled = false;
  final List<(DateTime, DateTime)> queries = [];
  final List<Set<String>> declaredLookups = [];
  Future<void> Function()? collectHandler;

  void add(UsageEventType type, DateTime at, [String? package]) =>
      events.add(UsageEvent(type, at, package));

  /// The screen turns on, [package] is used from [from] to [to], then the
  /// screen turns off.
  void session(String package, DateTime from, DateTime to) {
    add(UsageEventType.screenInteractive, from);
    add(UsageEventType.keyguardHidden, from);
    add(UsageEventType.activityResumed, from, package);
    add(UsageEventType.activityPaused, to, package);
    add(UsageEventType.screenNonInteractive, to);
    add(UsageEventType.keyguardShown, to);
  }

  @override
  Future<bool> hasUsageAccess() async => access;

  @override
  Future<bool> openUsageAccessSettings() async {
    if (!settingsAvailable) return false;
    settingsOpened++;
    return true;
  }

  @override
  Future<List<UsageEvent>> queryEvents(DateTime from, DateTime to) async {
    queries.add((from, to));
    final failure = failQueriesWith;
    if (failure != null) throw UsageStatsException(failure);
    if (!access) throw const UsageStatsException('no_access');
    return [
      for (final event in events)
        if (!event.at.isBefore(from) && event.at.isBefore(to)) event,
    ]..sort((a, b) => a.at.compareTo(b.at));
  }

  @override
  Future<UsageSystemPackages> systemPackages() async =>
      UsageSystemPackages(ownPackage: fakeOwnPackage, launchers: launchers);

  @override
  Future<Map<String, String>> declaredCategories(Set<String> packages) async {
    declaredLookups.add(packages);
    return {
      for (final package in packages)
        if (declared[package] != null) package: declared[package]!,
    };
  }

  @override
  Future<void> scheduleBackgroundCollection() async {
    scheduleCalls++;
    scheduled = true;
  }

  @override
  Future<void> cancelBackgroundCollection() async {
    cancelCalls++;
    scheduled = false;
  }

  @override
  void setCollectHandler(Future<void> Function()? handler) =>
      collectHandler = handler;
}
