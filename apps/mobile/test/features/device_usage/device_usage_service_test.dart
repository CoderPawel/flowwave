import 'package:flowwave_mobile/src/core/database/app_database.dart';
import 'package:flowwave_mobile/src/core/ids.dart';
import 'package:flowwave_mobile/src/core/sync/drift_outbox_repository.dart';
import 'package:flowwave_mobile/src/core/time/zoned_timestamp.dart';
import 'package:flowwave_mobile/src/features/consent/data/drift_consent_repository.dart';
import 'package:flowwave_mobile/src/features/consent/domain/consent_catalog.dart';
import 'package:flowwave_mobile/src/features/consent/domain/consent_decision.dart';
import 'package:flowwave_mobile/src/features/consent/domain/consent_status.dart';
import 'package:flowwave_mobile/src/features/device_usage/data/drift_device_usage_store.dart';
import 'package:flowwave_mobile/src/features/device_usage/domain/device_usage_category.dart';
import 'package:flowwave_mobile/src/features/device_usage/domain/device_usage_rules.dart';
import 'package:flowwave_mobile/src/features/device_usage/domain/device_usage_service.dart';
import 'package:flowwave_mobile/src/features/device_usage/domain/usage_event.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_usage_stats.dart';
import '../../support/test_database.dart';

class CountingUploads implements DeviceUsageUploadQueue {
  int scheduled = 0;

  @override
  Future<void> schedule() async => scheduled++;
}

DateTime t(int day, int hour, int minute) =>
    DateTime.utc(2026, 11, day, hour, minute);

void main() {
  late AppDatabase db;
  late FixedZonedClock clock;
  late FakeUsageStats platform;
  late DriftDeviceUsageStore store;
  late DriftConsentRepository consent;
  late CountingUploads uploads;
  late DeviceUsageService service;

  setUp(() {
    db = inMemoryDatabase();
    clock = FixedZonedClock(t(30, 10, 10));
    platform = FakeUsageStats();
    store = DriftDeviceUsageStore(db);
    consent = DriftConsentRepository(
      db: db,
      outbox: DriftOutboxRepository(db),
      isSyncEnabled: () => false,
      now: clock.nowUtc,
    );
    uploads = CountingUploads();
    service = DeviceUsageService(
      platform: platform,
      store: store,
      consent: consent,
      clock: clock,
      uploads: uploads,
    );
  });

  tearDown(() => db.close());

  Future<void> decide(
    ConsentState state,
    DateTime at, {
    bool deleteCollectedData = false,
  }) => consent.record(
    ConsentDecision.create(
      id: newUuid(),
      type: ConsentType.deviceUsage,
      state: state,
      decidedAt: ZonedTimestamp.at(
        at,
        timeZone: 'Europe/Warsaw',
        utcOffsetMinutes: 60,
      ),
      deleteCollectedData: deleteCollectedData,
    ),
  );

  Future<List<DateTime>> starts() async => [
    for (final bucket in await store.inRange(t(1, 0, 0), t(31, 0, 0)))
      bucket.startUtc,
  ];

  test('without consent nothing is read or written', () async {
    platform.access = true;
    final report = await service.collectNow();

    expect(report.outcome, DeviceUsageCollectOutcome.noConsent);
    expect(platform.queries, isEmpty);
    expect(await starts(), isEmpty);
    expect(uploads.scheduled, 0);
  });

  test('without usage access the buckets since the consent are missing, '
      'never zero', () async {
    await decide(ConsentState.granted, t(30, 8, 5));
    final report = await service.collectNow();

    expect(report.outcome, DeviceUsageCollectOutcome.noAccess);
    expect(report.written, 3);
    expect(platform.queries, isEmpty);
    final buckets = await store.inRange(t(30, 0, 0), t(31, 0, 0));
    expect(buckets.map((b) => b.startUtc), [
      t(30, 8, 30),
      t(30, 9, 0),
      t(30, 9, 30),
    ], reason: 'the bucket in which the consent was given is not measured');
    expect(buckets.map((b) => b.missingReason), everyElement('no_consent'));
    expect(buckets.map((b) => b.measurement), everyElement(isNull));
    expect(uploads.scheduled, 1);
    expect((await store.state()).processedUntil, t(30, 10, 0));
  });

  test('the first run with access measures every complete bucket since the '
      'consent', () async {
    await decide(ConsentState.granted, t(30, 8, 5));
    platform
      ..access = true
      ..session('com.whatsapp', t(30, 8, 40), t(30, 8, 50))
      ..session('com.example.puzzle', t(30, 9, 35), t(30, 9, 45))
      ..declared = {'com.example.puzzle': 'game'};

    final report = await service.collectNow();

    expect(report.outcome, DeviceUsageCollectOutcome.measured);
    expect(platform.queries.single, (t(30, 4, 30), t(30, 10, 0)));
    expect(platform.declaredLookups.single, {'com.example.puzzle'});
    final buckets = await store.inRange(t(30, 0, 0), t(31, 0, 0));
    expect(buckets.map((b) => b.startUtc), [
      t(30, 8, 30),
      t(30, 9, 0),
      t(30, 9, 30),
    ]);
    final first = buckets[0].measurement!;
    expect(first.screenOnSeconds, 600);
    expect(first.unlockCount, 1);
    expect(first.secondsIn(DeviceUsageCategory.communication), 600);
    expect(buckets[1].measurement!.screenOnSeconds, 0);
    expect(buckets[2].measurement!.secondsIn(DeviceUsageCategory.games), 600);
    expect(buckets.first.timeZone, 'Europe/Warsaw');
    expect(buckets.first.utcOffsetMinutes, 60);
    final state = await store.state();
    expect(state.firstMeasuredAt, clock.current);
    expect(state.lastSuccessAt, clock.current);
    expect(state.lastErrorCode, isNull);
  });

  test('later runs recompute the last hour and rewrite only changed '
      'buckets', () async {
    await decide(ConsentState.granted, t(30, 8, 5));
    platform
      ..access = true
      ..session('com.whatsapp', t(30, 8, 40), t(30, 8, 50));
    await service.collectNow();
    uploads.scheduled = 0;

    clock.advance(const Duration(hours: 1));
    platform.session('com.android.chrome', t(30, 10, 35), t(30, 10, 40));
    final report = await service.collectNow();

    expect(platform.queries.last, (t(30, 5, 0), t(30, 11, 0)));
    expect(report.written, 2, reason: '10:00 and 10:30 are new');
    final buckets = await store.inRange(t(30, 0, 0), t(31, 0, 0));
    expect(buckets.map((b) => b.version), everyElement(1));
    expect(
      buckets.last.measurement!.secondsIn(DeviceUsageCategory.browser),
      300,
    );
    expect(uploads.scheduled, 1);

    // A late event in the recomputed hour changes that bucket only.
    clock.advance(const Duration(minutes: 30));
    platform.add(UsageEventType.keyguardHidden, t(30, 10, 45));
    final again = await service.collectNow();
    expect(again.written, 2, reason: '10:30 changed and 11:00 is new');
    final changed = (await store.inRange(t(30, 10, 30), t(30, 11, 0))).single;
    expect(changed.version, 2);
    expect(changed.measurement!.unlockCount, 2);

    // Nothing new: nothing is written and no upload is queued.
    uploads.scheduled = 0;
    final unchanged = await service.collectNow();
    expect(unchanged.written, 0);
    expect(uploads.scheduled, 0);
  });

  test(
    'time Android no longer has events for is recorded as unavailable',
    () async {
      await decide(ConsentState.granted, t(25, 10, 0));
      platform.access = true;

      await service.collectNow();

      final buckets = await store.inRange(t(1, 0, 0), t(31, 0, 0));
      final unavailable = buckets.where(
        (b) => b.missingReason == deviceUsageUnavailableReason,
      );
      expect(unavailable.first.startUtc, t(25, 10, 0));
      expect(unavailable.last.startUtc, t(27, 10, 0));
      expect(unavailable, hasLength(2 * 48 + 1));
      final measured = buckets.where((b) => !b.isMissing);
      expect(measured.first.startUtc, t(27, 10, 30));
      expect(measured.last.startUtc, t(30, 9, 30));
      expect(platform.queries.single.$1, t(27, 6, 30));
    },
  );

  test('buckets missing for lack of access are measured once access is '
      'granted', () async {
    await decide(ConsentState.granted, t(30, 8, 5));
    await service.collectNow();

    platform
      ..access = true
      ..session('com.whatsapp', t(30, 8, 40), t(30, 8, 50));
    clock.advance(const Duration(minutes: 30));
    await service.collectNow();

    final buckets = await store.inRange(t(30, 0, 0), t(31, 0, 0));
    expect(buckets.map((b) => b.isMissing), everyElement(isFalse));
    expect(buckets.first.version, 2);
    expect(buckets.first.measurement!.screenOnSeconds, 600);
    expect(platform.queries.single.$1, t(30, 4, 30));
  });

  test('a measured bucket is never replaced by a missing one when access is '
      'taken away', () async {
    await decide(ConsentState.granted, t(30, 8, 5));
    platform.access = true;
    await service.collectNow();

    platform.access = false;
    clock.advance(const Duration(minutes: 30));
    final report = await service.collectNow();

    expect(report.outcome, DeviceUsageCollectOutcome.noAccess);
    final buckets = await store.inRange(t(30, 0, 0), t(31, 0, 0));
    expect(buckets.where((b) => b.isMissing).map((b) => b.startUtc), [
      t(30, 10, 0),
    ]);
  });

  test('a failed read keeps the progress and stores the code', () async {
    await decide(ConsentState.granted, t(30, 8, 5));
    platform
      ..access = true
      ..failQueriesWith = 'read_failed';

    final report = await service.collectNow();

    expect(report.outcome, DeviceUsageCollectOutcome.failed);
    expect(report.errorCode, 'read_failed');
    final state = await store.state();
    expect(state.lastErrorCode, 'read_failed');
    expect(state.processedUntil, isNull);
    expect(await starts(), isEmpty);
  });

  test('concurrent runs share one read', () async {
    await decide(ConsentState.granted, t(30, 8, 5));
    platform.access = true;

    await Future.wait([service.collectNow(), service.collectNow()]);

    expect(platform.queries, hasLength(1));
  });

  test('allowing records the consent, schedules the job and opens the '
      'settings', () async {
    expect(await service.allow(), isTrue);

    final state = consentState(await consent.log(), ConsentType.deviceUsage);
    expect(state.isGranted, isTrue);
    expect(platform.scheduled, isTrue);
    expect(platform.settingsOpened, 1);
    expect((await service.access()).missingPermission, isTrue);

    platform.settingsAvailable = false;
    expect(await service.allow(), isFalse);
    expect(await consent.log(), hasLength(1), reason: 'granted only once');
  });

  test(
    'withdrawing with deletion stops the job and deletes the buckets',
    () async {
      await decide(ConsentState.granted, t(30, 8, 5));
      platform.access = true;
      await service.applySchedule();
      await service.collectNow();
      expect(await starts(), isNotEmpty);

      await service.withdraw(deleteData: true);

      final latest = latestConsentDecision(
        await consent.log(),
        ConsentType.deviceUsage,
      )!;
      expect(latest.state, ConsentState.revoked);
      expect(latest.deleteCollectedData, isTrue);
      expect(platform.scheduled, isFalse);
      expect(await starts(), isEmpty);
      expect((await store.state()).processedUntil, isNull);
      expect(
        (await service.collectNow()).outcome,
        DeviceUsageCollectOutcome.noConsent,
      );
    },
  );

  test('withdrawing without deletion keeps the buckets, and a new consent '
      'starts a new coverage', () async {
    await decide(ConsentState.granted, t(30, 8, 5));
    platform.access = true;
    await service.collectNow();
    clock.advance(const Duration(minutes: 5));

    await service.withdraw(deleteData: false);
    expect(await starts(), hasLength(3));

    clock.advance(const Duration(hours: 2));
    await decide(ConsentState.granted, clock.current);
    clock.advance(const Duration(hours: 1, minutes: 30));
    await service.collectNow();

    expect(await starts(), [
      t(30, 8, 30),
      t(30, 9, 0),
      t(30, 9, 30),
      t(30, 12, 30),
      t(30, 13, 0),
    ], reason: 'no bucket while the consent was withdrawn');
  });

  test('no package or app name is stored anywhere', () async {
    await decide(ConsentState.granted, t(30, 8, 5));
    platform
      ..access = true
      ..session('com.whatsapp', t(30, 8, 40), t(30, 8, 50))
      ..session('com.example.secret', t(30, 9, 5), t(30, 9, 10));
    await service.collectNow();

    for (final table in db.allTables) {
      final rows = await db
          .customSelect('SELECT * FROM ${table.actualTableName}')
          .get();
      for (final row in rows) {
        final text = row.data.values.join(' ');
        expect(text, isNot(contains('com.whatsapp')));
        expect(text, isNot(contains('com.example.secret')));
      }
    }
  });
}
