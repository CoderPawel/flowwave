/// The fixed, localized text of a check-in reminder. It never contains user
/// data, so a notification on the lock screen reveals nothing.
class ReminderText {
  const ReminderText({
    required this.title,
    required this.body,
    required this.channelName,
    required this.channelDescription,
  });

  final String title;
  final String body;

  /// Shown in Android's notification settings for the app.
  final String channelName;
  final String channelDescription;

  @override
  bool operator ==(Object other) =>
      other is ReminderText &&
      other.title == title &&
      other.body == body &&
      other.channelName == channelName &&
      other.channelDescription == channelDescription;

  @override
  int get hashCode => Object.hash(title, body, channelName, channelDescription);
}

/// Local notifications for check-in reminders (decision 0016).
abstract interface class ReminderNotifications {
  /// Prepares notifications; [onOpen] receives the payload of a reminder the
  /// user taps while the app runs.
  Future<void> initialize(void Function(String? payload) onOpen);

  /// The payload of the reminder that started the app, if any.
  Future<String?> launchPayload();

  /// Asks Android for permission to show notifications; `true` when they may
  /// be shown.
  Future<bool> requestPermission();

  /// Replaces all reminders with one daily reminder per entry of [times]
  /// (minutes after midnight in [timeZone]). Delivery is inexact: Android may
  /// delay it to save battery. [payload] is a route name, never data.
  Future<void> scheduleDaily({
    required List<int> times,
    required String timeZone,
    required ReminderText text,
    required String payload,
  });

  Future<void> cancelAll();
}
