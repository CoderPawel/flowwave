import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flowwave_mobile/src/core/database/app_database.dart';
import 'package:flowwave_mobile/src/core/errors/app_failure.dart';
import 'package:flowwave_mobile/src/core/sync/drift_outbox_repository.dart';
import 'package:flowwave_mobile/src/core/sync/outbox_operation.dart';
import 'package:flowwave_mobile/src/core/sync/sync_service.dart';
import 'package:flowwave_mobile/src/core/time/zone_rules.dart';
import 'package:flowwave_mobile/src/core/time/zoned_timestamp.dart';
import 'package:flowwave_mobile/src/features/life_events/data/drift_life_event_repository.dart';
import 'package:flowwave_mobile/src/features/life_events/data/life_event_sync_handler.dart';
import 'package:flowwave_mobile/src/features/life_events/domain/life_event.dart';
import 'package:flowwave_mobile/src/features/life_events/domain/life_event_repository.dart';
import 'package:flowwave_mobile/src/features/life_events/domain/life_event_rules.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/test_database.dart';

/// Answers uploads with [respond]; records every body it received.
class FakeLifeEventRemote implements LifeEventRemoteDataSource {
  FutureOr<void> Function(String id, Map<String, Object?> body) respond = (
    _,
    _,
  ) {};
  final List<Map<String, Object?>> received = [];

  @override
  Future<void> save(String id, Map<String, Object?> body) async {
    received.add(body);
    await respond(id, body);
  }
}

const coffee = QuickChoice(type: LifeEventType.caffeine, choice: 'coffee');
const walk = QuickChoice(type: LifeEventType.rest, choice: 'walk');
const hardExercise = QuickChoice(type: LifeEventType.exercise, choice: 'hard');

void main() {
  late AppDatabase db;
  late DriftOutboxRepository outbox;
  late FixedZonedClock clock;
  late bool signedIn;
  late DriftLifeEventRepository repository;
  late FakeLifeEventRemote remote;
  late SyncService sync;

  setUp(() {
    db = inMemoryDatabase();
    outbox = DriftOutboxRepository(db);
    clock = FixedZonedClock(DateTime.utc(2026, 11, 30, 9));
    signedIn = true;
    repository = DriftLifeEventRepository(
      db: db,
      outbox: outbox,
      clock: clock,
      isSyncEnabled: () => signedIn,
    );
    remote = FakeLifeEventRemote();
    final handler = LifeEventSyncHandler(
      repository: repository,
      remote: remote,
    );
    sync = SyncService(
      outbox: outbox,
      handlers: [handler],
      isEnabled: () => signedIn,
      now: clock.nowUtc,
    );
  });

  tearDown(() => db.close());

  Future<List<OutboxOperation>> queued() =>
      outbox.due(clock.nowUtc().add(const Duration(days: 1)));

  Map<String, Object?> payloadOf(OutboxOperation op) =>
      jsonDecode(op.payload) as Map<String, Object?>;

  Future<List<LifeEvent>> today() => repository
      .watchDay(DateTime.utc(2026, 11, 29, 23), DateTime.utc(2026, 11, 30, 23))
      .first;

  group('quick logging', () {
    test('offline and signed out: saved now with the time zone, nothing '
        'queued', () async {
      signedIn = false;
      final event = await repository.log(coffee);

      expect(event.version, 1);
      expect(event.details.startAt.utc, '2026-11-30T09:00:00.000Z');
      expect(event.details.startAt.timeZone, 'Europe/Warsaw');
      expect(event.details.startAt.utcOffsetMinutes, 60);
      expect(event.details.endAt, isNull);
      expect(event.details.amount, isNull, reason: 'left out, not guessed');
      expect(await repository.find(event.id), event);
      expect(await queued(), isEmpty);
    });

    test('signed in: the row and its upload are written together', () async {
      final event = await repository.log(coffee.copyWith(amount: 'large'));

      final op = (await queued()).single;
      expect(op.id, event.id, reason: 'the operation ID is the event ID');
      expect(op.kind, lifeEventOperationKind);
      expect(payloadOf(op), {
        'version': 1,
        'type': 'caffeine',
        'startAt': {
          'utc': '2026-11-30T09:00:00.000Z',
          'timeZone': 'Europe/Warsaw',
          'utcOffsetMinutes': 60,
        },
        'endAt': null,
        'choice': 'coffee',
        'amount': 'large',
        'note': null,
        'deleted': false,
      });
    });

    test('exercise and rest are logged as just finished, with the default '
        'duration first and then the last one used', () async {
      final first = await repository.log(walk);
      expect(first.details.endAt!.utc, '2026-11-30T09:00:00.000Z');
      expect(first.details.duration, const Duration(minutes: 20));

      await repository.save(
        first.id,
        first.details.copyWith(
          startAt: zonedTimestampIn(
            'Europe/Warsaw',
            DateTime.utc(2026, 11, 30, 8, 25),
            fallbackOffsetMinutes: 60,
          ),
        ),
      );
      clock.advance(const Duration(hours: 2));
      final second = await repository.log(walk);
      expect(second.details.duration, const Duration(minutes: 35));

      final exercise = await repository.log(hardExercise);
      expect(exercise.details.duration, const Duration(minutes: 30));
    });

    test('the start of a duration gets the offset of its own moment', () async {
      // Clocks in Warsaw went back from 03:00 to 02:00 on 2026-10-25.
      clock
        ..current = DateTime.utc(2026, 10, 25, 1, 30)
        ..offsetMinutes = 60;
      final nap = await repository.log(
        const QuickChoice(
          type: LifeEventType.rest,
          choice: 'nap',
          duration: Duration(hours: 1),
        ),
      );
      expect(nap.details.startAt.utc, '2026-10-25T00:30:00.000Z');
      expect(nap.details.startAt.utcOffsetMinutes, 120);
      expect(nap.details.endAt!.utcOffsetMinutes, 60);
    });

    test('recent choices are distinct, newest first, at most four, and '
        'leave out deleted events and focus sessions', () async {
      await repository.log(coffee);
      clock.advance(const Duration(minutes: 1));
      await repository.log(walk);
      clock.advance(const Duration(minutes: 1));
      await repository.log(coffee);
      clock.advance(const Duration(minutes: 1));
      await repository.startFocus();
      clock.advance(const Duration(minutes: 1));
      final tea = await repository.log(
        const QuickChoice(type: LifeEventType.caffeine, choice: 'tea'),
      );
      clock.advance(const Duration(minutes: 1));
      await repository.log(
        const QuickChoice(type: LifeEventType.meal, choice: 'small'),
      );
      clock.advance(const Duration(minutes: 1));
      await repository.log(hardExercise);
      await repository.delete(tea.id);

      final recent = await repository.watchRecentChoices().first;
      expect(recent, [
        hardExercise.copyWith(duration: const Duration(minutes: 30)),
        const QuickChoice(type: LifeEventType.meal, choice: 'small'),
        coffee,
        walk.copyWith(duration: const Duration(minutes: 20)),
      ]);
    });

    test('a recent choice logs the same again in one call', () async {
      final first = await repository.log(coffee.copyWith(amount: 'small'));
      clock.advance(const Duration(hours: 1));
      final recent = (await repository.watchRecentChoices().first).single;
      final again = await repository.log(recent);
      expect(again.id, isNot(first.id));
      expect(again.details.choice, 'coffee');
      expect(again.details.amount, 'small');
      expect(await today(), hasLength(2));
    });
  });

  group('focus sessions', () {
    test('start, then stop: one session with an end', () async {
      final started = await repository.startFocus();
      expect(started.isRunningFocus, isTrue);
      expect(
        await repository.startFocus(),
        started,
        reason: 'a second tap does not start a second session',
      );
      expect((await repository.watchRunningFocus().first)?.id, started.id);

      clock.advance(const Duration(minutes: 47));
      final stopped = await repository.stopFocus(started.id);
      expect(stopped.version, 2);
      expect(stopped.details.duration, const Duration(minutes: 47));
      expect(await repository.watchRunningFocus().first, isNull);
      expect(payloadOf((await queued()).single)['endAt'], isNotNull);
      expect(
        await repository.stopFocus(started.id),
        stopped,
        reason: 'stopping twice changes nothing',
      );
    });

    test('a running session started yesterday is still on today', () async {
      clock.current = DateTime.utc(2026, 11, 29, 21);
      final started = await repository.startFocus();
      clock.current = DateTime.utc(2026, 11, 30, 9);
      expect((await today()).map((e) => e.id), [started.id]);
    });

    test('a session left running for days ends at 24 hours', () async {
      final started = await repository.startFocus();
      clock.advance(const Duration(days: 3));
      final stopped = await repository.stopFocus(started.id);
      expect(stopped.details.duration, const Duration(hours: 24));
    });

    test('a clock set back still ends the session after its start', () async {
      final started = await repository.startFocus();
      clock.advance(const Duration(minutes: -3));
      final stopped = await repository.stopFocus(started.id);
      expect(stopped.details.duration, const Duration(seconds: 1));
    });
  });

  group('editing and deleting', () {
    test('an edit is a new version that replaces the queued upload; the '
        'type never changes', () async {
      final event = await repository.log(coffee);
      clock.advance(const Duration(hours: 5));
      final edited = await repository.save(
        event.id,
        event.details.copyWith(
          type: LifeEventType.meal,
          choice: 'tea',
          amount: 'medium',
          note: '  z miodem ',
        ),
      );

      expect(edited.version, 2);
      expect(edited.type, LifeEventType.caffeine);
      expect(edited.details.note, 'z miodem');
      final payload = payloadOf((await queued()).single);
      expect(payload['version'], 2);
      expect(payload['choice'], 'tea');
    });

    test('saving the same details again writes nothing', () async {
      final event = await repository.log(coffee);
      expect(await repository.save(event.id, event.details), event);
      expect((await repository.find(event.id))!.version, 1);
    });

    test('invalid edits are refused and nothing changes', () async {
      final event = await repository.log(walk);
      await expectLater(
        repository.save(
          event.id,
          event.details.copyWith(endAt: event.details.startAt),
        ),
        throwsA(
          isA<LifeEventRuleViolation>().having(
            (e) => e.field,
            'field',
            'endAt',
          ),
        ),
      );
      await expectLater(
        repository.save(event.id, event.details.copyWith(note: 'a' * 281)),
        throwsA(isA<LifeEventRuleViolation>()),
      );
      await expectLater(
        repository.save(
          event.id,
          event.details.copyWith(
            startAt: event.details.startAt.copyWith(
              utc: '2026-11-30T09:06:00.000Z',
            ),
          ),
        ),
        throwsA(isA<LifeEventRuleViolation>()),
      );
      expect((await repository.find(event.id))!.version, 1);
      await expectLater(
        repository.save('missing', event.details),
        throwsA(isA<LifeEventNotFound>()),
      );
    });

    test('signed in: delete is a version, undo a later one', () async {
      final event = await repository.log(coffee);
      final previous = await repository.delete(event.id);
      expect(previous, event);
      expect(await today(), isEmpty);
      expect(payloadOf((await queued()).single), containsPair('deleted', true));

      final restored = await repository.restore(previous);
      expect(restored.version, 3);
      expect(restored.details.deleted, isFalse);
      expect((await today()).single.id, event.id);
      expect(payloadOf((await queued()).single)['version'], 3);
    });

    test('signed out: delete removes the row, undo brings it back', () async {
      signedIn = false;
      final event = await repository.log(coffee);
      final previous = await repository.delete(event.id);
      expect(await db.select(db.lifeEvents).get(), isEmpty);

      final restored = await repository.restore(previous);
      expect(restored.details, event.details);
      expect(restored.version, greaterThan(event.version));
      expect(await today(), hasLength(1));
    });

    test('a deletion the server has is removed from the phone, and undo '
        'still works', () async {
      final event = await repository.log(coffee);
      final previous = await repository.delete(event.id);
      expect((await sync.syncNow()).sent, 1);
      expect(await db.select(db.lifeEvents).get(), isEmpty);

      final restored = await repository.restore(previous);
      expect(restored.version, 3);
      await sync.syncNow();
      expect(remote.received.last['deleted'], isFalse);
      expect((await repository.find(event.id))!.isSynced, isTrue);
    });
  });

  group('sync', () {
    test('offline: retried with backoff, then confirmed', () async {
      final event = await repository.log(coffee);
      remote.respond = (_, _) => throw const SocketException('offline');

      final offline = await sync.syncNow();
      expect(offline.stop, SyncStop.willRetry);
      expect((await repository.find(event.id))!.isSynced, isFalse);

      remote.respond = (_, _) {};
      clock.advance(const Duration(seconds: 30));
      final online = await sync.syncNow();
      expect(online.sent, 1);
      expect((await repository.find(event.id))!.syncedVersion, 1);
      expect(await queued(), isEmpty);
      expect(remote.received, hasLength(2));
      expect(
        remote.received.first,
        remote.received.last,
        reason: 'a retry sends the same version',
      );
    });

    test('an edit made while the upload is in flight is sent next', () async {
      final event = await repository.log(coffee);
      final release = Completer<void>();
      remote.respond = (_, body) {
        if (body['version'] == 1) return release.future;
      };

      final running = sync.syncNow();
      await pumpEventQueue();
      await repository.save(event.id, event.details.copyWith(choice: 'tea'));
      release.complete();
      final report = await running;

      expect(report.sent, 2);
      expect([for (final b in remote.received) b['version']], [1, 2]);
      expect((await repository.find(event.id))!.syncedVersion, 2);
    });

    test('a refused upload is kept as rejected', () async {
      final event = await repository.log(coffee);
      remote.respond = (_, _) => throw const AppFailure.conflict(field: 'id');
      final report = await sync.syncNow();
      expect(report.rejected, 1);
      expect(await outbox.summary(), const OutboxSummary(rejected: 1));
      expect((await repository.find(event.id))!.isSynced, isFalse);
    });

    test('signing in queues what the server does not have', () async {
      signedIn = false;
      final first = await repository.log(coffee);
      final second = await repository.startFocus();
      await repository.markSynced(second.id, 1);
      clock.advance(const Duration(minutes: 20));
      await repository.stopFocus(second.id);

      signedIn = true;
      expect(await repository.enqueueUnsynced(), 2);
      expect(await repository.enqueueUnsynced(), 0, reason: 'already queued');
      expect(
        {for (final op in await queued()) op.id: payloadOf(op)['version']},
        {first.id: 1, second.id: 2},
      );
    });

    test('a late confirmation never lowers the synced version', () async {
      final event = await repository.log(coffee);
      await repository.markSynced(event.id, 3);
      await repository.markSynced(event.id, 2);
      expect((await repository.find(event.id))!.syncedVersion, 3);
    });

    test('deleteAll removes every event', () async {
      await repository.log(coffee);
      await repository.startFocus();
      await repository.deleteAll();
      expect(await db.select(db.lifeEvents).get(), isEmpty);
    });
  });

  group('sleep entered by hand', () {
    LifeEventDetails sleep(DateTime bedtime, Duration length) =>
        LifeEventDetails(
          type: LifeEventType.sleep,
          startAt: ZonedTimestamp.at(
            bedtime,
            timeZone: 'Europe/Warsaw',
            utcOffsetMinutes: 60,
          ),
          endAt: ZonedTimestamp.at(
            bedtime.add(length),
            timeZone: 'Europe/Warsaw',
            utcOffsetMinutes: 60,
          ),
        );

    test('is a new event with bedtime and wake time, queued like any '
        'other', () async {
      final event = await repository.create(
        sleep(DateTime.utc(2026, 11, 29, 22), const Duration(hours: 8)),
      );

      expect(event.version, 1);
      expect(event.details.duration, const Duration(hours: 8));
      final op = (await queued()).single;
      expect(op.id, event.id);
      expect(payloadOf(op)['type'], 'sleep');
      expect(payloadOf(op)['choice'], isNull);
      expect(
        (payloadOf(op)['endAt']! as Map<String, Object?>)['utc'],
        '2026-11-30T06:00:00.000Z',
      );
    });

    test('shorter than 30 minutes, longer than 18 hours or in the future is '
        'refused', () async {
      for (final details in [
        sleep(DateTime.utc(2026, 11, 29, 22), const Duration(minutes: 20)),
        sleep(DateTime.utc(2026, 11, 28, 10), const Duration(hours: 19)),
        sleep(DateTime.utc(2026, 11, 30, 8), const Duration(hours: 8)),
      ]) {
        await expectLater(
          repository.create(details),
          throwsA(isA<LifeEventRuleViolation>()),
        );
      }
      expect(await db.select(db.lifeEvents).get(), isEmpty);
    });

    test('the latest sleep is the newest not deleted', () async {
      expect(await repository.latestOfType(LifeEventType.sleep), isNull);
      final older = await repository.create(
        sleep(DateTime.utc(2026, 11, 27, 23), const Duration(hours: 7)),
      );
      final newer = await repository.create(
        sleep(DateTime.utc(2026, 11, 28, 22), const Duration(hours: 8)),
      );
      await repository.log(coffee);

      expect(
        (await repository.latestOfType(LifeEventType.sleep))!.id,
        newer.id,
      );
      await repository.delete(newer.id);
      expect(
        (await repository.latestOfType(LifeEventType.sleep))!.id,
        older.id,
      );
    });
  });
}
