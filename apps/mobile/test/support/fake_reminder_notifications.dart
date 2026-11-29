import 'package:flowwave_mobile/src/features/reminders/domain/reminder_notifications.dart';

typedef ScheduledReminders = ({
  List<int> times,
  String timeZone,
  ReminderText text,
  String payload,
});

/// Records what the app asks of Android notifications.
class FakeReminderNotifications implements ReminderNotifications {
  void Function(String? payload)? _onOpen;

  /// The payload the app is started with, as when a reminder is tapped
  /// while the app is not running.
  String? launch;
  bool permissionGranted = true;
  bool failInitialize = false;
  bool failSchedule = false;
  int permissionRequests = 0;

  /// What is scheduled now; `null` when nothing is.
  ScheduledReminders? scheduled;
  final List<String> calls = [];

  /// Taps a reminder while the app runs.
  void tap(String? payload) => _onOpen!(payload);

  @override
  Future<void> initialize(void Function(String? payload) onOpen) async {
    if (failInitialize) throw StateError('no notifications');
    _onOpen = onOpen;
    calls.add('initialize');
  }

  @override
  Future<String?> launchPayload() async => launch;

  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    return permissionGranted;
  }

  @override
  Future<void> scheduleDaily({
    required List<int> times,
    required String timeZone,
    required ReminderText text,
    required String payload,
  }) async {
    if (failSchedule) throw StateError('schedule failed');
    calls.add('schedule');
    scheduled = (
      times: times,
      timeZone: timeZone,
      text: text,
      payload: payload,
    );
  }

  @override
  Future<void> cancelAll() async {
    calls.add('cancel');
    scheduled = null;
  }
}
