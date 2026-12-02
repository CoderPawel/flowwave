import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flowwave_mobile/src/app/background_sync.dart';
import 'package:flowwave_mobile/src/app/providers.dart';
import 'package:flowwave_mobile/src/core/database/app_database.dart';
import 'package:flowwave_mobile/src/core/ids.dart';
import 'package:flowwave_mobile/src/core/network/api_dio.dart';
import 'package:flowwave_mobile/src/core/sync/sync_log.dart';
import 'package:flowwave_mobile/src/core/sync/sync_platform.dart';
import 'package:flowwave_mobile/src/core/sync/sync_scheduler.dart';
import 'package:flowwave_mobile/src/core/sync/sync_service.dart';
import 'package:flowwave_mobile/src/features/auth/data/dio_auth_api.dart';
import 'package:flowwave_mobile/src/features/auth/domain/auth_session.dart';
import 'package:flowwave_mobile/src/features/check_in/domain/check_in.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/auth_fakes.dart';
import '../../support/fake_http_adapter.dart';
import '../../support/fake_sync_platform.dart';
import '../../support/test_database.dart';

/// The batch endpoint as the API implements it (decision 0021): an
/// operation ID applied once, a repeat with the same payload replayed.
class FakeSyncApi {
  final Map<String, String> applied = {};

  FakeResponse answer(
    FakeRequest request, {
    String? Function(Map<String, Object?> operation)? override,
  }) => FakeResponse.json({
    'results': [
      for (final operation in batchOperations(request))
        _result(operation, override?.call(operation)),
    ],
  });

  Map<String, Object?> _result(Map<String, Object?> operation, String? forced) {
    final id = operation['operationId']! as String;
    if (forced == 'rejected') {
      return {
        'operationId': id,
        'outcome': 'rejected',
        'code': 'validation_failed',
        'field': 'energy',
      };
    }
    if (forced != null) return {'operationId': id, 'outcome': forced};
    final payload = jsonEncode(operation['payload']);
    final outcome = applied[id] == payload ? 'replayed' : 'applied';
    applied[id] = payload;
    return {'operationId': id, 'outcome': outcome};
  }
}

/// The app's sync stack with a fake server, as the composition root wires
/// it: real repositories, handlers, Dio, token refresh and compression.
class Harness {
  Harness(this.db, {InMemoryTokenStore? tokens, FixedZonedClock? clock})
    : tokens = tokens ?? InMemoryTokenStore(),
      clock = clock ?? FixedZonedClock();

  final AppDatabase db;
  final InMemoryTokenStore tokens;
  final FixedZonedClock clock;
  final FakeHttpAdapter server = FakeHttpAdapter();
  final FakeNetworkMonitor network = FakeNetworkMonitor();
  final RecordingBackgroundSync background = RecordingBackgroundSync();
  final List<String> log = [];
  late final ProviderContainer container;

  Future<void> start() async {
    container = ProviderContainer(
      overrides: [
        databaseOpenerProvider.overrideWithValue(() async => db),
        tokenStoreProvider.overrideWithValue(tokens),
        zonedClockProvider.overrideWithValue(clock),
        apiBaseUrlProvider.overrideWithValue(testBaseUrl),
        httpClientAdapterProvider.overrideWithValue(server),
        networkMonitorProvider.overrideWithValue(network),
        backgroundSyncProvider.overrideWithValue(background),
        processLockProvider.overrideWithValue(LocalProcessLock()),
        syncLogProvider.overrideWithValue(SyncLog(sink: log.add)),
      ],
    );
    await container.read(appDatabaseProvider.future);
    await container.read(authSessionProvider).restore();
  }

  SyncService get sync => container.read(syncServiceProvider);

  Future<String> checkIn({int energy = 7, String? note}) async {
    final id = newUuid();
    await container
        .read(checkInRepositoryProvider)
        .save(
          id,
          CheckInValues(energy: energy, focus: 5, overload: 3, note: note),
        );
    return id;
  }

  Future<List<OutboxOperationRow>> queue() =>
      db.select(db.outboxOperations).get();

  Future<CheckInRow> checkInRow(String id) =>
      (db.select(db.checkIns)..where((t) => t.id.equals(id))).getSingle();

  List<FakeRequest> get batches => [
    for (final request in server.requests)
      if (request.path == '/v1/sync/batch') request,
  ];
}

void main() {
  late Harness app;
  late FakeSyncApi api;

  setUp(() async {
    api = FakeSyncApi();
    app = Harness(inMemoryDatabase());
    app.tokens.tokens = tokensFor(1, app.clock.current);
    await app.start();
  });

  tearDown(() async {
    app.container.dispose();
  });

  test('network loss mid-upload: not counted, waits for the network, then '
      'sends', () async {
    final id = await app.checkIn();
    app.server.handler = (request) {
      app.network.online = false;
      throw const SocketException('network is unreachable');
    };
    final scheduler = app.container.read(syncSchedulerProvider);

    final report = await scheduler.run();

    expect(report.stop, SyncStop.offline);
    expect(scheduler.phase, SyncPhase.waitingForNetwork);
    final waiting = (await app.queue()).single;
    expect(waiting.attempts, 0, reason: 'offline failures are not counted');
    expect(waiting.lastError, 'network');

    app.server.handler = api.answer;
    scheduler.start();
    await pumpEventQueue();
    app.network.online = true;
    await pumpEventQueue(times: 50);

    expect(await app.queue(), isEmpty);
    expect((await app.checkInRow(id)).syncedVersion, 1);
    expect(scheduler.phase, SyncPhase.idle);
  });

  test('process termination mid-request: the operation survives and the '
      'repeat is replayed', () async {
    final directory = await Directory.systemTemp.createTemp('flowwave-sync');
    addTearDown(() => directory.delete(recursive: true));
    final file = File('${directory.path}/flowwave.sqlite');
    final tokens = InMemoryTokenStore()
      ..tokens = tokensFor(1, DateTime.utc(2026, 11, 28, 9));

    final first = Harness(AppDatabase(NativeDatabase(file)), tokens: tokens);
    await first.start();
    final id = await first.checkIn();
    final reachedServer = Completer<void>();
    first.server.handler = (request) {
      // The server applies the batch, then the process dies before the
      // response arrives.
      api.answer(request);
      reachedServer.complete();
      return Completer<FakeResponse>().future;
    };
    unawaited(first.sync.syncNow());
    await reachedServer.future;
    first.container.dispose();

    final second = Harness(AppDatabase(NativeDatabase(file)), tokens: tokens);
    await second.start();
    addTearDown(second.container.dispose);
    expect((await second.queue()).single.id, id, reason: 'still queued');
    final results = <String>[];
    second.server.handler = (request) {
      final response = api.answer(request);
      results.add(response.body);
      return response;
    };

    final report = await second.sync.syncNow();

    expect(report.sent, 1);
    expect(results.single, contains('"outcome":"replayed"'));
    expect(await second.queue(), isEmpty);
    expect((await second.checkInRow(id)).syncedVersion, 1);
    expect(api.applied, hasLength(1));
  });

  test(
    'duplicate request: the response was lost, the retry is a replay',
    () async {
      final id = await app.checkIn();
      var lost = true;
      app.server.handler = (request) {
        final response = api.answer(request);
        if (lost) {
          lost = false;
          throw const SocketException('connection reset');
        }
        return response;
      };

      final failed = await app.sync.syncNow();
      expect(failed.stop, SyncStop.willRetry);
      expect((await app.queue()).single.attempts, 1);

      app.clock.advance(const Duration(minutes: 2));
      final retried = await app.sync.syncNow();

      expect(retried.sent, 1);
      expect(app.batches, hasLength(2));
      expect(
        batchOperations(app.batches.first).single,
        batchOperations(app.batches.last).single,
        reason: 'the same idempotency key and payload',
      );
      expect(api.applied, hasLength(1));
      expect((await app.checkInRow(id)).syncedVersion, 1);
    },
  );

  test('partial batch failure: applied, refused and failed operations each '
      'get their own state', () async {
    final applied = await app.checkIn(energy: 6);
    final refused = await app.checkIn(energy: 2);
    final failed = await app.checkIn(energy: 9);
    app.server.handler = (request) => api.answer(
      request,
      override: (operation) => switch (operation['operationId']) {
        final String id when id == refused => 'rejected',
        final String id when id == failed => 'failed',
        _ => null,
      },
    );

    final report = await app.sync.syncNow();

    expect(app.batches, hasLength(1), reason: 'one request for all three');
    expect(report.sent, 1);
    expect(report.rejected, 1);
    expect(report.stop, SyncStop.willRetry);
    expect((await app.checkInRow(applied)).syncedVersion, 1);
    final queue = {for (final row in await app.queue()) row.id: row};
    expect(queue.keys, unorderedEquals([refused, failed]));
    expect(queue[refused]!.status, 'rejected');
    expect(queue[refused]!.lastError, 'validation_failed:energy');
    expect(queue[failed]!.status, 'pending');
    expect(queue[failed]!.attempts, 1);

    final progress = await app.container
        .read(syncStateRepositoryProvider)
        .watchAll()
        .first;
    expect(progress.single.lastSuccessAt, app.clock.current);
    // Operations saved at the same time go in ID order.
    expect(
      progress.single.lastErrorCode,
      anyOf('server_error', 'validation_failed:energy'),
    );
  });

  group('token expiration', () {
    test('an expired access token is refreshed before the upload', () async {
      app.clock.advance(const Duration(minutes: 20));
      final id = await app.checkIn();
      app.server.handler = (request) => switch (request.path) {
        '/v1/auth/refresh' => tokenResponse(tokensFor(2, app.clock.current)),
        _ => api.answer(request),
      };

      await app.sync.syncNow();

      expect(app.server.paths, ['/v1/auth/refresh', '/v1/sync/batch']);
      expect(app.batches.single.authorization, 'Bearer fwat_access2');
      expect((await app.checkInRow(id)).syncedVersion, 1);
    });

    test('a token the server rejects is refreshed once and the batch '
        'repeated', () async {
      final id = await app.checkIn();
      app.server.handler = (request) {
        if (request.path == '/v1/auth/refresh') {
          return tokenResponse(tokensFor(2, app.clock.current));
        }
        return request.authorization == 'Bearer fwat_access1'
            ? unauthorized('invalid_token')
            : api.answer(request);
      };

      final report = await app.sync.syncNow();

      expect(report.sent, 1);
      expect(
        app.server.paths.where((path) => path == '/v1/auth/refresh'),
        hasLength(1),
      );
      expect((await app.checkInRow(id)).syncedVersion, 1);
    });

    test(
      'a session the server ended stops sync without counting attempts',
      () async {
        app.clock.advance(const Duration(minutes: 20));
        await app.checkIn();
        app.server.handler = (request) => switch (request.path) {
          '/v1/auth/refresh' => unauthorized('session_revoked'),
          _ => api.answer(request),
        };

        final report = await app.sync.syncNow();

        expect(report.stop, SyncStop.needsSignIn);
        expect(app.batches, isEmpty);
        expect(app.container.read(authSessionProvider).isSignedIn, isFalse);
      },
    );

    test('two engines sharing the lock refresh the token once', () async {
      final store = InMemoryTokenStore()
        ..tokens = tokensFor(1, DateTime.utc(2026, 11, 28, 8));
      final server = FakeHttpAdapter();
      var refreshes = 0;
      server.handler = (request) async {
        refreshes += 1;
        await Future<void>.delayed(const Duration(milliseconds: 20));
        return tokenResponse(tokensFor(1 + refreshes, app.clock.current));
      };
      final lock = LocalProcessLock();
      AuthSession engine() => AuthSession(
        api: DioAuthApi(dio: createApiDio(testBaseUrl, adapter: server)),
        store: store,
        lock: lock,
        now: app.clock.nowUtc,
      );
      final foreground = engine();
      final background = engine();
      await foreground.restore();
      await background.restore();

      final tokens = await Future.wait([
        foreground.accessToken(),
        background.accessToken(),
      ]);

      expect(refreshes, 1, reason: 'a second refresh would reuse the token');
      expect(tokens, ['fwat_access2', 'fwat_access2']);
      expect(store.tokens!.refreshToken, 'fwrt_refresh2');
    });
  });

  test('large batches are compressed, small ones are not', () async {
    await app.checkIn();
    app.server.handler = api.answer;
    await app.sync.syncNow();
    expect(app.batches.single.compressed, isFalse);

    for (var i = 0; i < 40; i++) {
      await app.checkIn(note: 'Spokojny poranek, dużo światła ' * 8);
    }
    await app.sync.syncNow();

    final large = app.batches.last;
    expect(large.compressed, isTrue);
    expect(large.headers['content-encoding'], 'gzip');
    expect(utf8.encode(jsonEncode(large.body)).length, greaterThan(8 * 1024));
    expect(large.bodyBytes, lessThan(8 * 1024));
    expect(batchOperations(large), hasLength(40));
  });

  test(
    'the background run sends what is due and reports the next run',
    () async {
      await app.checkIn();
      app.server.handler = (request) => const FakeResponse(503);
      final reports = <({bool ok, Duration? next})>[];

      await runBackgroundSync(
        container: app.container,
        report: ({required ok, nextDelay}) async =>
            reports.add((ok: ok, next: nextDelay)),
      );

      expect(app.batches, hasLength(1));
      expect(reports.single.ok, isTrue);
      expect(reports.single.next, isNotNull, reason: 'the operation waits');

      app.server.handler = api.answer;
      app.clock.advance(const Duration(minutes: 2));
      await runBackgroundSync(
        container: app.container,
        report: ({required ok, nextDelay}) async =>
            reports.add((ok: ok, next: nextDelay)),
      );
      expect(reports.last.next, isNull, reason: 'nothing left');
      expect(await app.queue(), isEmpty);
    },
  );
}
