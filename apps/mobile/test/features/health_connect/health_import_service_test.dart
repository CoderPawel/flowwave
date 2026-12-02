import 'dart:async';
import 'dart:convert';

import 'package:flowwave_mobile/src/core/database/app_database.dart';
import 'package:flowwave_mobile/src/core/errors/app_failure.dart';
import 'package:flowwave_mobile/src/core/sync/drift_outbox_repository.dart';
import 'package:flowwave_mobile/src/core/sync/sync_config.dart';
import 'package:flowwave_mobile/src/core/sync/sync_service.dart';
import 'package:flowwave_mobile/src/core/time/zone_rules.dart';
import 'package:flowwave_mobile/src/features/consent/data/drift_consent_repository.dart';
import 'package:flowwave_mobile/src/features/consent/domain/consent_catalog.dart';
import 'package:flowwave_mobile/src/features/consent/domain/consent_decision.dart';
import 'package:flowwave_mobile/src/features/consent/domain/consent_status.dart';
import 'package:flowwave_mobile/src/core/ids.dart';
import 'package:flowwave_mobile/src/features/health_connect/data/dio_health_import_remote_data_source.dart';
import 'package:flowwave_mobile/src/features/health_connect/data/drift_health_store.dart';
import 'package:flowwave_mobile/src/features/health_connect/data/health_upload_sync_handler.dart';
import 'package:flowwave_mobile/src/features/health_connect/domain/health_connect_platform.dart';
import 'package:flowwave_mobile/src/features/health_connect/domain/health_import_rules.dart';
import 'package:flowwave_mobile/src/features/health_connect/domain/health_import_service.dart';
import 'package:flowwave_mobile/src/features/health_connect/domain/health_metric.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_health_connect.dart';
import '../../support/test_database.dart';

/// Answers uploads like the API: `inserted` for every record unless
/// [respond] says otherwise. Records every body.
class FakeHealthImportRemote implements HealthImportRemoteDataSource {
  FutureOr<List<HealthImportResult>?> Function(Map<String, Object?> body)
  respond = (_) => null;
  final List<Map<String, Object?>> received = [];

  @override
  Future<List<HealthImportResult>> upload(Map<String, Object?> body) async {
    received.add(body);
    final answer = await respond(body);
    if (answer != null) return answer;
    return [
      for (final record in (body['records']! as List<Object?>))
        HealthImportResult(
          idempotencyKey:
              (record! as Map<String, Object?>)['idempotencyKey'] as String?,
          outcome: 'inserted',
        ),
    ];
  }
}

final DateTime now = DateTime.utc(2026, 11, 30, 10);
const String band = 'com.xiaomi.wearable';
const String phone = 'com.google.android.apps.fitness';

HealthConnectSleepSession sleepRecord(
  String id, {
  String origin = band,
  DateTime? start,
  DateTime? end,
  int? offset = 3600,
  List<HealthConnectSleepStage> stages = const [],
}) => HealthConnectSleepSession(
  id: id,
  origin: origin,
  lastModified: DateTime.utc(2026, 11, 30, 7),
  start: start ?? DateTime.utc(2026, 11, 29, 22),
  end: end ?? DateTime.utc(2026, 11, 30, 6),
  startOffsetSeconds: offset,
  endOffsetSeconds: offset,
  stages: stages,
);

HealthConnectRestingHeartRate restingRecord(
  String id,
  num bpm, {
  DateTime? time,
  int? offset = 3600,
  DateTime? modified,
}) => HealthConnectRestingHeartRate(
  id: id,
  origin: band,
  lastModified: modified ?? DateTime.utc(2026, 11, 30, 7),
  time: time ?? DateTime.utc(2026, 11, 30, 6, 30),
  offsetSeconds: offset,
  bpm: bpm,
);

void main() {
  late AppDatabase db;
  late FakeHealthConnect hc;
  late FixedZonedClock clock;
  late DriftHealthStore store;
  late DriftConsentRepository consent;
  late DriftOutboxRepository outbox;
  late FakeHealthImportRemote remote;
  late HealthUploadSyncHandler uploads;
  late HealthImportService service;
  late bool signedIn;

  setUp(() {
    db = inMemoryDatabase();
    hc = FakeHealthConnect();
    clock = FixedZonedClock(now);
    signedIn = false;
    outbox = DriftOutboxRepository(db);
    store = DriftHealthStore(db: db, isSyncEnabled: () => signedIn);
    consent = DriftConsentRepository(
      db: db,
      outbox: outbox,
      isSyncEnabled: () => signedIn,
      now: clock.nowUtc,
    );
    remote = FakeHealthImportRemote();
    uploads = HealthUploadSyncHandler(
      store: store,
      remote: remote,
      outbox: outbox,
      consent: consent,
      isSyncEnabled: () => signedIn,
      now: clock.nowUtc,
    );
    service = HealthImportService(
      platform: hc,
      store: store,
      consent: consent,
      clock: clock,
      uploads: uploads,
    );
  });

  tearDown(() => db.close());

  Future<void> allow(
    Iterable<HealthMetric> metrics, {
    bool permit = true,
  }) async {
    if (permit) hc.granted.addAll(metrics.map((m) => m.permission));
    await consent.record(
      ConsentDecision.create(
        id: newUuid(),
        type: ConsentType.healthData,
        sourceId: healthConnectSourceId,
        state: ConsentState.granted,
        scopes: metrics.map((m) => m.consentScope),
        decidedAt: await clock.now(),
      ),
    );
  }

  Future<List<HealthRecordRow>> rows(String kind) =>
      (db.select(db.healthRecords)..where((t) => t.kind.equals(kind))).get();

  Future<HealthConnectStatusCheck> healthConsent() async {
    final state = consentState(
      await consent.log(),
      ConsentType.healthData,
      sourceId: healthConnectSourceId,
    );
    return HealthConnectStatusCheck(state.status, state.scopes);
  }

  group('consent and permission', () {
    test('nothing is read without consent, even with permissions', () async {
      hc.granted.addAll(allHealthPermissions());
      hc.addSteps(
        FakeSteps(
          's1',
          band,
          now.subtract(const Duration(hours: 2)),
          now.subtract(const Duration(hours: 1)),
          500,
        ),
      );

      final report = await service.importNow();

      expect(report.read, isEmpty);
      expect(hc.aggregateCalls + hc.readCalls, 0);
      expect(await db.select(db.healthRecords).get(), isEmpty);
    });

    test('nothing is read with consent but without the permission', () async {
      await allow([HealthMetric.steps], permit: false);

      final report = await service.importNow();

      expect(report.read, isEmpty);
      expect(hc.aggregateCalls, 0);
    });

    test('Health Connect not installed reads nothing', () async {
      await allow(HealthMetric.values);
      hc.availabilityValue = HealthConnectAvailability.notInstalled;

      final report = await service.importNow();

      expect(report.availability, HealthConnectAvailability.notInstalled);
      expect(report.read, isEmpty);
    });

    test('connecting records consent for exactly the types allowed in the '
        'dialog', () async {
      hc.refuseOnRequest.addAll({
        HealthMetric.heartRate.permission,
        HealthMetric.exercise.permission,
      });

      final access = await service.connect(HealthMetric.values.toSet());

      final status = await healthConsent();
      expect(status.status, ConsentStatus.granted);
      expect(status.scopes, ['resting_heart_rate', 'sleep_duration', 'steps']);
      expect(access.canRead(HealthMetric.steps), isTrue);
      expect(access.canRead(HealthMetric.heartRate), isFalse);
    });

    test('allowing nothing in the dialog records nothing', () async {
      hc.refuseOnRequest.addAll(allHealthPermissions());

      await service.connect(HealthMetric.values.toSet());

      expect(await consent.log(), isEmpty);
      expect(hc.readCalls + hc.aggregateCalls, 0);
    });

    test('a permission switched off in Health Connect withdraws its scope '
        'and forgets its token; imported rows stay', () async {
      await allow([HealthMetric.steps, HealthMetric.sleep]);
      hc.put(HealthMetric.sleep, sleepRecord('n1'));
      await service.importNow();
      expect(await rows('sleep_session'), hasLength(1));

      hc.granted.remove(HealthMetric.sleep.permission);
      final report = await service.importNow();

      expect(report.revoked, {HealthMetric.sleep});
      expect(report.read, {HealthMetric.steps});
      expect((await healthConsent()).scopes, ['steps']);
      expect(await store.changesToken(HealthMetric.sleep), isNull);
      expect(await rows('sleep_session'), hasLength(1));
    });

    test('the last permission switched off records a withdrawal', () async {
      await allow([HealthMetric.steps]);
      await service.importNow();
      hc.granted.clear();

      final report = await service.importNow();

      expect(report.revoked, {HealthMetric.steps});
      expect((await healthConsent()).status, ConsentStatus.revoked);
    });

    test('disconnecting withdraws, revokes the permissions and can delete '
        'the data', () async {
      await allow([HealthMetric.sleep]);
      hc.put(HealthMetric.sleep, sleepRecord('n1'));
      await service.importNow();

      await service.disconnect(deleteData: true);

      final last = (await consent.log()).last;
      expect(last.state, ConsentState.revoked);
      expect(last.deleteCollectedData, isTrue);
      expect(last.toJson()['deleteCollectedData'], isTrue);
      expect(hc.revoked, isTrue);
      expect(await db.select(db.healthRecords).get(), isEmpty);
      expect(await db.select(db.healthSyncStates).get(), isEmpty);
    });

    test('disconnecting without deletion keeps the rows', () async {
      await allow([HealthMetric.sleep]);
      hc.put(HealthMetric.sleep, sleepRecord('n1'));
      await service.importNow();

      await service.disconnect(deleteData: false);

      expect((await consent.log()).last.deleteCollectedData, isNull);
      expect(await rows('sleep_session'), hasLength(1));
      expect(await db.select(db.healthSyncStates).get(), isEmpty);
    });
  });

  group('first import', () {
    test('steps are stored per UTC hour; hours without data have no row, '
        'never zero', () async {
      await allow([HealthMetric.steps]);
      hc.addSteps(
        FakeSteps(
          'a',
          band,
          DateTime.utc(2026, 11, 30, 8, 10),
          DateTime.utc(2026, 11, 30, 8, 40),
          1200,
        ),
      );
      hc.addSteps(
        FakeSteps(
          'b',
          band,
          DateTime.utc(2026, 11, 30, 8, 45),
          DateTime.utc(2026, 11, 30, 8, 55),
          34,
        ),
      );
      hc.addSteps(
        FakeSteps(
          'c',
          band,
          DateTime.utc(2026, 11, 29, 12),
          DateTime.utc(2026, 11, 29, 12, 5),
          0,
        ),
      );

      final report = await service.importNow();

      expect(report.read, {HealthMetric.steps});
      final stored = await rows('steps');
      expect(stored, hasLength(2));
      final morning = stored.singleWhere(
        (r) => r.startAtUtc == DateTime.utc(2026, 11, 30, 8),
      );
      expect(morning.stepCount, 1234);
      expect(morning.endAtUtc, DateTime.utc(2026, 11, 30, 9));
      expect(morning.sourceKey, healthConnectAggregateSourceKey);
      expect(morning.dataOrigins, [band]);
      expect(morning.startTimeZone, 'Europe/Warsaw');
      final zero = stored.singleWhere(
        (r) => r.startAtUtc == DateTime.utc(2026, 11, 29, 12),
      );
      expect(zero.stepCount, 0, reason: 'a measured zero stays zero');
      final state = await store.state(HealthMetric.steps);
      expect(state.hasChangesToken, isTrue);
      expect(state.lastSuccessAt, now);
      expect(state.oldestImportedAt, now.subtract(healthFirstImportWindow));
    });

    test(
      'steps from two apps are counted once (Health Connect priority)',
      () async {
        await allow([HealthMetric.steps]);
        hc.priority = [band];
        hc.addSteps(
          FakeSteps(
            'p',
            phone,
            DateTime.utc(2026, 11, 30, 8),
            DateTime.utc(2026, 11, 30, 8, 50),
            900,
          ),
        );
        hc.addSteps(
          FakeSteps(
            'w',
            band,
            DateTime.utc(2026, 11, 30, 8),
            DateTime.utc(2026, 11, 30, 8, 50),
            1000,
          ),
        );

        await service.importNow();

        final row = (await rows('steps')).single;
        expect(row.stepCount, 1000);
        expect(row.dataOrigins, [band, phone]..sort());
      },
    );

    test('heart rate buckets pool every measurement of 5 minutes', () async {
      await allow([HealthMetric.heartRate]);
      hc.addHeartRate(
        FakeHeartRate('h1', band, DateTime.utc(2026, 11, 30, 8, 5), 60),
      );
      hc.addHeartRate(
        FakeHeartRate('h2', phone, DateTime.utc(2026, 11, 30, 8, 7), 70),
      );
      hc.addHeartRate(
        FakeHeartRate('h3', band, DateTime.utc(2026, 11, 30, 8, 9), 74),
      );

      await service.importNow();

      final row = (await rows('heart_rate')).single;
      expect(row.startAtUtc, DateTime.utc(2026, 11, 30, 8, 5));
      expect(row.endAtUtc, DateTime.utc(2026, 11, 30, 8, 10));
      expect(row.minBpm, 60);
      expect(row.maxBpm, 74);
      expect(row.avgBpm, closeTo(68, 0.001));
      expect(row.sampleCount, 3);
    });

    test('records keep their origin; sleep without detailed stages has its '
        'stages missing; exercise types are mapped', () async {
      await allow([
        HealthMetric.restingHeartRate,
        HealthMetric.sleep,
        HealthMetric.exercise,
      ]);
      hc.put(HealthMetric.restingHeartRate, restingRecord('r1', 56));
      hc.put(
        HealthMetric.sleep,
        sleepRecord(
          'staged',
          stages: [
            HealthConnectSleepStage(
              start: DateTime.utc(2026, 11, 29, 22),
              end: DateTime.utc(2026, 11, 29, 23, 30),
              stage: HealthConnectSleepStageType.deep,
            ),
            HealthConnectSleepStage(
              start: DateTime.utc(2026, 11, 29, 23, 30),
              end: DateTime.utc(2026, 11, 30, 5),
              stage: HealthConnectSleepStageType.light,
            ),
            HealthConnectSleepStage(
              start: DateTime.utc(2026, 11, 30, 5),
              end: DateTime.utc(2026, 11, 30, 5, 10),
              stage: HealthConnectSleepStageType.awake,
            ),
          ],
        ),
      );
      hc.put(
        HealthMetric.sleep,
        sleepRecord(
          'plain',
          origin: phone,
          start: DateTime.utc(2026, 11, 28, 22),
          end: DateTime.utc(2026, 11, 29, 6),
          stages: [
            HealthConnectSleepStage(
              start: DateTime.utc(2026, 11, 28, 22),
              end: DateTime.utc(2026, 11, 29, 6),
              stage: 2,
            ),
          ],
        ),
      );
      hc.put(
        HealthMetric.exercise,
        HealthConnectExerciseSession(
          id: 'run',
          origin: band,
          lastModified: DateTime.utc(2026, 11, 30, 8),
          start: DateTime.utc(2026, 11, 30, 7),
          end: DateTime.utc(2026, 11, 30, 7, 40),
          startOffsetSeconds: 3600,
          endOffsetSeconds: 3600,
          exerciseType: 56,
        ),
      );

      await service.importNow();

      final resting = (await rows('resting_heart_rate')).single;
      expect(resting.bpm, 56);
      expect(resting.sourceKey, 'health_connect:$band');
      expect(resting.sourceRecordId, 'r1');
      expect(resting.endAtUtc, resting.startAtUtc);
      final sleeps = {
        for (final r in await rows('sleep_session')) r.sourceRecordId: r,
      };
      expect(sleeps['staged']!.deepMinutes, 90);
      expect(sleeps['staged']!.lightMinutes, 330);
      expect(sleeps['staged']!.awakeMinutes, 10);
      expect(sleeps['staged']!.remMinutes, isNull, reason: 'not recorded');
      expect(sleeps['staged']!.stagesMissingReason, isNull);
      expect(sleeps['plain']!.stagesMissingReason, 'source_unavailable');
      expect(sleeps['plain']!.deepMinutes, isNull);
      expect(sleeps['plain']!.sourceKey, 'health_connect:$phone');
      final run = (await rows('exercise_session')).single;
      expect(run.activityType, 'running');
    });

    test('values outside the allowed ranges are skipped, never clamped, and '
        'counted', () async {
      await allow([
        HealthMetric.steps,
        HealthMetric.restingHeartRate,
        HealthMetric.sleep,
      ]);
      hc.addSteps(
        FakeSteps(
          'huge',
          band,
          DateTime.utc(2026, 11, 30, 8),
          DateTime.utc(2026, 11, 30, 8, 30),
          200000,
        ),
      );
      hc.put(HealthMetric.restingHeartRate, restingRecord('high', 300));
      hc.put(
        HealthMetric.sleep,
        sleepRecord(
          'long',
          start: DateTime.utc(2026, 11, 28, 4),
          end: DateTime.utc(2026, 11, 29, 6),
        ),
      );

      final report = await service.importNow();

      expect(report.skipped, 3);
      expect(await db.select(db.healthRecords).get(), isEmpty);
      expect((await store.state(HealthMetric.steps)).skippedCount, 1);
      expect((await store.state(HealthMetric.sleep)).skippedCount, 1);
    });

    test('times keep the recorded offset with a zone that has it', () async {
      await allow([HealthMetric.restingHeartRate]);
      hc.put(HealthMetric.restingHeartRate, restingRecord('local', 50));
      hc.put(
        HealthMetric.restingHeartRate,
        restingRecord('travel', 51, offset: 3 * 3600),
      );
      hc.put(
        HealthMetric.restingHeartRate,
        restingRecord('india', 52, offset: 330 * 60),
      );
      hc.put(
        HealthMetric.restingHeartRate,
        restingRecord('none', 53, offset: null),
      );

      await service.importNow();

      final byId = {
        for (final r in await rows('resting_heart_rate')) r.sourceRecordId: r,
      };
      expect(byId['local']!.startTimeZone, 'Europe/Warsaw');
      expect(byId['local']!.startUtcOffsetMinutes, 60);
      expect(byId['travel']!.startTimeZone, 'Etc/GMT-3');
      expect(byId['travel']!.startUtcOffsetMinutes, 180);
      final india = byId['india']!;
      expect(india.startUtcOffsetMinutes, 330);
      expect(offsetMinutesAt(india.startTimeZone, india.startAtUtc), 330);
      expect(byId['none']!.startTimeZone, 'Europe/Warsaw');
      expect(byId['none']!.startUtcOffsetMinutes, 60);
    });
  });

  group('later imports', () {
    test('a new steps record aggregates its hour again', () async {
      await allow([HealthMetric.steps]);
      hc.addSteps(
        FakeSteps(
          'a',
          band,
          DateTime.utc(2026, 11, 30, 8, 10),
          DateTime.utc(2026, 11, 30, 8, 20),
          100,
        ),
      );
      await service.importNow();
      final aggregatesAfterFirst = hc.aggregateCalls;

      hc.addSteps(
        FakeSteps(
          'b',
          band,
          DateTime.utc(2026, 11, 30, 8, 30),
          DateTime.utc(2026, 11, 30, 8, 40),
          50,
        ),
      );
      clock.advance(const Duration(minutes: 20));
      final report = await service.importNow();

      final row = (await rows('steps')).single;
      expect(row.stepCount, 150);
      expect(row.version, 2);
      expect(report.changed, 1);
      expect(
        hc.aggregateCalls - aggregatesAfterFirst,
        1,
        reason: 'only the changed hour is aggregated',
      );
    });

    test('nothing changed: no new versions and nothing queued', () async {
      await allow([HealthMetric.steps, HealthMetric.sleep]);
      hc.addSteps(
        FakeSteps(
          'a',
          band,
          DateTime.utc(2026, 11, 30, 8, 10),
          DateTime.utc(2026, 11, 30, 8, 20),
          100,
        ),
      );
      hc.put(HealthMetric.sleep, sleepRecord('n1'));
      await service.importNow();

      final report = await service.importNow();

      expect(report.changed, 0);
      expect((await rows('steps')).single.version, 1);
    });

    test('changes are read page by page; deleted records become tombstones '
        'while signed in', () async {
      signedIn = true;
      await allow([HealthMetric.sleep]);
      await service.importNow();
      for (final id in ['n1', 'n2', 'n3']) {
        hc.put(
          HealthMetric.sleep,
          sleepRecord(
            id,
            start: DateTime.utc(2026, 11, 20 + id.codeUnitAt(1) - 48, 22),
            end: DateTime.utc(2026, 11, 21 + id.codeUnitAt(1) - 48, 6),
          ),
        );
      }
      hc.delete(HealthMetric.sleep, 'n2');

      await service.importNow();

      expect(hc.changesCalls, greaterThan(1));
      final byId = {
        for (final r in await rows('sleep_session')) r.sourceRecordId: r,
      };
      expect(byId.keys, containsAll(['n1', 'n3']));
      expect(byId['n1']!.deleted, isFalse);
      expect(
        byId['n2']!.deleted,
        isTrue,
        reason: 'an upload may already be on its way, so it is tombstoned',
      );

      hc.delete(HealthMetric.sleep, 'n1');
      await service.importNow();
      final n1 = (await rows('sleep_session'))
          .singleWhere((r) => r.sourceRecordId == 'n1');
      expect(n1.deleted, isTrue);
      expect(n1.version, 2);
    });

    test('without an account a deleted record is removed at once', () async {
      await allow([HealthMetric.sleep]);
      hc.put(HealthMetric.sleep, sleepRecord('n1'));
      await service.importNow();

      hc.delete(HealthMetric.sleep, 'n1');
      await service.importNow();

      expect(await rows('sleep_session'), isEmpty);
    });

    test(
      'a deleted steps record empties its hour, which is deleted too',
      () async {
        signedIn = true;
        await allow([HealthMetric.steps]);
        hc.addSteps(
          FakeSteps(
            'a',
            band,
            DateTime.utc(2026, 11, 30, 8, 10),
            DateTime.utc(2026, 11, 30, 8, 20),
            100,
          ),
        );
        hc.addSteps(
          FakeSteps(
            'b',
            band,
            DateTime.utc(2026, 11, 30, 6, 10),
            DateTime.utc(2026, 11, 30, 6, 20),
            70,
          ),
        );
        await service.importNow();

        hc.deleteSteps('a');
        await service.importNow();

        final byStart = {for (final r in await rows('steps')) r.startAtUtc: r};
        expect(byStart[DateTime.utc(2026, 11, 30, 8)]!.deleted, isTrue);
        expect(byStart[DateTime.utc(2026, 11, 30, 6)]!.deleted, isFalse);
        expect(byStart[DateTime.utc(2026, 11, 30, 6)]!.version, 1);
      },
    );

    test(
      'an expired token is replaced and the recent days read again',
      () async {
        await allow([HealthMetric.sleep]);
        await service.importNow();
        clock.advance(const Duration(days: 40));
        hc.records[HealthMetric.sleep]!['late'] = sleepRecord(
          'late',
          start: DateTime.utc(2027, 1, 7, 22),
          end: DateTime.utc(2027, 1, 8, 6),
        );
        hc.records[HealthMetric.sleep]!['ancient'] = sleepRecord(
          'ancient',
          start: DateTime.utc(2026, 11, 1, 22),
          end: DateTime.utc(2026, 11, 2, 6),
        );
        hc.expireTokens();

        final report = await service.importNow();

        expect(report.errors, isEmpty);
        final ids = {
          for (final r in await rows('sleep_session')) r.sourceRecordId,
        };
        expect(ids, {'late'}, reason: 'at most 30 days are read again');
        final state = await store.state(HealthMetric.sleep);
        expect(state.hasChangesToken, isTrue);
        expect(state.lastSuccessAt, clock.nowUtc());
      },
    );

    test('a failing read keeps the token and records the error code', () async {
      await allow([HealthMetric.sleep]);
      await service.importNow();
      final token = await store.changesToken(HealthMetric.sleep);
      hc.failures['changes'] = 'rate_limited';
      clock.advance(const Duration(minutes: 30));

      final report = await service.importNow();

      expect(report.errors, {HealthMetric.sleep: 'rate_limited'});
      final state = await store.state(HealthMetric.sleep);
      expect(state.lastErrorCode, 'rate_limited');
      expect(state.lastSuccessAt, now);
      expect(state.lastAttemptAt, clock.nowUtc());
      expect(await store.changesToken(HealthMetric.sleep), token);
    });

    test('reading everything again recognises unchanged records', () async {
      await allow([HealthMetric.sleep, HealthMetric.steps]);
      hc.put(HealthMetric.sleep, sleepRecord('n1'));
      hc.addSteps(
        FakeSteps(
          'a',
          band,
          DateTime.utc(2026, 11, 30, 8, 10),
          DateTime.utc(2026, 11, 30, 8, 20),
          100,
        ),
      );
      await service.importNow();

      final report = await service.importNow(readEverythingAgain: true);

      expect(report.changed, 0);
      expect((await rows('sleep_session')).single.version, 1);
    });

    test(
      'older history needs its permission and reads up to 90 days',
      () async {
        await allow([HealthMetric.sleep]);
        hc.records[HealthMetric.sleep]!['old'] = sleepRecord(
          'old',
          start: DateTime.utc(2026, 9, 20, 22),
          end: DateTime.utc(2026, 9, 21, 6),
        );
        await service.importNow();
        expect(await rows('sleep_session'), isEmpty);

        hc.refuseOnRequest.add(healthHistoryPermission);
        expect(await service.importHistory(), isFalse);

        hc.refuseOnRequest.clear();
        expect(await service.importHistory(), isTrue);

        expect((await rows('sleep_session')).single.sourceRecordId, 'old');
        expect(
          (await store.state(HealthMetric.sleep)).oldestImportedAt,
          now.subtract(healthHistoryWindow),
        );
      },
    );
  });

  group('upload', () {
    Future<List<Map<String, Object?>>> sentRecords() async => [
      for (final body in remote.received)
        ...(body['records']! as List<Object?>).cast<Map<String, Object?>>(),
    ];

    Future<List<OutboxOperationRow>> healthOperations() => (db.select(
      db.outboxOperations,
    )..where((t) => t.kind.equals(healthUploadOperationKind))).get();

    SyncService syncService() => SyncService(
      outbox: outbox,
      handlers: [uploads],
      isEnabled: () => signedIn,
      now: clock.nowUtc,
    );

    test(
      'without an account rows stay on the phone and nothing is queued',
      () async {
        await allow([HealthMetric.sleep]);
        hc.put(HealthMetric.sleep, sleepRecord('n1'));

        await service.importNow();

        expect(await store.hasPendingUpload(), isTrue);
        expect(await db.select(db.outboxOperations).get(), isEmpty);
      },
    );

    test('signed in, one operation uploads every waiting row with its '
        'sources; a repeat sends nothing', () async {
      signedIn = true;
      await allow([HealthMetric.sleep, HealthMetric.steps]);
      hc.put(HealthMetric.sleep, sleepRecord('n1'));
      hc.addSteps(
        FakeSteps(
          'a',
          band,
          DateTime.utc(2026, 11, 30, 8, 10),
          DateTime.utc(2026, 11, 30, 8, 20),
          100,
        ),
      );
      await service.importNow();

      final queued = await healthOperations();
      expect(queued.single.id, healthUploadOperationId);
      expect(queued.single.kind, healthUploadOperationKind);
      expect(jsonDecode(queued.single.payload), contains('importRun'));

      final report = await syncService().syncNow();

      expect(report.sent, greaterThanOrEqualTo(1));
      final body = remote.received.single;
      expect(
        body['sources'],
        unorderedEquals([
          {
            'sourceKey': healthConnectAggregateSourceKey,
            'providerPackage': null,
          },
          {'sourceKey': 'health_connect:$band', 'providerPackage': band},
        ]),
      );
      final records = await sentRecords();
      expect(records, hasLength(2));
      for (final record in records) {
        validateHealthImportRecord(record, {
          healthConnectAggregateSourceKey,
          'health_connect:$band',
        }, clock.nowUtc());
      }
      expect(await store.hasPendingUpload(), isFalse);
      expect(await healthOperations(), isEmpty);

      await service.importNow();
      await syncService().syncNow();
      expect(remote.received, hasLength(1));
    });

    test('rows are sent in batches of at most 200', () async {
      signedIn = true;
      await allow([HealthMetric.restingHeartRate]);
      for (var i = 0; i < 450; i++) {
        hc.records[HealthMetric.restingHeartRate]!['r$i'] = restingRecord(
          'r$i',
          55,
          time: DateTime.utc(2026, 11, 1).add(Duration(hours: i)),
        );
      }
      hc.pageSize = 1000;
      await service.importNow();

      await syncService().syncNow();

      expect(remote.received.map((b) => (b['records']! as List).length), [
        200,
        200,
        50,
      ]);
      expect(await store.hasPendingUpload(), isFalse);
    });

    test('a refused record is marked and not sent again until it changes; '
        'the others are stored', () async {
      signedIn = true;
      await allow([HealthMetric.restingHeartRate]);
      hc.put(HealthMetric.restingHeartRate, restingRecord('good', 55));
      hc.put(
        HealthMetric.restingHeartRate,
        restingRecord('bad', 56, time: DateTime.utc(2026, 11, 29, 6)),
      );
      await service.importNow();
      remote.respond = (body) => [
        for (final record
            in (body['records']! as List<Object?>).cast<Map<String, Object?>>())
          record['sourceRecordId'] == 'bad'
              ? const HealthImportResult(
                  idempotencyKey: null,
                  outcome: 'rejected',
                  code: 'validation_failed',
                )
              : const HealthImportResult(
                  idempotencyKey: null,
                  outcome: 'inserted',
                ),
      ];

      await syncService().syncNow();

      final bad = (await rows('resting_heart_rate'))
          .singleWhere((r) => r.sourceRecordId == 'bad');
      expect(bad.rejectedVersion, bad.version);
      expect(bad.rejectedCode, 'validation_failed');
      expect(await store.hasPendingUpload(), isFalse);

      hc.put(
        HealthMetric.restingHeartRate,
        restingRecord(
          'bad',
          57,
          time: DateTime.utc(2026, 11, 29, 6),
          modified: DateTime.utc(2026, 11, 30, 9),
        ),
      );
      await service.importNow();
      expect(await store.hasPendingUpload(), isTrue);
    });

    test('a failed request keeps the rows waiting and retries later', () async {
      signedIn = true;
      await allow([HealthMetric.sleep]);
      hc.put(HealthMetric.sleep, sleepRecord('n1'));
      await service.importNow();
      remote.respond = (_) => throw const AppFailure.network();

      final report = await syncService().syncNow();

      expect(report.stop, SyncStop.willRetry);
      expect(await store.hasPendingUpload(), isTrue);
      final operation = (await healthOperations()).single;
      expect(operation.attempts, 1);

      remote.respond = (_) => null;
      clock.advance(const Duration(minutes: 5));
      await syncService().syncNow();
      expect(await store.hasPendingUpload(), isFalse);
    });

    test('a deletion is uploaded as a tombstone and then removed', () async {
      signedIn = true;
      await allow([HealthMetric.sleep]);
      hc.put(HealthMetric.sleep, sleepRecord('n1'));
      await service.importNow();
      await syncService().syncNow();

      hc.delete(HealthMetric.sleep, 'n1');
      await service.importNow();
      await syncService().syncNow();

      final tombstone = (await sentRecords()).last;
      expect(tombstone['deleted'], isTrue);
      expect(tombstone.containsKey('start'), isFalse);
      expect(await rows('sleep_session'), isEmpty);
    });

    test('without consent nothing is sent, and the rows wait', () async {
      signedIn = true;
      await allow([HealthMetric.sleep]);
      hc.put(HealthMetric.sleep, sleepRecord('n1'));
      await service.importNow();
      await consent.record(
        ConsentDecision.create(
          id: newUuid(),
          type: ConsentType.healthData,
          sourceId: healthConnectSourceId,
          state: ConsentState.revoked,
          decidedAt: await clock.now(),
        ),
      );

      await syncService().syncNow();

      expect(remote.received, isEmpty);
      expect(await store.hasPendingUpload(), isTrue);
    });

    test('consent withdrawn during the upload: the next batch is not sent '
        'and the rest waits', () async {
      signedIn = true;
      await allow([HealthMetric.sleep]);
      hc
        ..put(HealthMetric.sleep, sleepRecord('n1'))
        ..put(
          HealthMetric.sleep,
          sleepRecord(
            'n2',
            start: DateTime.utc(2026, 11, 28, 22),
            end: DateTime.utc(2026, 11, 29, 6),
          ),
        );
      await service.importNow();
      final oneAtATime = HealthUploadSyncHandler(
        store: store,
        remote: remote,
        outbox: outbox,
        consent: consent,
        isSyncEnabled: () => signedIn,
        config: SyncConfig(maxBatchSize: 1),
        now: clock.nowUtc,
      );
      remote.respond = (_) async {
        await consent.record(
          ConsentDecision.create(
            id: newUuid(),
            type: ConsentType.healthData,
            sourceId: healthConnectSourceId,
            state: ConsentState.revoked,
            decidedAt: await clock.now(),
          ),
        );
        return null;
      };

      await SyncService(
        outbox: outbox,
        handlers: [oneAtATime],
        isEnabled: () => signedIn,
        now: clock.nowUtc,
      ).syncNow();

      expect(remote.received, hasLength(1));
      expect(await store.pendingUpload(), hasLength(1));
    });

    test('a record the server refuses for missing consent waits instead of '
        'being refused', () async {
      signedIn = true;
      await allow([HealthMetric.sleep]);
      hc.put(HealthMetric.sleep, sleepRecord('n1'));
      await service.importNow();
      remote.respond = (body) => [
        for (final _ in body['records']! as List<Object?>)
          const HealthImportResult(
            idempotencyKey: null,
            outcome: 'rejected',
            code: 'consent_required',
          ),
      ];

      await syncService().syncNow();

      final row = (await rows('sleep_session')).single;
      expect(row.rejectedVersion, isNull);
      expect(await store.hasPendingUpload(), isTrue);
      expect(await healthOperations(), isEmpty);
    });
  });
}

class HealthConnectStatusCheck {
  HealthConnectStatusCheck(this.status, this.scopes);

  final ConsentStatus status;
  final List<String> scopes;
}
