import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flowwave_mobile/src/core/database/app_database.dart';
import 'package:flowwave_mobile/src/core/errors/app_failure.dart';
import 'package:flowwave_mobile/src/core/sync/drift_outbox_repository.dart';
import 'package:flowwave_mobile/src/core/sync/outbox_operation.dart';
import 'package:flowwave_mobile/src/core/sync/sync_service.dart';
import 'package:flowwave_mobile/src/features/check_in/data/check_in_sync_handler.dart';
import 'package:flowwave_mobile/src/features/check_in/data/drift_check_in_repository.dart';
import 'package:flowwave_mobile/src/features/check_in/domain/check_in.dart';
import 'package:flowwave_mobile/src/features/check_in/domain/check_in_repository.dart';
import 'package:flowwave_mobile/src/features/check_in/domain/check_in_rules.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/test_database.dart';

/// Answers uploads with [respond]; records every body it received.
class FakeCheckInRemote implements CheckInRemoteDataSource {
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

const id = '6d9c0a3e-0c1f-4b8e-9a51-2a6f0f8d1001';
const values = CheckInValues(energy: 7, focus: 5, overload: 3);

void main() {
  late AppDatabase db;
  late DriftOutboxRepository outbox;
  late FixedZonedClock clock;
  late bool signedIn;
  late DriftCheckInRepository repository;
  late FakeCheckInRemote remote;
  late SyncService sync;

  setUp(() {
    db = inMemoryDatabase();
    outbox = DriftOutboxRepository(db);
    clock = FixedZonedClock();
    signedIn = true;
    repository = DriftCheckInRepository(
      db: db,
      outbox: outbox,
      clock: clock,
      isSyncEnabled: () => signedIn,
    );
    remote = FakeCheckInRemote();
    final handler = CheckInSyncHandler(repository: repository, remote: remote);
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

  group('saving', () {
    test('offline and signed out: saved on the phone with its time zone, '
        'nothing queued', () async {
      signedIn = false;
      final result = await repository.save(id, values);

      expect(result.created, isTrue);
      final saved = await repository.find(id);
      expect(saved!.version, 1);
      expect(saved.recordedAt.timeZone, 'Europe/Warsaw');
      expect(saved.recordedAt.utcOffsetMinutes, 60);
      expect(saved.recordedAt.utc, '2026-11-28T09:00:00.000Z');
      expect(saved.isSynced, isFalse);
      expect(await queued(), isEmpty);
    });

    test('signed in: the row and its upload are written together', () async {
      await repository.save(
        id,
        values.copyWith(mood: 4, note: '  po spotkaniu '),
      );

      final op = (await queued()).single;
      expect(op.id, id, reason: 'the operation ID is the check-in ID');
      expect(op.kind, checkInOperationKind);
      expect(payloadOf(op), {
        'version': 1,
        'recordedAt': {
          'utc': '2026-11-28T09:00:00.000Z',
          'timeZone': 'Europe/Warsaw',
          'utcOffsetMinutes': 60,
        },
        'changedAt': {
          'utc': '2026-11-28T09:00:00.000Z',
          'timeZone': 'Europe/Warsaw',
          'utcOffsetMinutes': 60,
        },
        'energy': 7,
        'focus': 5,
        'overload': 3,
        'mood': 4,
        'sleepiness': null,
        'stress': null,
        'note': 'po spotkaniu',
      });
    });

    test(
      'saving the same values twice is one check-in and one upload',
      () async {
        await repository.save(id, values);
        clock.advance(const Duration(seconds: 1));
        final again = await repository.save(id, values);

        expect(again.changed, isFalse);
        expect(again.checkIn.version, 1);
        expect(await db.select(db.checkIns).get(), hasLength(1));
        expect(await queued(), hasLength(1));
      },
    );

    test('an edit within 15 minutes is a new version that replaces the '
        'queued upload', () async {
      await repository.save(id, values);
      clock
        ..advance(const Duration(minutes: 15))
        ..zone = 'Europe/London'
        ..offsetMinutes = 0;
      final edit = await repository.save(id, values.copyWith(energy: 4));

      expect(edit.created, isFalse);
      expect(edit.checkIn.version, 2);
      expect(edit.checkIn.recordedAt.timeZone, 'Europe/Warsaw');
      expect(edit.checkIn.changedAt.timeZone, 'Europe/London');
      final payload = payloadOf((await queued()).single);
      expect(payload['version'], 2);
      expect(payload['energy'], 4);
    });

    test('an edit after 15 minutes is refused and nothing changes', () async {
      await repository.save(id, values);
      clock.advance(const Duration(minutes: 15, milliseconds: 1));

      await expectLater(
        repository.save(id, values.copyWith(energy: 4)),
        throwsA(isA<CheckInEditWindowClosed>()),
      );
      expect((await repository.find(id))!.values.energy, 7);
    });

    test('a clock set back never dates an edit before the check-in', () async {
      await repository.save(id, values);
      clock.advance(const Duration(minutes: -2));
      final edit = await repository.save(id, values.copyWith(focus: 9));
      expect(edit.checkIn.changedAt, edit.checkIn.recordedAt);
    });

    test('invalid values are refused before anything is written', () async {
      await expectLater(
        repository.save(id, values.copyWith(energy: 11)),
        throwsA(
          isA<CheckInRuleViolation>().having((e) => e.field, 'field', 'energy'),
        ),
      );
      await expectLater(
        repository.save(id, values.copyWith(note: 'a' * 281)),
        throwsA(isA<CheckInRuleViolation>()),
      );
      expect(await repository.find(id), isNull);
    });

    test('the latest check-in is editable for 15 minutes', () async {
      await repository.save(id, values);
      expect((await repository.latestEditable(clock.nowUtc()))?.id, id);
      final later = clock.nowUtc().add(const Duration(minutes: 16));
      expect(await repository.latestEditable(later), isNull);
    });
  });

  group('sync', () {
    test('offline: retried with backoff, then confirmed', () async {
      await repository.save(id, values);
      remote.respond = (_, _) => throw const SocketException('offline');

      final offline = await sync.syncNow();
      expect(offline.stop, SyncStop.willRetry);
      expect((await repository.find(id))!.isSynced, isFalse);

      remote.respond = (_, _) {};
      clock.advance(const Duration(seconds: 30));
      final online = await sync.syncNow();
      expect(online.sent, 1);
      expect((await repository.find(id))!.syncedVersion, 1);
      expect(await queued(), isEmpty);
      expect(remote.received, hasLength(2));
      expect(
        remote.received.first,
        remote.received.last,
        reason: 'a retry sends the same version',
      );
    });

    test('an edit made while the upload is in flight is sent next', () async {
      await repository.save(id, values);
      final release = Completer<void>();
      remote.respond = (_, body) {
        if (body['version'] == 1) return release.future;
      };

      final running = sync.syncNow();
      await pumpEventQueue();
      await repository.save(id, values.copyWith(energy: 2));
      release.complete();
      final report = await running;

      expect(report.sent, 2);
      expect([for (final b in remote.received) b['version']], [1, 2]);
      expect((await repository.find(id))!.syncedVersion, 2);
      expect(await queued(), isEmpty);
    });

    test('a refused upload is kept as rejected', () async {
      await repository.save(id, values);
      remote.respond = (_, _) => throw const AppFailure.conflict(field: 'id');
      final report = await sync.syncNow();
      expect(report.rejected, 1);
      expect(await outbox.summary(), const OutboxSummary(rejected: 1));
      expect((await repository.find(id))!.isSynced, isFalse);
    });

    test('signing in queues what the server does not have', () async {
      signedIn = false;
      await repository.save(id, values);
      const second = '6d9c0a3e-0c1f-4b8e-9a51-2a6f0f8d1002';
      clock.advance(const Duration(hours: 1));
      await repository.save(second, values);
      await repository.markSynced(second, 1);
      clock.advance(const Duration(minutes: 1));
      await repository.save(second, values.copyWith(stress: 2));

      signedIn = true;
      expect(await repository.enqueueUnsynced(), 2);
      expect(await repository.enqueueUnsynced(), 0, reason: 'already queued');
      final ops = await queued();
      expect(
        {for (final op in ops) op.id: payloadOf(op)['version']},
        {id: 1, second: 2},
      );
    });

    test('a late confirmation never lowers the synced version', () async {
      await repository.save(id, values);
      await repository.markSynced(id, 3);
      await repository.markSynced(id, 2);
      expect((await repository.find(id))!.syncedVersion, 3);
    });
  });
}
