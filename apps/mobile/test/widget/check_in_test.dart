import 'dart:async';
import 'dart:io';

import 'package:flowwave_mobile/src/app/providers.dart';
import 'package:flowwave_mobile/src/app/router.dart';
import 'package:flowwave_mobile/src/app/routes.dart';
import 'package:flowwave_mobile/src/core/database/app_database.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart'
    show ButtonStyleButton, ListView, SnackBar;

import '../support/fake_http_adapter.dart';
import '../support/test_app.dart';

Finder _scale(String scale, int value) => find.byKey(ValueKey('$scale-$value'));
final Finder _save = find.byKey(const ValueKey('check-in-save'));
final Finder _start = find.byKey(const ValueKey('start-check-in'));

/// The whole primary check-in: one tap to open, then energy, focus, overload
/// and Save.
Future<void> _checkIn(
  WidgetTester tester, {
  int energy = 7,
  int focus = 5,
  int overload = 3,
}) async {
  await tester.tap(_start.first);
  await settle(tester);
  await _tapInForm(tester, _scale('energy', energy));
  await _tapInForm(tester, _scale('focus', focus));
  await _tapInForm(tester, _scale('overload', overload));
  await tester.tap(_save);
  await settle(tester);
}

/// Like `tapInList`, for the form, whose note field is a second scrollable.
Future<void> _tapInForm(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    200,
    scrollable: find
        .descendant(
          of: find.byType(ListView),
          matching: find.byType(Scrollable),
        )
        .first,
  );
  await tester.ensureVisible(finder);
  await settle(tester);
  await tester.tap(finder);
  await settle(tester);
}

Future<List<CheckInRow>> _rows(TestApp app) =>
    app.db.select(app.db.checkIns).get();

void main() {
  testWidgets('from Today: one tap opens the form, four taps save it '
      'offline, with visible feedback', (tester) async {
    final app = TestApp();
    await app.completeOnboarding();
    await app.pump(tester);

    var taps = 0;
    await tester.tap(_start);
    taps++;
    await settle(tester);
    expect(
      find.text('How do you feel right now? Choose three numbers.'),
      findsOneWidget,
    );
    expect(
      tester.widget<ButtonStyleButton>(_save).enabled,
      isFalse,
      reason: 'nothing is preselected',
    );

    await _tapInForm(tester, _scale('energy', 7));
    await _tapInForm(tester, _scale('focus', 5));
    await _tapInForm(tester, _scale('overload', 3));
    await tester.tap(_save);
    taps += 4;
    await settle(tester);

    expect(taps, 5, reason: 'open plus four taps');
    expect(
      find.descendant(
        of: find.byType(SnackBar),
        matching: find.text('Check-in saved.'),
      ),
      findsOneWidget,
    );
    expect(
      find.text('Energy 7 · Focus 5 · Overload 3'),
      findsOneWidget,
      reason: 'back on Today, the card shows the check-in',
    );
    final row = (await _rows(app)).single;
    expect(row.recordedTimeZone, 'Europe/Warsaw');
    expect(row.recordedUtcOffsetMinutes, 60);
    expect(row.moodLevel, isNull);
    expect(
      await app.db.select(app.db.outboxOperations).get(),
      isEmpty,
      reason: 'signed out: saved on the phone only',
    );
  });

  testWidgets('Save stays disabled until the three main values are chosen', (
    tester,
  ) async {
    final app = TestApp();
    await app.completeOnboarding();
    await app.pump(tester);
    await tester.tap(_start);
    await settle(tester);

    expect(
      find.text('To save, choose energy, focus and overload.'),
      findsOneWidget,
    );
    await _tapInForm(tester, _scale('energy', 4));
    await _tapInForm(tester, _scale('focus', 4));
    await tester.tap(_save);
    await settle(tester);
    expect(await _rows(app), isEmpty);
    await _tapInForm(tester, _scale('overload', 4));
    expect(
      find.text('To save, choose energy, focus and overload.'),
      findsNothing,
    );
  });

  testWidgets('a second check-in within 15 minutes edits the first instead '
      'of adding a duplicate', (tester) async {
    final app = TestApp();
    await app.completeOnboarding();
    await app.pump(tester);
    await _checkIn(tester);

    app.clock.advance(const Duration(minutes: 5));
    await tester.tap(_start);
    await settle(tester);
    expect(find.text('Edit check-in'), findsOneWidget);
    expect(find.textContaining('is still open'), findsOneWidget);
    expect(find.text('You can change it until 10:15.'), findsOneWidget);

    await tester.tap(_save);
    await settle(tester);
    expect(find.text('Nothing changed.'), findsOneWidget);
    expect((await _rows(app)).single.version, 1);

    await tester.tap(_start);
    await settle(tester);
    await _tapInForm(tester, _scale('energy', 2));
    await tester.tap(_save);
    await settle(tester);
    expect(find.text('Changes saved.'), findsOneWidget);
    final row = (await _rows(app)).single;
    expect(row.version, 2);
    expect(row.energyLevel, 2);
  });

  testWidgets('the Edit action of the confirmation opens the check-in', (
    tester,
  ) async {
    final app = TestApp();
    await app.completeOnboarding();
    await app.pump(tester);
    await _checkIn(tester);

    await tester.tap(find.text('Edit').first);
    await settle(tester);
    expect(find.text('Edit check-in'), findsOneWidget);
  });

  testWidgets('after 15 minutes a check-in can no longer be changed', (
    tester,
  ) async {
    final app = TestApp();
    await app.completeOnboarding();
    await app.pump(tester);
    await _checkIn(tester);
    final id = (await _rows(app)).single.id;

    app.clock.advance(const Duration(minutes: 16));
    unawaited(app.container.read(routerProvider).push(Routes.editCheckIn(id)));
    await settle(tester);

    expect(find.textContaining('can no longer be changed'), findsOneWidget);
    await tester.tap(_scale('energy', 1));
    await tester.tap(_save);
    await settle(tester);
    expect((await _rows(app)).single.energyLevel, 7);

    app.container.read(routerProvider).go(Routes.today);
    await settle(tester);
    await tester.tap(_start);
    await settle(tester);
    expect(find.text('Check-in'), findsWidgets);
    expect(
      find.text('Edit check-in'),
      findsNothing,
      reason: 'a new check-in starts once the last one is closed',
    );
  });

  testWidgets('optional values and the note; tapping a value again clears it', (
    tester,
  ) async {
    final app = TestApp();
    await app.completeOnboarding();
    await app.pump(tester);
    await tester.tap(_start);
    await settle(tester);
    await _tapInForm(tester, _scale('energy', 6));
    await _tapInForm(tester, _scale('focus', 6));
    await _tapInForm(tester, _scale('overload', 6));
    await _tapInForm(tester, find.text('More (optional)'));
    await _tapInForm(tester, _scale('mood', 4));
    await _tapInForm(tester, _scale('mood', 4));
    await _tapInForm(tester, _scale('stress', 2));
    await tester.ensureVisible(find.byKey(const ValueKey('check-in-note')));
    await tester.enterText(
      find.byKey(const ValueKey('check-in-note')),
      '  Długi dzień  ',
    );
    await tester.tap(_save);
    await settle(tester);

    final row = (await _rows(app)).single;
    expect(row.moodLevel, isNull, reason: 'cleared, so skipped');
    expect(row.stressLevel, 2);
    expect(row.sleepinessLevel, isNull);
    expect(row.note, 'Długi dzień');
  });

  testWidgets('signed in: uploaded with the time zone; offline uploads are '
      'retried', (tester) async {
    final app = TestApp();
    await app.completeOnboarding();
    await app.signIn();
    var online = false;
    app.server.handler = (request) {
      if (request.path == '/v1/sync/batch') {
        if (!online) throw const SocketException('offline');
        return batchResponse(request);
      }
      return const FakeResponse(500);
    };
    await app.pump(tester);
    await _checkIn(tester);

    final row = (await _rows(app)).single;
    expect(row.syncedVersion, isNull);
    final first = app.server.requests.lastWhere(
      (r) => r.path == '/v1/sync/batch',
    );
    expect(first.authorization, 'Bearer fwat_access1');
    final operation = batchOperations(first).single;
    expect(operation['operationId'], row.id);
    expect(operation['kind'], 'check_in');
    expect((operation['payload']! as Map)['recordedAt'], {
      'utc': '2026-11-28T09:00:00.000Z',
      'timeZone': 'Europe/Warsaw',
      'utcOffsetMinutes': 60,
    });

    online = true;
    final synced = app.container.read(syncSchedulerProvider).syncNow();
    await settle(tester);
    await synced;
    expect((await _rows(app)).single.syncedVersion, 1);
    expect(
      app.server.requests.where((r) => r.path == '/v1/sync/batch'),
      hasLength(2),
    );
    expect(await app.db.select(app.db.outboxOperations).get(), isEmpty);
  });

  testWidgets('signing out removes check-ins from the phone', (tester) async {
    final app = TestApp();
    await app.completeOnboarding();
    await app.signIn();
    app.server.handler = (request) => request.path == '/v1/auth/logout'
        ? const FakeResponse.empty()
        : FakeResponse.json({'outcome': 'created'}, status: 201);
    await app.pump(tester);
    await _checkIn(tester);
    expect(await _rows(app), hasLength(1));

    final signedOut = app.container.read(authSessionProvider).signOut();
    await settle(tester);
    await signedOut;
    expect(await _rows(app), isEmpty);
  });

  testWidgets('Polish labels for every scale and button', (tester) async {
    final handle = tester.ensureSemantics();
    final app = TestApp();
    await app.completeOnboarding();
    await app.pump(tester, locale: const Locale('pl'));

    expect(find.text('Zrób check-in'), findsOneWidget);
    await tester.tap(_start);
    await settle(tester);
    expect(
      find.text('Jak się teraz czujesz? Wybierz trzy liczby.'),
      findsOneWidget,
    );
    expect(find.text('Energia'), findsOneWidget);
    expect(find.text('Skupienie'), findsOneWidget);
    expect(find.text('Przeciążenie'), findsOneWidget);
    expect(find.text('Zapisz'), findsOneWidget);
    expect(find.bySemanticsLabel('Energia: 7 z 10'), findsOneWidget);
    expect(
      find.bySemanticsLabel('Energia: 1 z 10, wyczerpanie'),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel('Skupienie: 10 z 10, pełne skupienie'),
      findsOneWidget,
    );

    await _tapInForm(tester, _scale('energy', 7));
    expect(
      tester.getSemantics(_scale('energy', 7)),
      isSemantics(
        label: 'Energia: 7 z 10',
        isButton: true,
        isSelected: true,
        isInMutuallyExclusiveGroup: true,
        hasTapAction: true,
      ),
    );

    await _tapInForm(tester, find.text('Więcej (opcjonalnie)'));
    expect(
      find.bySemanticsLabel('Nastrój: 5 z 5, bardzo dobry'),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel('Senność: 1 z 5, pełna czujność'),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel('Stres: 5 z 5, bardzo duży'), findsOneWidget);
    expect(find.text('Notatka'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('the form meets tap target, label and contrast guidelines', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final app = TestApp();
    await app.completeOnboarding();
    await app.pump(tester);
    await tester.tap(_start);
    await settle(tester);
    await _tapInForm(tester, _scale('energy', 7));

    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    expect(
      tester.getSize(_scale('energy', 7)).height,
      greaterThanOrEqualTo(56),
    );
    handle.dispose();
  });
}
