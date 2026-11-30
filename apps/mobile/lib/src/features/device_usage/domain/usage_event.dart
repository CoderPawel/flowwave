/// The only `UsageEvents.Event` types the channel returns (decision 0019).
/// Notification, shortcut, configuration and standby events are never read.
enum UsageEventType {
  activityResumed(1),
  activityPaused(2),
  screenInteractive(15),
  screenNonInteractive(16),
  keyguardShown(17),
  keyguardHidden(18),
  activityStopped(23),
  deviceShutdown(26),
  deviceStartup(27);

  const UsageEventType(this.code);

  /// The Android constant.
  final int code;

  static UsageEventType? fromCode(int code) {
    for (final type in values) {
      if (type.code == code) return type;
    }
    return null;
  }

  bool get isActivityEvent =>
      this == activityResumed ||
      this == activityPaused ||
      this == activityStopped;
}

/// One usage event: its type, its time and, for activity events, the
/// package. Exists only in memory while a batch is aggregated.
class UsageEvent {
  const UsageEvent(this.type, this.at, [this.package]);

  final UsageEventType type;

  /// UTC.
  final DateTime at;

  final String? package;

  @override
  String toString() => 'UsageEvent(${type.name}, ${at.toIso8601String()})';
}
