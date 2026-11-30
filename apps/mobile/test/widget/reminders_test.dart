import 'dart:async';

import 'package:flowwave_mobile/src/app/notification_routes.dart';
import 'package:flowwave_mobile/src/app/providers.dart';
import 'package:flowwave_mobile/src/app/router.dart';
import 'package:flowwave_mobile/src/app/routes.dart';
import 'package:flowwave_mobile/src/features/consent/domain/consent_catalog.dart';
import 'package:flowwave_mobile/src/features/consent/domain/consent_status.dart';
import 'package:flowwave_mobile/src/features/consent/presentation/consent_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/test_app.dart';

final Finder _switch = find.byKey(const ValueKey('reminders-switch'));
final Finder _accept = find.byKey(const ValueKey('reminders-consent-accept'));
final Finder _start = find.byKey(const ValueKey('start-check-in'));
const String _formIntro = 'How do you feel right now? Choose three numbers.';

Future<void> _openSettings(TestApp app, WidgetTester tester) async {
  unawaited(app.container.read(routerProvider).push(Routes.settings));
  await settle(tester);
}

Future<bool> _consentGranted(TestApp app) async => consentState(
  await app.container.read(consentRepositoryProvider).log(),
  ConsentType.notifications,
).isGranted;

Future<void> _grantConsent(TestApp app, WidgetTester tester) async {
  final grant = app.container
      .read(consentControllerProvider)
      .setGranted(ConsentType.notifications, granted: true);
  await settle(tester);
  await grant;
}

void main() {
  testWidgets('reminders are off by default and nothing is scheduled', (
    tester,
  ) async {
    final app = TestApp();
    await app.completeOnboarding();
    await app.pump(tester);
    await _openSettings(app, tester);

    expect(tester.widget<SwitchListTile>(_switch).value, isFalse);
    expect(app.notifications.scheduled, isNull);
    expect(app.notifications.permissionRequests, 0);
  });

  testWidgets('turning reminders on asks for consent first; declining '
      'changes nothing', (tester) async {
    final app = TestApp();
    await app.completeOnboarding();
    await app.pump(tester);
    await _openSettings(app, tester);

    await tapInList(tester, _switch);
    expect(find.text('Turn on reminders?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await settle(tester);

    expect(await _consentGranted(app), isFalse);
    expect(app.notifications.permissionRequests, 0);
    expect(app.notifications.scheduled, isNull);
    expect(tester.widget<SwitchListTile>(_switch).value, isFalse);
  });

  testWidgets('accepting records the consent, asks Android and schedules a '
      'daily reminder with fixed Polish text that opens the check-in', (
    tester,
  ) async {
    final app = TestApp();
    await app.completeOnboarding();
    await app.pump(tester, locale: const Locale('pl', 'PL'));
    await _openSettings(app, tester);

    expect(find.text('Przypomnienia o check-inie'), findsWidgets);
    await tapInList(tester, _switch);
    expect(find.text('Włączyć przypomnienia?'), findsOneWidget);
    await tester.tap(_accept);
    await settle(tester);

    expect(await _consentGranted(app), isTrue);
    expect(app.notifications.permissionRequests, 1);
    final scheduled = app.notifications.scheduled!;
    expect(scheduled.times, [600]);
    expect(scheduled.timeZone, 'Europe/Warsaw');
    expect(scheduled.payload, '/check-in/new');
    expect(scheduled.text.title, 'Czas na check-in');
    expect(
      scheduled.text.body,
      'Jak się teraz czujesz? To zajmie kilka sekund.',
    );
    expect(find.text('Przypomnienie o 10:00'), findsOneWidget);
    expect(tester.widget<SwitchListTile>(_switch).value, isTrue);
  });

  testWidgets('when Android blocks notifications, reminders stay off', (
    tester,
  ) async {
    final app = TestApp();
    app.notifications.permissionGranted = false;
    await app.completeOnboarding();
    await app.pump(tester);
    await _openSettings(app, tester);

    await tapInList(tester, _switch);
    await tester.tap(_accept);
    await settle(tester);

    expect(
      find.text('Notifications for FlowWave are blocked in Android settings.'),
      findsOneWidget,
    );
    expect(app.notifications.scheduled, isNull);
    expect(
      (await app.container.read(settingsRepositoryProvider).load())
          .remindersEnabled,
      isFalse,
    );
  });

  testWidgets('times can be added up to four and removed', (tester) async {
    final app = TestApp();
    await app.completeOnboarding();
    await app.pump(tester);
    await _grantConsent(app, tester);
    await app.container
        .read(settingsRepositoryProvider)
        .setReminders(enabled: true, times: [600]);
    await _openSettings(app, tester);
    expect(app.notifications.scheduled!.times, [600]);
    expect(
      find.byKey(const ValueKey('reminder-remove-600')),
      findsNothing,
      reason: 'the last time cannot be removed; turn reminders off instead',
    );

    for (final expected in [780, 960, 1140]) {
      await tapInList(tester, find.byKey(const ValueKey('reminder-add')));
      await tester.tap(find.text('OK'));
      await settle(tester);
      expect(app.notifications.scheduled!.times.last, expected);
    }
    expect(app.notifications.scheduled!.times, [600, 780, 960, 1140]);
    expect(find.byKey(const ValueKey('reminder-add')), findsNothing);

    await tapInList(tester, find.byKey(const ValueKey('reminder-remove-780')));
    expect(app.notifications.scheduled!.times, [600, 960, 1140]);
  });

  testWidgets('withdrawing the notifications consent cancels reminders; '
      'turning them off cancels too', (tester) async {
    final app = TestApp();
    await app.completeOnboarding();
    await app.pump(tester);
    await _grantConsent(app, tester);
    await app.container
        .read(settingsRepositoryProvider)
        .setReminders(enabled: true, times: [600, 1200]);
    await settle(tester);
    expect(app.notifications.scheduled!.times, [600, 1200]);

    final withdraw = app.container
        .read(consentControllerProvider)
        .setGranted(ConsentType.notifications, granted: false);
    await settle(tester);
    await withdraw;
    expect(app.notifications.scheduled, isNull);

    await _openSettings(app, tester);
    expect(tester.widget<SwitchListTile>(_switch).value, isFalse);
    expect(
      find.text('Paused: the notifications consent is withdrawn.'),
      findsOneWidget,
    );

    await _grantConsent(app, tester);
    expect(app.notifications.scheduled!.times, [600, 1200]);
    await tapInList(tester, _switch);
    expect(app.notifications.scheduled, isNull);
    expect(app.notifications.calls.last, 'cancel');
  });

  testWidgets('tapping a reminder while the app runs opens the check-in', (
    tester,
  ) async {
    final app = TestApp();
    await app.completeOnboarding();
    await app.pump(tester);
    expect(_start, findsOneWidget);

    app.notifications.tap('/check-in/new');
    await settle(tester);
    expect(find.text(_formIntro), findsOneWidget);

    await tester.pageBack();
    await settle(tester);
    expect(_start, findsOneWidget, reason: 'back returns to Today');
  });

  testWidgets('a payload that is not a known route is ignored', (tester) async {
    final app = TestApp();
    await app.completeOnboarding();
    await app.pump(tester);

    app.notifications.tap('https://example.com/check-in/new');
    await settle(tester);
    app.notifications.tap('/settings/data-privacy');
    await settle(tester);
    app.notifications.tap(null);
    await settle(tester);

    expect(find.text(_formIntro), findsNothing);
    expect(
      app.container
          .read(routerProvider)
          .routerDelegate
          .currentConfiguration
          .uri
          .path,
      Routes.today,
    );
  });

  testWidgets('a reminder that starts the app opens the check-in on top of '
      'Today', (tester) async {
    final app = TestApp();
    app.notifications.launch = '/check-in/new';
    await app.completeOnboarding();
    await app.pump(tester);

    expect(find.text(_formIntro), findsOneWidget);
    await tester.pageBack();
    await settle(tester);
    expect(_start, findsOneWidget);
  });

  testWidgets('before the welcome flow is done, a reminder opens nothing', (
    tester,
  ) async {
    final app = TestApp();
    app.notifications.launch = '/check-in/new';
    await app.pump(tester);

    expect(find.text(_formIntro), findsNothing);
    expect(find.text('Your data stays yours'), findsOneWidget);
    expect(app.container.read(pendingNotificationRouteProvider), isNull);
  });
}
