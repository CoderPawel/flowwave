import 'package:flowwave_mobile/src/app/router.dart';
import 'package:flowwave_mobile/src/app/routes.dart';
import 'package:flowwave_mobile/src/core/database/app_database.dart';
import 'package:flowwave_mobile/src/features/consent/domain/consent_catalog.dart';
import 'package:flowwave_mobile/src/features/health_connect/domain/health_connect_platform.dart';
import 'package:flowwave_mobile/src/features/health_connect/domain/health_metric.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_health_connect.dart';
import '../support/test_app.dart';

Finder _key(String key) => find.byKey(ValueKey(key));

Finder _subtitle(String tileKey, String text) =>
    find.descendant(of: _key(tileKey), matching: find.text(text));

Future<void> _meetsGuidelines(WidgetTester tester) async {
  await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  await expectLater(tester, meetsGuideline(textContrastGuideline));
}

/// A returning user on the Health Connect screen.
Future<TestApp> _openScreen(
  WidgetTester tester, {
  void Function(FakeHealthConnect hc)? arrange,
}) async {
  final app = TestApp();
  arrange?.call(app.healthConnect);
  await app.completeOnboarding();
  await app.pump(tester);
  app.container.read(routerProvider).go(Routes.settings);
  await settle(tester);
  await tapInList(tester, find.text('Health Connect'));
  return app;
}

/// Connects through the explanation sheet and Health Connect's dialog.
Future<void> _connect(WidgetTester tester) async {
  await tapInList(tester, _key('health-connect'));
  expect(find.text('What FlowWave reads'), findsOneWidget);
  await tester.ensureVisible(_key('health-connect-continue'));
  await settle(tester);
  await tester.tap(_key('health-connect-continue'));
  await settle(tester);
}

void _addData(FakeHealthConnect hc) {
  hc.addSteps(
    FakeSteps(
      'steps-1',
      'com.xiaomi.wearable',
      DateTime.utc(2026, 11, 28, 7, 10),
      DateTime.utc(2026, 11, 28, 7, 40),
      4321,
    ),
  );
  hc.put(
    HealthMetric.restingHeartRate,
    HealthConnectRestingHeartRate(
      id: 'resting-1',
      origin: 'com.xiaomi.wearable',
      lastModified: DateTime.utc(2026, 11, 28, 7),
      time: DateTime.utc(2026, 11, 28, 6),
      offsetSeconds: 3600,
      bpm: 47,
    ),
  );
}

void main() {
  testWidgets('without Health Connect the screen offers the install and '
      'lists every type as unavailable', (tester) async {
    final app = await _openScreen(
      tester,
      arrange: (hc) =>
          hc.availabilityValue = HealthConnectAvailability.notInstalled,
    );

    expect(find.text('Health Connect is not installed'), findsOneWidget);
    expect(_key('health-connect'), findsNothing);
    for (final metric in HealthMetric.values) {
      final tile = 'health-metric-${metric.channelType}';
      await tester.scrollUntilVisible(_key(tile), 200);
      expect(
        _subtitle(tile, 'Health Connect is not available'),
        findsOneWidget,
      );
    }
    await tester.scrollUntilVisible(_key('health-install'), -200);
    await tester.tap(_key('health-install'));
    await settle(tester);
    expect(app.healthConnect.storeOpened, isTrue);
  });

  testWidgets('an outdated Health Connect offers the update', (tester) async {
    final app = await _openScreen(
      tester,
      arrange: (hc) =>
          hc.availabilityValue = HealthConnectAvailability.updateRequired,
    );

    expect(find.text('Health Connect needs an update'), findsOneWidget);
    await tester.tap(_key('health-update'));
    await settle(tester);
    expect(app.healthConnect.storeOpened, isTrue);
  });

  testWidgets('connecting explains each type, records consent for the types '
      'allowed, imports and shows the last sync and each type', (tester) async {
    final app = await _openScreen(
      tester,
      arrange: (hc) {
        _addData(hc);
        hc.refuseOnRequest.add(HealthMetric.heartRate.permission);
      },
    );
    expect(find.text('Not connected'), findsOneWidget);

    await _connect(tester);

    expect(find.text('Connected. The first import has run.'), findsOneWidget);
    expect(app.healthConnect.requests.single, allHealthPermissions());
    expect(find.text('Connected'), findsOneWidget);
    expect(_key('health-last-sync'), findsOneWidget);
    expect(find.text('Not synced yet'), findsNothing);
    final consent = (await app.db.select(app.db.consentDecisions).get()).last;
    expect(consent.consentType, 'health_data');
    expect(consent.sourceId, healthConnectSourceId);
    expect(consent.scopes, isNot(contains('heart_rate')));
    expect(consent.scopes, contains('steps'));

    await tester.scrollUntilVisible(_key('health-metric-steps'), 200);
    expect(
      find.descendant(
        of: _key('health-metric-steps'),
        matching: find.textContaining('com.xiaomi.wearable'),
      ),
      findsOneWidget,
    );
    await tester.scrollUntilVisible(_key('health-metric-heart_rate'), 200);
    expect(
      _subtitle('health-metric-heart_rate', 'Not allowed in FlowWave'),
      findsOneWidget,
    );
    await tester.scrollUntilVisible(_key('health-metric-sleep'), 200);
    expect(
      _subtitle(
        'health-metric-sleep',
        'Reading · no data in the imported period',
      ),
      findsOneWidget,
    );
    for (final unused in UnusedHealthMetric.values) {
      await tester.scrollUntilVisible(
        _key('health-unused-${unused.name}'),
        200,
      );
      expect(
        _subtitle('health-unused-${unused.name}', 'Not used by FlowWave yet'),
        findsOneWidget,
      );
    }
  });

  testWidgets('a type switched off in Health Connect is reported on sync and '
      'no longer read', (tester) async {
    final app = await _openScreen(tester, arrange: _addData);
    await _connect(tester);

    app.healthConnect.granted.remove(HealthMetric.steps.permission);
    await tapInList(tester, _key('health-sync-now'));

    expect(
      find.text('Switched off in Health Connect, no longer read: Steps'),
      findsOneWidget,
    );
    await tester.scrollUntilVisible(_key('health-metric-steps'), 200);
    expect(
      _subtitle('health-metric-steps', 'Not allowed in FlowWave'),
      findsOneWidget,
    );
  });

  testWidgets('sync now reports what changed', (tester) async {
    final app = await _openScreen(tester);
    await _connect(tester);

    _addData(app.healthConnect);
    await tapInList(tester, _key('health-sync-now'));

    expect(find.text('2 changes imported.'), findsOneWidget);
    await tapInList(tester, _key('health-sync-now'));
    expect(find.text('Up to date.'), findsOneWidget);
  });

  testWidgets('disconnecting can delete the imported data', (tester) async {
    final app = await _openScreen(tester, arrange: _addData);
    await _connect(tester);
    expect(await app.db.select(app.db.healthRecords).get(), isNotEmpty);

    await tapInList(tester, _key('health-disconnect'));
    await tester.tap(_key('health-disconnect-delete'));
    await settle(tester);
    await tester.tap(_key('health-disconnect-confirm'));
    await settle(tester);

    expect(
      find.text('Disconnected and imported data deleted.'),
      findsOneWidget,
    );
    await tester.scrollUntilVisible(find.text('Not connected'), -200);
    expect(find.text('Not connected'), findsOneWidget);
    expect(app.healthConnect.revoked, isTrue);
    expect(await app.db.select(app.db.healthRecords).get(), isEmpty);
  });

  testWidgets('diagnostics show the import state without health values, '
      'tokens or record IDs', (tester) async {
    final app = await _openScreen(tester, arrange: _addData);
    await _connect(tester);

    await tester.tap(_key('health-diagnostics'));
    await settle(tester);

    expect(find.text('Health Connect diagnostics'), findsOneWidget);
    final texts = [
      for (final widget in tester.widgetList<Text>(find.byType(Text)))
        widget.data ?? widget.textSpan?.toPlainText() ?? '',
    ].join('\n');
    expect(texts, isNot(contains('4321')));
    expect(texts, isNot(contains('47')));
    expect(texts, isNot(contains('token-')));
    expect(texts, isNot(contains('resting-1')));
    expect(texts, isNot(contains('steps-1')));

    final readsBefore = app.healthConnect.readCalls;
    await tapInList(tester, _key('health-read-again'));
    expect(find.text('Up to date.'), findsOneWidget);
    expect(app.healthConnect.readCalls, greaterThan(readsBefore));
  });

  testWidgets('Health Connect screens meet the accessibility guidelines', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final app = await _openScreen(tester, arrange: _addData);
    await _meetsGuidelines(tester);
    await _connect(tester);
    await _meetsGuidelines(tester);
    await tester.tap(_key('health-diagnostics'));
    await settle(tester);
    await _meetsGuidelines(tester);
    app.container.read(routerProvider).go(Routes.healthConnectRationale);
    await settle(tester);
    expect(find.text('Health Connect and your privacy'), findsOneWidget);
    await _meetsGuidelines(tester);
    handle.dispose();
  });

  testWidgets("Health Connect's privacy link opens the rationale, even "
      'before onboarding', (tester) async {
    final app = TestApp();
    app.healthConnect.pendingLaunchAction = 'show_permissions_rationale';
    await app.pump(tester);

    expect(find.text('Health Connect and your privacy'), findsOneWidget);
    final notRead = find.text(
      'Calories, distance, heart rate variability and oxygen saturation '
      'are not read.',
    );
    await tester.scrollUntilVisible(notRead, 200);
    expect(
      find.text(
        'Calories, distance, heart rate variability and oxygen saturation '
        'are not read.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('sleep can be logged by hand in two taps from Today', (
    tester,
  ) async {
    final app = TestApp();
    await app.completeOnboarding();
    await app.pump(tester);

    await tapInList(tester, _key('quick-log-sleep'));
    expect(find.text("Last night's sleep"), findsOneWidget);
    await tester.tap(_key('life-event-save'));
    await settle(tester);
    expect(find.text('Saved: Sleep'), findsOneWidget);

    final rows = await app.db.select(app.db.lifeEvents).get();
    final LifeEventRow sleep = rows.single;
    expect(sleep.type, 'sleep');
    expect(sleep.startAtUtc, DateTime.utc(2026, 11, 27, 22));
    expect(sleep.endAtUtc, DateTime.utc(2026, 11, 28, 6));
    expect(sleep.startTimeZone, 'Europe/Warsaw');
  });
}
