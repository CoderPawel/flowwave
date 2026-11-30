import 'package:flowwave_mobile/src/features/reminders/data/local_reminder_notifications.dart';
import 'package:flowwave_mobile/src/features/reminders/domain/reminder_notifications.dart';
import 'package:flowwave_mobile/src/features/reminders/domain/reminder_service.dart';
import 'package:flowwave_mobile/src/features/settings/domain/app_settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../../support/fake_reminder_notifications.dart';
import '../../support/test_database.dart';

ReminderText _text(LanguagePreference language) => ReminderText(
  title: 'title ${language.name}',
  body: 'body',
  channelName: 'channel',
  channelDescription: 'description',
);

const _on = AppSettings(remindersEnabled: true, reminderTimes: [540, 1200]);

void main() {
  late FakeReminderNotifications notifications;
  late FixedZonedClock clock;
  late ReminderService service;

  setUp(() {
    notifications = FakeReminderNotifications();
    clock = FixedZonedClock();
    service = ReminderService(
      notifications: notifications,
      clock: clock,
      textFor: _text,
      payload: '/check-in/new',
    );
  });

  tearDown(() => service.dispose());

  test('schedules the times only when turned on and the consent is granted, '
      'with a route as the only payload', () async {
    await service.apply(settings: _on, consentGranted: true);
    final scheduled = notifications.scheduled!;
    expect(scheduled.times, [540, 1200]);
    expect(scheduled.timeZone, 'Europe/Warsaw');
    expect(scheduled.text, _text(LanguagePreference.system));
    expect(scheduled.payload, '/check-in/new');

    await service.apply(settings: _on, consentGranted: false);
    expect(notifications.scheduled, isNull, reason: 'consent withdrawn');

    await service.apply(settings: _on, consentGranted: true);
    await service.apply(
      settings: _on.copyWith(remindersEnabled: false),
      consentGranted: true,
    );
    expect(notifications.scheduled, isNull, reason: 'turned off');

    await service.apply(
      settings: _on.copyWith(reminderTimes: const []),
      consentGranted: true,
    );
    expect(notifications.scheduled, isNull, reason: 'no times');
  });

  test('the first apply cancels reminders left from an earlier run', () async {
    await service.apply(settings: const AppSettings(), consentGranted: false);
    expect(notifications.calls, ['cancel']);
  });

  test('does not reschedule for unrelated changes, but does for a new '
      'language or time zone', () async {
    await service.apply(settings: _on, consentGranted: true);
    await service.apply(
      settings: _on.copyWith(theme: ThemePreference.dark),
      consentGranted: true,
    );
    expect(notifications.calls, ['schedule']);

    await service.apply(
      settings: _on.copyWith(language: LanguagePreference.pl),
      consentGranted: true,
    );
    expect(notifications.scheduled!.text.title, 'title pl');

    clock.zone = 'Asia/Tokyo';
    await service.refresh();
    expect(notifications.scheduled!.timeZone, 'Asia/Tokyo');
    expect(notifications.calls, ['schedule', 'schedule', 'schedule']);
  });

  test('a failed schedule is reported and retried on refresh', () async {
    notifications.failSchedule = true;
    await service.apply(settings: _on, consentGranted: true);
    expect(service.issue.value, ReminderIssue.scheduleFailed);
    expect(notifications.scheduled, isNull);

    notifications.failSchedule = false;
    await service.refresh();
    expect(service.issue.value, isNull);
    expect(notifications.scheduled!.times, [540, 1200]);
  });

  test('when notifications cannot be set up, nothing is scheduled and no '
      'permission is asked', () async {
    notifications.failInitialize = true;
    await service.initialize((_) {});
    expect(service.issue.value, ReminderIssue.unavailable);

    await service.apply(settings: _on, consentGranted: true);
    expect(notifications.calls, isEmpty);
    expect(await service.requestPermission(), isFalse);
    expect(notifications.permissionRequests, 0);
    expect(await service.launchPayload(), isNull);
  });

  test('concurrent changes are applied in order', () async {
    final first = service.apply(settings: _on, consentGranted: true);
    final second = service.apply(settings: _on, consentGranted: false);
    await Future.wait([first, second]);
    expect(notifications.scheduled, isNull);
  });

  group('nextReminderAt', () {
    setUpAll(tz_data.initializeTimeZones);

    test('is later today, or tomorrow once the time has passed', () {
      final warsaw = tz.getLocation('Europe/Warsaw');
      final now = tz.TZDateTime(warsaw, 2026, 11, 28, 9, 30);
      expect(
        nextReminderAt(warsaw, 10 * 60, now: now),
        tz.TZDateTime(warsaw, 2026, 11, 28, 10),
      );
      expect(
        nextReminderAt(warsaw, 9 * 60 + 30, now: now),
        tz.TZDateTime(warsaw, 2026, 11, 29, 9, 30),
      );
      expect(
        nextReminderAt(warsaw, 0, now: tz.TZDateTime(warsaw, 2026, 12, 31, 23)),
        tz.TZDateTime(warsaw, 2027, 1, 1),
      );
    });

    test('keeps the wall-clock time across a daylight saving change', () {
      final warsaw = tz.getLocation('Europe/Warsaw');
      final next = nextReminderAt(
        warsaw,
        9 * 60,
        now: tz.TZDateTime(warsaw, 2027, 3, 27, 12),
      );
      expect((next.hour, next.minute), (9, 0));
      expect(next.timeZoneOffset, const Duration(hours: 2));
      expect(next.toUtc(), DateTime.utc(2027, 3, 28, 7));
    });
  });
}
