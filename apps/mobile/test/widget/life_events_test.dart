import 'dart:async';
import 'dart:io';

import 'package:flowwave_mobile/src/app/providers.dart';
import 'package:flowwave_mobile/src/core/database/app_database.dart';
import 'package:flowwave_mobile/src/features/life_events/domain/life_event.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Dialog;

import '../support/fake_http_adapter.dart';
import '../support/test_app.dart';

Finder _type(LifeEventType type) =>
    find.byKey(ValueKey('quick-log-${type.name}'));
Finder _choice(LifeEventType type, String choice) =>
    find.byKey(ValueKey('quick-choice-${type.name}-$choice'));
final Finder _focus = find.byKey(const ValueKey('focus-toggle'));
Finder _recent(int index) => find.byKey(ValueKey('recent-choice-$index'));

Future<List<LifeEventRow>> _rows(TestApp app) =>
    app.db.select(app.db.lifeEvents).get();

/// Opens [type]'s choices and picks [choice]: the two taps of a quick log.
Future<int> _quickLog(
  WidgetTester tester,
  LifeEventType type,
  String choice,
) async {
  await tapInList(tester, _type(type));
  await tester.tap(_choice(type, choice));
  await settle(tester);
  return 2;
}

Future<void> _openEditor(WidgetTester tester, LifeEventRow row) =>
    tapInList(tester, find.byKey(ValueKey('life-event-${row.id}')));

/// Waits for an action that the test started without awaiting, such as a
/// sync run, while letting the widget tree pump.
Future<T> _finish<T>(WidgetTester tester, Future<T> future) async {
  await settle(tester);
  return future;
}

void main() {
  testWidgets('every common event takes two taps from Today, is saved '
      'offline now with the time zone, and is confirmed', (tester) async {
    final app = TestApp();
    await app.completeOnboarding();
    await app.pump(tester);

    final cases = [
      (LifeEventType.meal, 'large', 'Saved: Heavy meal'),
      (LifeEventType.caffeine, 'coffee', 'Saved: Coffee'),
      (LifeEventType.exercise, 'hard', 'Saved: Intense exercise · 30 min'),
      (LifeEventType.rest, 'walk', 'Saved: Walk · 20 min'),
    ];
    for (final (type, choice, message) in cases) {
      final taps = await _quickLog(tester, type, choice);
      expect(taps, 2);
      expect(find.text(message), findsOneWidget, reason: type.name);
    }

    final rows = await _rows(app);
    expect(rows, hasLength(4));
    final walk = rows.singleWhere((r) => r.choice == 'walk');
    expect(walk.endAtUtc, DateTime.utc(2026, 11, 28, 9));
    expect(walk.startAtUtc, DateTime.utc(2026, 11, 28, 8, 40));
    expect(walk.startTimeZone, 'Europe/Warsaw');
    expect(walk.startUtcOffsetMinutes, 60);
    final coffee = rows.singleWhere((r) => r.type == 'caffeine');
    expect(coffee.amount, isNull, reason: 'the amount was not given');
    expect(
      await app.db.select(app.db.outboxOperations).get(),
      isEmpty,
      reason: 'nothing is uploaded without an account',
    );
    final meal = rows.singleWhere((r) => r.type == 'meal');
    expect(
      find.descendant(
        of: find.byKey(ValueKey('life-event-${meal.id}')),
        matching: find.text('Heavy meal'),
      ),
      findsOneWidget,
      reason: "today's list",
    );
  });

  testWidgets('caffeine can take an optional amount in the same sheet', (
    tester,
  ) async {
    final app = TestApp();
    await app.completeOnboarding();
    await app.pump(tester);

    await tapInList(tester, _type(LifeEventType.caffeine));
    await tester.tap(find.byKey(const ValueKey('quick-amount-large')));
    await settle(tester);
    await tester.tap(_choice(LifeEventType.caffeine, 'tea'));
    await settle(tester);

    final row = (await _rows(app)).single;
    expect([row.choice, row.amount], ['tea', 'large']);
  });

  testWidgets('recent choices come first and log the same again in one tap', (
    tester,
  ) async {
    final app = TestApp();
    await app.completeOnboarding();
    await app.pump(tester);
    expect(_recent(0), findsNothing);

    await _quickLog(tester, LifeEventType.rest, 'nap');
    app.clock.advance(const Duration(minutes: 5));
    await _quickLog(tester, LifeEventType.caffeine, 'coffee');

    expect(find.text('Coffee'), findsWidgets);
    final first = find.descendant(
      of: _recent(0),
      matching: find.text('Coffee'),
    );
    expect(first, findsOneWidget, reason: 'the newest choice is first');
    expect(
      find.descendant(of: _recent(1), matching: find.text('Nap · 20 min')),
      findsOneWidget,
    );
    expect(
      tester.getTopLeft(_recent(0)).dy,
      lessThan(tester.getTopLeft(_type(LifeEventType.meal)).dy),
      reason: 'recent choices are shown above the type buttons',
    );

    app.clock.advance(const Duration(minutes: 30));
    await tapInList(tester, _recent(1));
    final naps = (await _rows(app)).where((r) => r.choice == 'nap').toList();
    expect(naps, hasLength(2));
  });

  testWidgets('Undo right after a quick log removes the event', (tester) async {
    final app = TestApp();
    await app.completeOnboarding();
    await app.pump(tester);

    await _quickLog(tester, LifeEventType.meal, 'small');
    expect(await _rows(app), hasLength(1));
    await tester.tap(find.text('Undo'));
    await settle(tester);
    expect(await _rows(app), isEmpty);
    expect(find.text('Nothing logged yet today.'), findsOneWidget);
  });

  testWidgets('a focus session starts with one tap and stops with one tap', (
    tester,
  ) async {
    final app = TestApp();
    await app.completeOnboarding();
    await app.pump(tester);

    await tapInList(tester, _focus);
    expect(find.text('Focus session started.'), findsOneWidget);
    expect(find.text('Focus session since 10:00'), findsOneWidget);
    final running = (await _rows(app)).single;
    expect(running.endAtUtc, isNull);

    app.clock.advance(const Duration(minutes: 50));
    await tapInList(tester, _focus);
    expect(find.text('Focus session saved: 50 min.'), findsOneWidget);
    expect(find.text('Start focus session'), findsOneWidget);
    final stopped = (await _rows(app)).single;
    expect(stopped.endAtUtc, DateTime.utc(2026, 11, 28, 9, 50));
    expect(stopped.version, 2);
  });

  testWidgets('an event opens from the list and every field can be edited', (
    tester,
  ) async {
    final app = TestApp();
    await app.completeOnboarding();
    await app.pump(tester);
    await _quickLog(tester, LifeEventType.rest, 'walk');
    final row = (await _rows(app)).single;

    await _openEditor(tester, row);
    expect(find.text('Edit event'), findsOneWidget);
    expect(find.text('20 min'), findsOneWidget);
    for (final key in [
      'life-event-choice-nap',
      'life-event-longer',
      'life-event-longer',
    ]) {
      await tester.tap(find.byKey(ValueKey(key)));
      await settle(tester);
    }
    expect(find.text('30 min'), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('life-event-note')),
      '  po obiedzie ',
    );
    await tester.tap(find.byKey(const ValueKey('life-event-save')));
    await settle(tester);

    expect(find.text('Changes saved.'), findsOneWidget);
    final edited = (await _rows(app)).single;
    expect(edited.version, 2);
    expect(edited.choice, 'nap');
    expect(edited.note, 'po obiedzie');
    expect(edited.endAtUtc, row.endAtUtc, reason: 'the end stays');
    expect(edited.startAtUtc, DateTime.utc(2026, 11, 28, 8, 30));
    expect(find.text('Nap'), findsWidgets);
  });

  testWidgets('the editor refuses a time in the future', (tester) async {
    final app = TestApp();
    await app.completeOnboarding();
    await app.pump(tester);
    await _quickLog(tester, LifeEventType.caffeine, 'coffee');
    final row = (await _rows(app)).single;
    await _openEditor(tester, row);

    await tester.tap(find.byKey(const ValueKey('life-event-anchor-time')));
    await settle(tester);
    await tester.tap(find.byTooltip('Switch to text input mode'));
    await settle(tester);
    final fields = find.descendant(
      of: find.byType(Dialog),
      matching: find.byType(EditableText),
    );
    await tester.enterText(fields.at(0), '11');
    await tester.enterText(fields.at(1), '30');
    await tester.tap(find.text('OK'));
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('life-event-save')));
    await settle(tester);

    expect(find.text("The time can't be in the future."), findsOneWidget);
    expect((await _rows(app)).single.version, 1);
  });

  testWidgets('Delete in the editor, then Undo, brings the event back', (
    tester,
  ) async {
    final app = TestApp();
    await app.completeOnboarding();
    await app.pump(tester);
    await _quickLog(tester, LifeEventType.exercise, 'moderate');
    final row = (await _rows(app)).single;

    await _openEditor(tester, row);
    await tester.tap(find.byKey(const ValueKey('life-event-delete')));
    await settle(tester);
    expect(find.text('Deleted: Moderate exercise'), findsOneWidget);
    expect(find.text('Nothing logged yet today.'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await settle(tester);
    expect((await _rows(app)).single.choice, 'moderate');
    expect(find.text('Moderate exercise'), findsWidgets);
  });

  testWidgets('signed in: uploaded with the time zone; offline uploads are '
      'retried, and a repeated upload is answered as unchanged', (
    tester,
  ) async {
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
    await _quickLog(tester, LifeEventType.caffeine, 'coffee');

    final row = (await _rows(app)).single;
    expect(row.syncedVersion, isNull);
    final first = app.server.requests.lastWhere(
      (r) => r.path == '/v1/sync/batch',
    );
    expect(first.authorization, 'Bearer fwat_access1');
    final operation = batchOperations(first).single;
    expect(operation['operationId'], row.id);
    expect(operation['kind'], 'life_event');
    expect(operation['payload'], {
      'version': 1,
      'type': 'caffeine',
      'startAt': {
        'utc': '2026-11-28T09:00:00.000Z',
        'timeZone': 'Europe/Warsaw',
        'utcOffsetMinutes': 60,
      },
      'endAt': null,
      'choice': 'coffee',
      'amount': null,
      'note': null,
      'deleted': false,
    });
    expect(find.textContaining('Waiting for upload'), findsOneWidget);

    online = true;
    await _finish(tester, app.container.read(syncSchedulerProvider).syncNow());
    expect((await _rows(app)).single.syncedVersion, 1);
    expect(find.textContaining('Uploaded'), findsOneWidget);
    final posts = app.server.requests
        .where((r) => r.path == '/v1/sync/batch')
        .toList();
    expect(posts, hasLength(2));
    expect(posts.first.body, posts.last.body, reason: 'a retry is identical');
    expect(await app.db.select(app.db.outboxOperations).get(), isEmpty);
  });

  testWidgets('signing out removes events from the phone', (tester) async {
    final app = TestApp();
    await app.completeOnboarding();
    await app.signIn();
    app.server.handler = (request) => request.path == '/v1/auth/logout'
        ? const FakeResponse.empty()
        : FakeResponse.json({'outcome': 'created'}, status: 201);
    await app.pump(tester);
    await _quickLog(tester, LifeEventType.meal, 'medium');
    await tapInList(tester, _focus);
    expect(await _rows(app), hasLength(2));

    await _finish(tester, app.container.read(authSessionProvider).signOut());
    expect(await _rows(app), isEmpty);
  });

  testWidgets('Polish labels', (tester) async {
    final app = TestApp();
    await app.completeOnboarding();
    await app.pump(tester, locale: const Locale('pl'));

    expect(find.text('Szybki wpis'), findsOneWidget);
    await tapInList(tester, _type(LifeEventType.meal));
    expect(find.text('Jak duży był posiłek?'), findsOneWidget);
    expect(find.text('Lekki posiłek'), findsOneWidget);
    await tester.tap(_choice(LifeEventType.meal, 'small'));
    await settle(tester);
    expect(find.text('Zapisano: Lekki posiłek'), findsOneWidget);
    expect(find.text('Dzisiejsze wpisy'), findsOneWidget);
  });

  testWidgets('quick log, choices and the editor meet tap target, label and '
      'contrast guidelines', (tester) async {
    final handle = tester.ensureSemantics();
    final app = TestApp();
    await app.completeOnboarding();
    await app.pump(tester);

    Future<void> meetsGuidelines() async {
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
    }

    await _quickLog(tester, LifeEventType.rest, 'walk');
    await tester.tap(find.text('Undo'));
    await settle(tester);
    await _quickLog(tester, LifeEventType.rest, 'nap');
    await tester.scrollUntilVisible(_type(LifeEventType.meal), 200);
    await settle(tester);
    expect(find.bySemanticsLabel('Log again: Nap · 20 min'), findsOneWidget);
    expect(
      tester.getSize(_type(LifeEventType.meal)).height,
      greaterThanOrEqualTo(56),
    );
    await meetsGuidelines();

    await tester.tap(_type(LifeEventType.caffeine));
    await settle(tester);
    await meetsGuidelines();
    await tester.tap(_choice(LifeEventType.caffeine, 'coffee'));
    await settle(tester);

    final nap = (await _rows(app)).singleWhere((r) => r.choice == 'nap');
    await _openEditor(tester, nap);
    await meetsGuidelines();
    expect(find.bySemanticsLabel(RegExp('^Change time, now ')), findsOneWidget);
    handle.dispose();
  });

  testWidgets('a focus session left running shows on Today after a restart', (
    tester,
  ) async {
    final app = TestApp();
    await app.completeOnboarding();
    final started = Completer<void>();
    await app.pump(tester);
    unawaited(
      app.container
          .read(lifeEventRepositoryProvider)
          .startFocus()
          .then((_) => started.complete()),
    );
    await _finish(tester, started.future);
    await tester.scrollUntilVisible(_focus, 200);
    expect(find.text('Stop focus session'), findsOneWidget);
  });
}
