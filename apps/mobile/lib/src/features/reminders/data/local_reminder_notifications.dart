import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../domain/reminder_notifications.dart';

/// Android notifications through flutter_local_notifications. Reminders are
/// scheduled inexactly, so no exact-alarm permission is needed, and repeat
/// daily at the same wall-clock time in the device's zone.
class LocalReminderNotifications implements ReminderNotifications {
  LocalReminderNotifications([FlutterLocalNotificationsPlugin? plugin])
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  static const String _channelId = 'check_in_reminders';
  static const int _firstId = 100;

  final FlutterLocalNotificationsPlugin _plugin;
  Future<void>? _initialized;

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  @override
  Future<void> initialize(void Function(String? payload) onOpen) =>
      _initialized ??= _initialize(onOpen);

  Future<void> _initialize(void Function(String? payload) onOpen) async {
    tz_data.initializeTimeZones();
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
      onDidReceiveNotificationResponse: (response) => onOpen(response.payload),
    );
  }

  @override
  Future<String?> launchPayload() async {
    final details = await _plugin.getNotificationAppLaunchDetails();
    if (details == null || !details.didNotificationLaunchApp) return null;
    return details.notificationResponse?.payload;
  }

  @override
  Future<bool> requestPermission() async =>
      await _android?.requestNotificationsPermission() ?? false;

  @override
  Future<void> scheduleDaily({
    required List<int> times,
    required String timeZone,
    required ReminderText text,
    required String payload,
  }) async {
    // Throws for a zone the database does not know, rather than reminding
    // at a guessed time.
    final location = tz.getLocation(timeZone);
    await _plugin.cancelAll();
    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        text.channelName,
        channelDescription: text.channelDescription,
        category: AndroidNotificationCategory.reminder,
      ),
    );
    for (final (index, minute) in times.indexed) {
      await _plugin.zonedSchedule(
        id: _firstId + index,
        title: text.title,
        body: text.body,
        scheduledDate: nextReminderAt(location, minute),
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
        payload: payload,
      );
    }
  }

  @override
  Future<void> cancelAll() => _plugin.cancelAll();
}

/// The next moment strictly after [now] whose wall-clock time in [location]
/// is [minuteOfDay]. Built from calendar fields, so a daylight saving change
/// does not shift the hour.
tz.TZDateTime nextReminderAt(
  tz.Location location,
  int minuteOfDay, {
  tz.TZDateTime? now,
}) {
  final current = now ?? tz.TZDateTime.now(location);
  tz.TZDateTime on(int day) => tz.TZDateTime(
    location,
    current.year,
    current.month,
    day,
    minuteOfDay ~/ 60,
    minuteOfDay % 60,
  );
  final today = on(current.day);
  return today.isAfter(current) ? today : on(current.day + 1);
}
