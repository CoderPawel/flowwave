import 'package:flowwave_mobile/src/app/providers.dart';
import 'package:flowwave_mobile/src/app/router.dart';
import 'package:flowwave_mobile/src/app/routes.dart';
import 'package:flowwave_mobile/src/features/consent/domain/consent_catalog.dart';
import 'package:flowwave_mobile/src/features/consent/domain/consent_status.dart';
import 'package:flowwave_mobile/src/features/consent/presentation/consent_controller.dart';
import 'package:flowwave_mobile/src/features/device_usage/domain/device_usage_service.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_app.dart';

Finder _key(String key) => find.byKey(ValueKey(key));

Future<void> _meetsGuidelines(WidgetTester tester) async {
  await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  await expectLater(tester, meetsGuideline(textContrastGuideline));
}

Future<TestApp> _start(WidgetTester tester, {Locale? locale}) async {
  final app = TestApp();
  await app.completeOnboarding();
  await app.pump(tester, locale: locale);
  return app;
}

Future<void> _openScreen(WidgetTester tester, TestApp app) async {
  app.container.read(routerProvider).go(Routes.settings);
  await settle(tester);
  await tapInList(tester, _key('settings-device-usage'));
}

/// Allowed in FlowWave two hours ago, with usage access in Android and ten
/// minutes of chat at 9:40.
Future<void> _allowedWithAccess(WidgetTester tester, TestApp app) async {
  await app.container
      .read(consentControllerProvider)
      .setGranted(ConsentType.deviceUsage, granted: true);
  await settle(tester);
  app.usageStats
    ..access = true
    ..session(
      'com.whatsapp',
      DateTime.utc(2026, 11, 28, 9, 40),
      DateTime.utc(2026, 11, 28, 9, 50),
    );
  app.clock.advance(const Duration(hours: 2));
}

Future<void> _returnToApp(WidgetTester tester) async {
  tester.binding
    ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
    ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
  await settle(tester);
}

Future<ConsentSubjectState> _consent(TestApp app) async => consentState(
  await app.container.read(consentRepositoryProvider).log(),
  ConsentType.deviceUsage,
);

void main() {
  testWidgets('before allowing, the screen explains what is measured and '
      'what is never collected', (tester) async {
    final handle = tester.ensureSemantics();
    final app = await _start(tester);
    await _openScreen(tester, app);

    expect(find.text('Phone usage'), findsWidgets);
    expect(find.text('What is measured'), findsOneWidget);
    expect(find.textContaining('app names are never stored'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Never collected'), 200);
    expect(find.textContaining('notification contents'), findsOneWidget);
    await tester.scrollUntilVisible(_key('device-usage-allow'), 200);
    expect(
      tester.widget<Text>(_key('device-usage-status')).data,
      'Not measured',
    );
    expect(app.usageStats.settingsOpened, 0);
    expect((await _consent(app)).status, ConsentStatus.notAsked);
    await _meetsGuidelines(tester);
    handle.dispose();
  });

  testWidgets('allowing records the consent, opens usage access settings and '
      'shows the missing-permission state until access is granted', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final app = await _start(tester);
    await _openScreen(tester, app);

    await tapInList(tester, _key('device-usage-allow'));

    expect((await _consent(app)).isGranted, isTrue);
    expect(app.usageStats.settingsOpened, 1);
    expect(app.usageStats.scheduled, isTrue);
    await tester.scrollUntilVisible(find.text('Usage access is off'), -200);
    expect(find.textContaining('recorded as not measured'), findsOneWidget);
    await _meetsGuidelines(tester);

    await tapInList(tester, _key('device-usage-open-settings'));
    expect(app.usageStats.settingsOpened, 2);

    app.usageStats.access = true;
    await _returnToApp(tester);

    await tester.scrollUntilVisible(find.text('Measuring'), -200);
    expect(find.textContaining('Last measured'), findsOneWidget);
    expect(_key('device-usage-update'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('without usage access settings on the phone, the user is told', (
    tester,
  ) async {
    final app = await _start(tester);
    app.usageStats.settingsAvailable = false;
    await _openScreen(tester, app);

    await tapInList(tester, _key('device-usage-allow'));

    expect(
      find.text('This phone has no usage access settings.'),
      findsOneWidget,
    );
  });

  testWidgets('update now measures and shows how many half hours are stored', (
    tester,
  ) async {
    final app = await _start(tester);
    await _allowedWithAccess(tester, app);
    await _openScreen(tester, app);

    await tapInList(tester, _key('device-usage-update'));

    expect(find.text('Updated.'), findsOneWidget);
    expect(
      find.text('Half hours measured: 4. Not measured: 0.'),
      findsOneWidget,
    );
    final stored = await app.container
        .read(deviceUsageStoreProvider)
        .inRange(DateTime.utc(2026, 11, 28), DateTime.utc(2026, 11, 29));
    expect(stored[1].measurement!.screenOnSeconds, 600);
  });

  testWidgets('stopping with deletion withdraws the consent, cancels the job '
      'and deletes the buckets', (tester) async {
    final app = await _start(tester);
    await _allowedWithAccess(tester, app);
    await _openScreen(tester, app);
    await tapInList(tester, _key('device-usage-update'));

    await tapInList(tester, _key('device-usage-stop'));
    expect(find.text('Stop measuring phone usage?'), findsOneWidget);
    await tester.tap(_key('device-usage-stop-delete'));
    await settle(tester);
    await tester.tap(_key('device-usage-stop-confirm'));
    await settle(tester);

    expect(
      find.text('Measuring stopped and the data deleted.'),
      findsOneWidget,
    );
    final consent = await _consent(app);
    expect(consent.status, ConsentStatus.revoked);
    expect(consent.latest!.deleteCollectedData, isTrue);
    expect(app.usageStats.scheduled, isFalse);
    final stored = await app.container
        .read(deviceUsageStoreProvider)
        .inRange(DateTime.utc(2026, 11, 28), DateTime.utc(2026, 11, 29));
    expect(stored, isEmpty);
    await tester.scrollUntilVisible(_key('device-usage-allow'), 200);
    expect(find.text('Not measured'), findsOneWidget);
  });

  testWidgets('the background job asks the running app to collect', (
    tester,
  ) async {
    final app = await _start(tester);
    await _allowedWithAccess(tester, app);

    final run = app.usageStats.collectHandler!();
    await settle(tester);
    await run;

    final state = await app.container.read(deviceUsageStoreProvider).state();
    expect(state.lastSuccessAt, app.clock.current);
    expect(app.usageStats.queries, isNotEmpty);
  });

  testWidgets('switching phone usage off in Data and privacy asks whether to '
      'delete the data', (tester) async {
    final app = await _start(tester);
    app.container.read(routerProvider).go(Routes.dataPrivacy);
    await settle(tester);
    final toggle = _key('consent-device_usage');
    await tester.scrollUntilVisible(toggle, 200);

    await tester.tap(toggle);
    await settle(tester);
    expect((await _consent(app)).isGranted, isTrue);
    expect(app.usageStats.scheduled, isTrue);

    await tester.tap(toggle);
    await settle(tester);
    expect(find.text('Stop measuring phone usage?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await settle(tester);
    expect((await _consent(app)).isGranted, isTrue);

    await tester.tap(toggle);
    await settle(tester);
    await tester.tap(_key('device-usage-stop-confirm'));
    await settle(tester);
    final consent = await _consent(app);
    expect(consent.status, ConsentStatus.revoked);
    expect(consent.latest!.deleteCollectedData, isNull);
    expect(app.usageStats.scheduled, isFalse);
  });

  testWidgets('the screen is translated into Polish', (tester) async {
    final app = await _start(tester, locale: const Locale('pl'));
    await _openScreen(tester, app);

    expect(find.text('Korzystanie z telefonu'), findsWidgets);
    expect(find.text('Co jest mierzone'), findsOneWidget);
    await tester.scrollUntilVisible(_key('device-usage-allow'), 200);
    expect(find.text('Zezwól i otwórz ustawienia'), findsOneWidget);
  });

  test('the resume interval is half an hour', () {
    expect(usageResumeCollectInterval, const Duration(minutes: 30));
  });
}
