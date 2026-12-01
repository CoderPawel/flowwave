import 'dart:async';

import 'package:flowwave_mobile/src/core/database/app_database.dart';
import 'package:flowwave_mobile/src/core/errors/app_failure.dart';
import 'package:flowwave_mobile/src/core/ids.dart';
import 'package:flowwave_mobile/src/core/sync/drift_outbox_repository.dart';
import 'package:flowwave_mobile/src/core/sync/outbox_operation.dart';
import 'package:flowwave_mobile/src/core/time/zoned_timestamp.dart';
import 'package:flowwave_mobile/src/features/consent/data/drift_consent_repository.dart';
import 'package:flowwave_mobile/src/features/consent/domain/consent_catalog.dart';
import 'package:flowwave_mobile/src/features/consent/domain/consent_decision.dart';
import 'package:flowwave_mobile/src/features/device_usage/data/device_usage_upload_sync_handler.dart';
import 'package:flowwave_mobile/src/features/device_usage/data/dio_device_usage_remote_data_source.dart';
import 'package:flowwave_mobile/src/features/device_usage/data/drift_device_usage_store.dart';
import 'package:flowwave_mobile/src/features/device_usage/domain/device_usage_bucket.dart';
import 'package:flowwave_mobile/src/features/device_usage/domain/device_usage_category.dart';
import 'package:flowwave_mobile/src/features/device_usage/domain/usage_aggregation.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/test_database.dart';

/// Answers like the API: `inserted` for every bucket unless [respond] says
/// otherwise. Records every batch.
class FakeDeviceUsageRemote implements DeviceUsageRemoteDataSource {
  FutureOr<List<DeviceUsageUploadResult>?> Function(
    List<Map<String, Object?>> buckets,
  )
  respond = (_) => null;
  final List<List<Map<String, Object?>>> received = [];

  @override
  Future<List<DeviceUsageUploadResult>> upload(
    List<Map<String, Object?>> buckets,
  ) async {
    received.add(buckets);
    final answer = await respond(buckets);
    if (answer != null) return answer;
    return [
      for (final _ in buckets)
        const DeviceUsageUploadResult(outcome: 'inserted'),
    ];
  }
}

final DateTime now = DateTime.utc(2026, 11, 30, 10, 10);

DeviceUsageBucket measured(DateTime start, {int screen = 600}) =>
    DeviceUsageBucket(
      startUtc: start,
      timeZone: 'Europe/Warsaw',
      utcOffsetMinutes: 60,
      computedAt: now,
      measurement: UsageMeasurement(
        screenOnSeconds: screen,
        unlockCount: 2,
        appSwitchCount: 4,
        categorySeconds: {
          DeviceUsageCategory.communication: screen ~/ 2,
          DeviceUsageCategory.other: screen ~/ 4,
        },
      ),
    );

void main() {
  late AppDatabase db;
  late DriftOutboxRepository outbox;
  late DriftDeviceUsageStore store;
  late DriftConsentRepository consent;
  late FakeDeviceUsageRemote remote;
  late DeviceUsageUploadSyncHandler handler;
  late bool signedIn;

  setUp(() {
    db = inMemoryDatabase();
    signedIn = true;
    outbox = DriftOutboxRepository(db);
    store = DriftDeviceUsageStore(db);
    consent = DriftConsentRepository(
      db: db,
      outbox: outbox,
      isSyncEnabled: () => false,
      now: () => now,
    );
    remote = FakeDeviceUsageRemote();
    handler = DeviceUsageUploadSyncHandler(
      store: store,
      remote: remote,
      outbox: outbox,
      consent: consent,
      isSyncEnabled: () => signedIn,
      now: () => now,
    );
  });

  tearDown(() => db.close());

  Future<void> grant({bool granted = true}) => consent.record(
    ConsentDecision.create(
      id: newUuid(),
      type: ConsentType.deviceUsage,
      state: granted ? ConsentState.granted : ConsentState.revoked,
      decidedAt: ZonedTimestamp.at(
        now.subtract(const Duration(days: 4)),
        timeZone: 'Europe/Warsaw',
        utcOffsetMinutes: 60,
      ),
    ),
  );

  Future<void> addBuckets(int count) async {
    final first = DateTime.utc(2026, 11, 20);
    for (var i = 0; i < count; i++) {
      await store.upsert(measured(first.add(usageBucketLength * i)));
    }
  }

  Future<List<String>> queuedKinds() async => [
    for (final operation in await outbox.due(now.add(const Duration(days: 1))))
      operation.kind,
  ];

  test('queues one upload only while signed in, with consent and waiting '
      'buckets', () async {
    await handler.schedule();
    expect(await queuedKinds(), isEmpty);

    await addBuckets(1);
    await handler.schedule();
    expect(await queuedKinds(), isEmpty, reason: 'no consent');

    await grant();
    signedIn = false;
    await handler.schedule();
    expect(await queuedKinds(), isEmpty, reason: 'signed out');

    signedIn = true;
    await handler.schedule();
    await handler.schedule();
    expect(await queuedKinds(), [deviceUsageUploadOperationKind]);
  });

  test('sends waiting buckets in batches of at most 200 and marks them '
      'uploaded', () async {
    await grant();
    await addBuckets(450);

    await handler.send(_operation());

    expect(remote.received.map((batch) => batch.length), [200, 200, 50]);
    expect(await store.hasPendingUpload(), isFalse);
    final first = remote.received.first.first;
    expect(first.keys.toSet(), {
      'bucketStart',
      'computedAt',
      'status',
      'screenOnSeconds',
      'unlockCount',
      'appSwitchCount',
      'categorySeconds',
    });
    expect(first['bucketStart'], {
      'utc': '2026-11-20T00:00:00.000Z',
      'timeZone': 'Europe/Warsaw',
      'utcOffsetMinutes': 60,
    });
    expect((first['categorySeconds']! as Map).keys, [
      for (final category in DeviceUsageCategory.values) category.wireName,
    ]);

    remote.received.clear();
    await handler.send(_operation());
    expect(remote.received, isEmpty, reason: 'nothing left to send');
  });

  test('a missing bucket is sent with its reason only', () async {
    await grant();
    await store.upsert(
      DeviceUsageBucket(
        startUtc: DateTime.utc(2026, 11, 30, 8),
        timeZone: 'Europe/Warsaw',
        utcOffsetMinutes: 60,
        computedAt: now,
        missingReason: 'no_consent',
      ),
    );

    await handler.send(_operation());

    expect(remote.received.single.single, {
      'bucketStart': {
        'utc': '2026-11-30T08:00:00.000Z',
        'timeZone': 'Europe/Warsaw',
        'utcOffsetMinutes': 60,
      },
      'computedAt': '2026-11-30T10:10:00.000Z',
      'status': 'missing',
      'reason': 'no_consent',
    });
  });

  test(
    'refused buckets are marked and not sent again until they change',
    () async {
      await grant();
      await addBuckets(2);
      remote.respond = (buckets) => const [
        DeviceUsageUploadResult(outcome: 'inserted'),
        DeviceUsageUploadResult(outcome: 'rejected', code: 'validation_failed'),
      ];

      await handler.send(_operation());
      remote.received.clear();
      remote.respond = (_) => null;
      await handler.send(_operation());
      expect(remote.received, isEmpty);

      final second = DateTime.utc(2026, 11, 20, 0, 30);
      await store.upsert(measured(second, screen: 900));
      await handler.send(_operation());
      expect(remote.received.single.single['screenOnSeconds'], 900);
    },
  );

  test('a failed request leaves the buckets waiting for the retry', () async {
    await grant();
    await addBuckets(3);
    remote.respond = (_) => throw const AppFailure.network();

    await expectLater(handler.send(_operation()), throwsA(isA<AppFailure>()));
    expect(await store.pendingUpload(), hasLength(3));

    remote.respond = (_) => null;
    await handler.send(_operation());
    expect(await store.hasPendingUpload(), isFalse);
  });

  test('buckets the API would refuse are not sent', () async {
    await grant();
    await store.upsert(measured(DateTime.utc(2026, 11, 30, 10)));
    await addBuckets(1);

    await handler.send(_operation());

    expect(remote.received.single, hasLength(1));
    final refused = (await store.inRange(
      DateTime.utc(2026, 11, 30, 10),
      DateTime.utc(2026, 11, 30, 11),
    )).single;
    expect(refused.rejectedCode, 'validation_failed');
  });

  test('without consent nothing is sent', () async {
    await addBuckets(2);
    await handler.send(_operation());
    await grant();
    await grant(granted: false);
    await handler.send(_operation());

    expect(remote.received, isEmpty);
    expect(await store.pendingUpload(), hasLength(2));
  });
}

OutboxOperation _operation() => OutboxOperation(
  id: deviceUsageUploadOperationId,
  kind: deviceUsageUploadOperationKind,
  payload: '{}',
  createdAt: now,
  nextAttemptAt: now,
);
