import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flowwave_mobile/src/core/database/app_database.dart';
import 'package:flowwave_mobile/src/core/errors/app_failure.dart';
import 'package:flowwave_mobile/src/core/sync/drift_outbox_repository.dart';
import 'package:flowwave_mobile/src/core/sync/outbox_operation.dart';
import 'package:flowwave_mobile/src/core/sync/sync_batch_remote.dart';
import 'package:flowwave_mobile/src/core/sync/sync_category.dart';
import 'package:flowwave_mobile/src/core/sync/sync_config.dart';
import 'package:flowwave_mobile/src/core/sync/sync_log.dart';
import 'package:flowwave_mobile/src/core/sync/sync_platform.dart';
import 'package:flowwave_mobile/src/core/sync/sync_scheduler.dart';
import 'package:flowwave_mobile/src/core/sync/sync_service.dart';
import 'package:flowwave_mobile/src/core/sync/sync_state_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

import '../../support/fake_sync_platform.dart';
import '../../support/test_database.dart';

/// Sends by calling [respond]; records what was sent and marked.
class RecordingHandler implements SyncHandler {
  RecordingHandler(
    this.respond, {
    this.kind = 'test',
    this.category = SyncCategory.consents,
  });

  FutureOr<void> Function(OutboxOperation operation) respond;
  final List<String> sent = [];
  final List<String> marked = [];

  @override
  final String kind;

  @override
  final SyncCategory category;

  @override
  Future<void> send(OutboxOperation operation) async {
    sent.add(operation.id);
    await respond(operation);
  }

  @override
  Future<void> markSent(OutboxOperation operation) async =>
      marked.add(operation.id);
}

class RecordingBatchHandler extends RecordingHandler
    implements BatchableSyncHandler {
  RecordingBatchHandler({super.kind = 'record'})
    : super((_) {}, category: SyncCategory.checkIns);

  @override
  Map<String, Object?> batchPayload(OutboxOperation operation) =>
      jsonDecode(operation.payload) as Map<String, Object?>;
}

/// Answers batches with [respond]; applied by default.
class FakeBatchRemote implements SyncBatchRemoteDataSource {
  FutureOr<List<SyncBatchResult>> Function(List<SyncBatchItem> items)? respond;
  final List<List<String>> batches = [];

  @override
  Future<List<SyncBatchResult>> send(List<SyncBatchItem> items) async {
    batches.add([for (final item in items) item.operationId]);
    final answer = respond;
    if (answer != null) return answer(items);
    return [
      for (final item in items)
        SyncBatchResult(
          operationId: item.operationId,
          outcome: SyncBatchOutcome.applied,
        ),
    ];
  }
}

class BrokenOutbox extends DriftOutboxRepository {
  BrokenOutbox(super.db);

  @override
  Future<List<OutboxOperation>> due(DateTime now, {int limit = 50}) =>
      throw SqliteException(extendedResultCode: 10, message: 'disk I/O error');
}

class RecordingParticipant implements SyncParticipant {
  int prepared = 0;

  @override
  Future<void> prepareForSync() async => prepared += 1;
}

void main() {
  late AppDatabase db;
  late DriftOutboxRepository outbox;
  late DriftSyncStateRepository states;
  late RecordingHandler handler;
  late RecordingBatchHandler records;
  late FakeBatchRemote remote;
  late DateTime now;
  late bool enabled;
  late bool online;
  late FixedRandom random;

  SyncService service({
    SyncConfig? config,
    ProcessLock? lock,
    SyncLog? log,
    bool batches = true,
  }) => SyncService(
    outbox: outbox,
    handlers: [handler, records],
    isEnabled: () => enabled,
    batchRemote: batches ? remote : null,
    states: states,
    config: config,
    backoff: SyncBackoff(random: random),
    isOnline: () => online,
    lock: lock,
    log: log,
    now: () => now,
  );

  Future<void> enqueue(
    String id, {
    int minute = 0,
    String kind = 'test',
    String payload = '{}',
    int attempts = 0,
  }) => outbox.enqueue(
    OutboxOperation(
      id: id,
      kind: kind,
      payload: payload,
      createdAt: DateTime.utc(2026, 11, 28, 9, minute),
      nextAttemptAt: DateTime.utc(2026, 11, 28, 9, minute),
      attempts: attempts,
    ),
  );

  Future<OutboxOperationRow> rowOf(String id) => (db.select(
    db.outboxOperations,
  )..where((t) => t.id.equals(id))).getSingle();

  Future<DateTime> retryOf(String id) async =>
      (await rowOf(id)).nextAttemptAtUtc.toUtc();

  setUp(() {
    db = inMemoryDatabase();
    outbox = DriftOutboxRepository(db);
    states = DriftSyncStateRepository(db);
    handler = RecordingHandler((_) {});
    records = RecordingBatchHandler();
    remote = FakeBatchRemote();
    now = DateTime.utc(2026, 11, 28, 10);
    enabled = true;
    online = true;
    random = FixedRandom(0.5);
  });

  tearDown(() => db.close());

  test('sends every due operation in order and removes it', () async {
    await enqueue('b', minute: 2);
    await enqueue('a', minute: 1);

    final report = await service().syncNow();

    expect(report.stop, SyncStop.completed);
    expect(report.sent, 2);
    expect(handler.sent, ['a', 'b']);
    expect(handler.marked, ['a', 'b']);
    expect(await outbox.summary(), const OutboxSummary());
  });

  test('does nothing while sync is off (signed out)', () async {
    enabled = false;
    await enqueue('a');
    final report = await service().syncNow();
    expect(report.stop, SyncStop.disabled);
    expect(handler.sent, isEmpty);
  });

  test('server unreachable: keeps the order and retries with growing, '
      'jittered backoff', () async {
    await enqueue('a', minute: 1);
    await enqueue('b', minute: 2);
    handler.respond = (_) => throw const SocketException('unreachable');
    final sync = service();

    final first = await sync.syncNow();
    expect(first.stop, SyncStop.willRetry);
    expect(first.failure, const AppFailure.network());
    expect(handler.sent, ['a'], reason: 'b waits behind a');
    // Half of 30 s fixed, the other half random (0.5 here).
    expect(await retryOf('a'), now.add(const Duration(milliseconds: 22500)));
    expect((await rowOf('a')).attempts, 1);

    now = now.add(const Duration(seconds: 30));
    await sync.syncNow();
    expect(await retryOf('a'), now.add(const Duration(seconds: 45)));
    expect((await rowOf('a')).lastError, 'network');
  });

  test('backoff stays between half the ceiling and the ceiling', () {
    for (final value in [0.0, 0.3, 0.999999]) {
      final backoff = SyncBackoff(random: FixedRandom(value));
      for (var attempts = 1; attempts <= 12; attempts++) {
        final ceiling = backoff.ceiling(attempts);
        final delay = backoff.after(attempts);
        expect(delay, greaterThanOrEqualTo(ceiling ~/ 2));
        expect(delay, lessThanOrEqualTo(ceiling));
      }
    }
    final backoff = SyncBackoff();
    expect(backoff.ceiling(1), const Duration(seconds: 30));
    expect(backoff.ceiling(3), const Duration(minutes: 2));
    expect(backoff.ceiling(30), const Duration(hours: 1));
    expect(backoff.ceiling(1000), const Duration(hours: 1));
  });

  test('rate limited: waits as long as the server asks', () async {
    await enqueue('a');
    handler.respond = (_) =>
        throw const AppFailure.rateLimited(retryAfter: Duration(minutes: 5));
    await service().syncNow();
    expect(await outbox.nextDueAt(), now.add(const Duration(minutes: 5)));
  });

  test('session ended: pauses without touching the queue', () async {
    await enqueue('a');
    handler.respond = (_) => throw const AppFailure.notSignedIn();
    final report = await service().syncNow();
    expect(report.stop, SyncStop.needsSignIn);
    final pending = await outbox.due(now);
    expect(pending.single.attempts, 0);
  });

  test(
    'refused operations are kept as rejected and the rest continue',
    () async {
      await enqueue('invalid', minute: 1);
      await enqueue('conflict', minute: 2);
      await enqueue('fine', minute: 3);
      handler.respond = (operation) => switch (operation.id) {
        'invalid' => throw const AppFailure.validation(field: 'decidedAt'),
        'conflict' => throw const AppFailure.conflict(field: 'id'),
        _ => null,
      };

      final report = await service().syncNow();

      expect(report.stop, SyncStop.completed);
      expect(report.sent, 1);
      expect(report.rejected, 2);
      expect(handler.marked, ['fine']);
      expect(await outbox.summary(), const OutboxSummary(rejected: 2));
    },
  );

  test('operations of an unknown kind are rejected', () async {
    await outbox.enqueue(
      OutboxOperation(
        id: 'x',
        kind: 'from_a_newer_version',
        payload: '{}',
        createdAt: now,
        nextAttemptAt: now,
      ),
    );
    final report = await service().syncNow();
    expect(report.rejected, 1);
  });

  test('concurrent calls share one pass, so nothing is sent twice', () async {
    await enqueue('a');
    final release = Completer<void>();
    handler.respond = (_) => release.future;
    final sync = service();

    final both = Future.wait([sync.syncNow(), sync.syncNow()]);
    await Future<void>.delayed(Duration.zero);
    release.complete();
    await both;

    expect(handler.sent, ['a']);
  });

  group('dead letter and manual retry', () {
    test('gives up after the configured attempts and moves on', () async {
      await enqueue('a', minute: 1, attempts: 2);
      await enqueue('b', minute: 2);
      handler.respond = (operation) => operation.id == 'a'
          ? throw const AppFailure.server(statusCode: 503)
          : null;

      final report = await service(config: SyncConfig(maxAttempts: 3))
          .syncNow();

      expect(report.deadLettered, 1);
      expect(handler.sent, ['a', 'b'], reason: 'the queue moves on');
      final row = await rowOf('a');
      expect(row.status, 'dead_letter');
      expect(row.attempts, 3);
      expect(row.lastError, 'server_error:503');
      expect(await outbox.summary(), const OutboxSummary(deadLetter: 1));
    });

    test('failures while offline are not counted as attempts', () async {
      await enqueue('a');
      handler.respond = (_) {
        online = false;
        throw const SocketException('network is unreachable');
      };

      final report = await service(config: SyncConfig(maxAttempts: 1))
          .syncNow();

      expect(report.stop, SyncStop.offline);
      final row = await rowOf('a');
      expect(row.status, 'pending');
      expect(row.attempts, 0);

      handler.sent.clear();
      final whileOffline = await service().syncNow();
      expect(whileOffline.stop, SyncStop.offline);
      expect(handler.sent, isEmpty, reason: 'no request without a network');
    });

    test('"Try again" makes refused and dead-letter operations of one '
        'category pending again', () async {
      await enqueue('refused', minute: 1);
      await enqueue('stopped', minute: 2, attempts: 7);
      await enqueue('other', minute: 3, kind: 'record', payload: '{"v":1}');
      await outbox.markRejected('refused', error: 'validation_failed');
      await outbox.markDeadLetter('stopped', attempts: 8, error: 'network');
      await outbox.markRejected('other', error: 'conflict');
      final sync = service();

      expect(await sync.retryCategory(SyncCategory.consents), 2);

      expect((await rowOf('stopped')).attempts, 0);
      expect((await rowOf('other')).status, 'rejected');
      final report = await sync.syncNow();
      expect(report.sent, 2);
      expect(handler.sent, ['refused', 'stopped']);
    });

    test(
      'a newer version of a record replaces a dead-letter operation',
      () async {
        await enqueue('a', kind: 'record', payload: '{"version":1}');
        await outbox.markDeadLetter('a', attempts: 8, error: 'network');
        await outbox.enqueueOrReplace(
          OutboxOperation(
            id: 'a',
            kind: 'record',
            payload: '{"version":2}',
            createdAt: now,
            nextAttemptAt: now,
          ),
        );
        final row = await rowOf('a');
        expect(row.status, 'pending');
        expect(row.attempts, 0);
      },
    );
  });

  group('batches', () {
    test('groups consecutive record operations, keeping the order', () async {
      await enqueue('a', minute: 1, kind: 'record', payload: '{"n":1}');
      await enqueue('b', minute: 2, kind: 'record', payload: '{"n":2}');
      await enqueue('c', minute: 3);
      await enqueue('d', minute: 4, kind: 'record', payload: '{"n":4}');
      await enqueue('e', minute: 5, kind: 'record', payload: '{"n":5}');

      final report = await service().syncNow();

      expect(report.sent, 5);
      expect(remote.batches, [
        ['a', 'b'],
        ['d', 'e'],
      ]);
      expect(handler.sent, ['c']);
      expect(records.sent, isEmpty, reason: 'record operations went by batch');
      expect(records.marked, ['a', 'b', 'd', 'e']);
    });

    test('splits by the configured size and the request byte limit', () async {
      for (var i = 0; i < 5; i++) {
        await enqueue('n$i', minute: i, kind: 'record', payload: '{"n":$i}');
      }
      await service(config: SyncConfig(maxBatchSize: 2)).syncNow();
      expect(remote.batches.map((batch) => batch.length), [2, 2, 1]);

      remote.batches.clear();
      final note = 'x' * (50 * 1024);
      for (var i = 0; i < 3; i++) {
        await enqueue(
          'big$i',
          minute: 10 + i,
          kind: 'record',
          payload: jsonEncode({'note': note}),
        );
      }
      await service().syncNow();
      expect(remote.batches.map((batch) => batch.length), [1, 1, 1]);
    });

    test('applies each result: applied and replayed complete, rejected '
        'stays visible, failed is retried', () async {
      for (final (index, id) in [
        'applied',
        'replayed',
        'refused',
        'failed',
        'later',
      ].indexed) {
        await enqueue(
          id,
          minute: index,
          kind: 'record',
          payload: '{"n":$index}',
        );
      }
      remote.respond = (items) => [
        for (final item in items)
          SyncBatchResult(
            operationId: item.operationId,
            outcome: switch (item.operationId) {
              'replayed' => SyncBatchOutcome.replayed,
              'refused' => SyncBatchOutcome.rejected,
              'failed' => SyncBatchOutcome.failed,
              _ => SyncBatchOutcome.applied,
            },
            code: item.operationId == 'refused' ? 'validation_failed' : null,
            field: item.operationId == 'refused' ? 'energy' : null,
          ),
      ];

      final report = await service().syncNow();

      expect(report.stop, SyncStop.willRetry);
      expect(report.sent, 3);
      expect(report.rejected, 1);
      expect(records.marked, ['applied', 'replayed', 'later']);
      final refused = await rowOf('refused');
      expect(refused.status, 'rejected');
      expect(refused.lastError, 'validation_failed:energy');
      final failed = await rowOf('failed');
      expect(failed.status, 'pending');
      expect(failed.attempts, 1);
      final progress = await states.watchAll().first;
      expect(progress.single.category, SyncCategory.checkIns);
      expect(progress.single.lastErrorCode, 'server_error');
    });

    test('a transport failure counts one attempt for every operation of the '
        'batch', () async {
      await enqueue('a', minute: 1, kind: 'record', payload: '{"n":1}');
      await enqueue('b', minute: 2, kind: 'record', payload: '{"n":2}');
      remote.respond = (_) => throw const AppFailure.server(statusCode: 502);

      final report = await service().syncNow();

      expect(report.stop, SyncStop.willRetry);
      expect((await rowOf('a')).attempts, 1);
      expect((await rowOf('b')).attempts, 1);
    });

    test(
      'an API without the batch endpoint gets every operation alone',
      () async {
        await enqueue('a', minute: 1, kind: 'record', payload: '{"n":1}');
        await enqueue('b', minute: 2, kind: 'record', payload: '{"n":2}');
        remote.respond = (_) => throw const AppFailure.notFound();
        final sync = service();

        final report = await sync.syncNow();

        expect(report.sent, 2);
        expect(records.sent, ['a', 'b']);
        await enqueue('c', minute: 3, kind: 'record', payload: '{"n":3}');
        await sync.syncNow();
        expect(remote.batches, hasLength(1), reason: 'not asked again');
        expect(records.sent, ['a', 'b', 'c']);
      },
    );
  });

  test('records the last success and failure per category', () async {
    await enqueue('a', minute: 1);
    await service().syncNow();
    var progress = await states.watchAll().first;
    expect(progress.single.lastSuccessAt, now);
    expect(progress.single.lastErrorCode, isNull);

    now = now.add(const Duration(minutes: 5));
    await enqueue('b', minute: 2);
    handler.respond = (_) => throw const AppFailure.server(statusCode: 500);
    await service().syncNow();
    progress = await states.watchAll().first;
    expect(
      progress.single.lastSuccessAt,
      now.subtract(const Duration(minutes: 5)),
    );
    expect(progress.single.lastAttemptAt, now);
    expect(progress.single.lastErrorCode, 'server_error:500');
  });

  test('stops while another engine holds the sync lock', () async {
    await enqueue('a');
    final lock = LocalProcessLock(now: () => now);
    await lock.tryAcquire(SyncService.lockName, const Duration(minutes: 2));

    final report = await service(lock: lock).syncNow();
    expect(report.stop, SyncStop.busy);
    expect(handler.sent, isEmpty);

    now = now.add(const Duration(minutes: 3));
    final afterLease = await service(lock: lock).syncNow();
    expect(afterLease.sent, 1, reason: 'a dead holder blocks only its lease');
  });

  test('the sync log never contains payloads, IDs, tokens or server '
      'messages', () async {
    const marker = 'MARKER-7f3a';
    final lines = <String>[];
    await enqueue('op-$marker-1', minute: 1, payload: '{"note":"$marker"}');
    await enqueue(
      'op-$marker-2',
      minute: 2,
      kind: 'record',
      payload: '{"note":"$marker","token":"fwat_$marker"}',
    );
    await enqueue('op-$marker-3', minute: 3, attempts: 7);
    handler.respond = (operation) => operation.id.endsWith('3')
        ? throw HttpException('server said $marker')
        : throw const AppFailure.validation(field: 'note');
    remote.respond = (items) => [
      for (final item in items)
        SyncBatchResult(
          operationId: item.operationId,
          outcome: SyncBatchOutcome.rejected,
          code: 'validation_failed $marker',
          field: 'note=$marker',
        ),
    ];

    await service(log: SyncLog(sink: lines.add)).syncNow();

    expect(lines, isNotEmpty);
    expect(lines.where((line) => line.contains(marker)), isEmpty);
    expect(
      lines,
      contains(
        contains(
          'operationRejected category=consents code=validation_failed:note',
        ),
      ),
    );
    expect(lines, contains(contains('operationDeadLetter')));
  });

  group('scheduler', () {
    test('runs when something is enqueued', () async {
      final scheduler = SyncScheduler(
        service: service(),
        outbox: outbox,
        participants: const [],
        now: () => now,
      )..start();
      addTearDown(scheduler.dispose);
      await pumpEventQueue();

      await enqueue('a');
      await pumpEventQueue();

      expect(handler.sent, ['a']);
    });

    test(
      'prepares participants and skips backoff when sync turns on',
      () async {
        await enqueue('a');
        await outbox.scheduleRetry(
          'a',
          attempts: 3,
          nextAttemptAt: now.add(const Duration(hours: 1)),
          error: 'network',
        );
        final participant = RecordingParticipant();
        final scheduler = SyncScheduler(
          service: service(),
          outbox: outbox,
          participants: [participant],
          now: () => now,
        );
        addTearDown(scheduler.dispose);

        final report = await scheduler.onSyncEnabled();

        expect(participant.prepared, 1);
        expect(report.sent, 1);
      },
    );

    test('never throws, even when storage fails', () async {
      final broken = BrokenOutbox(db);
      final scheduler = SyncScheduler(
        service: SyncService(
          outbox: broken,
          handlers: [handler],
          isEnabled: () => true,
        ),
        outbox: broken,
        participants: const [],
        now: () => now,
      );
      addTearDown(scheduler.dispose);
      final report = await scheduler.syncNow();
      expect(report.stop, SyncStop.willRetry);
      expect(report.failure, const AppFailure.storage());
      expect(scheduler.phase, SyncPhase.waitingForRetry);
    });

    test('waits for the network and sends when it returns', () async {
      final network = FakeNetworkMonitor(online: false);
      online = false;
      await enqueue('a');
      await outbox.scheduleRetry(
        'a',
        attempts: 0,
        nextAttemptAt: now.add(const Duration(minutes: 30)),
        error: 'network',
      );
      final scheduler = SyncScheduler(
        service: service(),
        outbox: outbox,
        participants: const [],
        network: network,
        now: () => now,
      )..start();
      addTearDown(scheduler.dispose);
      await pumpEventQueue();
      expect(scheduler.phase, SyncPhase.waitingForNetwork);
      expect(handler.sent, isEmpty);

      online = true;
      network.online = true;
      await pumpEventQueue();

      expect(handler.sent, ['a'], reason: 'the network backoff was reset');
      expect(scheduler.phase, SyncPhase.idle);
    });

    test('keeps the background job scheduled while operations wait', () async {
      final background = RecordingBackgroundSync();
      await enqueue('a');
      handler.respond = (_) => throw const AppFailure.server(statusCode: 503);
      final scheduler = SyncScheduler(
        service: service(),
        outbox: outbox,
        participants: const [],
        background: background,
        now: () => now,
      );
      addTearDown(scheduler.dispose);

      await scheduler.run();
      expect(background.scheduled, [const Duration(milliseconds: 22500)]);
      expect(scheduler.phase, SyncPhase.waitingForRetry);

      handler.respond = (_) {};
      await scheduler.syncNow();
      expect(background.cancels, 1, reason: 'nothing left to send');
      expect(scheduler.phase, SyncPhase.idle);
    });

    test('"Try again" from the scheduler sends the category at once', () async {
      await enqueue('a');
      await outbox.markDeadLetter('a', attempts: 8, error: 'network');
      final scheduler = SyncScheduler(
        service: service(),
        outbox: outbox,
        participants: const [],
        now: () => now,
      );
      addTearDown(scheduler.dispose);

      final report = await scheduler.retryCategory(SyncCategory.consents);

      expect(report.sent, 1);
      expect(await outbox.summary(), const OutboxSummary());
    });
  });
}
