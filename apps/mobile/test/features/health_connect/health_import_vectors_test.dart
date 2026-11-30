import 'dart:convert';
import 'dart:io';

import 'package:flowwave_mobile/src/features/health_connect/domain/health_import_rules.dart';
import 'package:flutter_test/flutter_test.dart';

/// The same cases as packages/core/test/healthImportVectors.test.ts, so the
/// phone queues only records the API accepts and picks the same sessions
/// (decision 0018).
void main() {
  final vectors = jsonDecode(
    File('../../packages/core/test-vectors/health-import.json')
        .readAsStringSync(),
  ) as Map<String, Object?>;
  final now = DateTime.parse(vectors['now']! as String);
  final base = vectors['base']! as Map<String, Object?>;
  final sourceKeys = {
    for (final source in (vectors['sources']! as List<Object?>))
      (source! as Map<String, Object?>)['sourceKey']! as String,
  };

  Map<String, Object?> body(Map<String, Object?> testCase) {
    final result = {
      ...base[testCase['base']]! as Map<String, Object?>,
      ...?testCase['patch'] as Map<String, Object?>?,
    };
    for (final key in (testCase['remove'] as List<Object?>?) ?? const []) {
      result.remove(key);
    }
    return result;
  }

  test('the constants match the code', () {
    final c = vectors['constants']! as Map<String, Object?>;
    expect(c['kinds'], healthImportRecordKinds);
    expect(c['activityTypes'], healthActivityTypes);
    expect(c['aggregateSourceKey'], healthConnectAggregateSourceKey);
    expect(c['maxRecords'], HealthImportLimits.maxRecords);
    expect(c['stepsPerHourMax'], HealthImportLimits.stepsPerHourMax);
    expect(c['heartRate'], [
      HealthImportLimits.heartRateMin,
      HealthImportLimits.heartRateMax,
    ]);
    expect(c['sessionMaxMinutes'], HealthImportLimits.sessionMaxMinutes);
    expect(c['bucketMinutes'], HealthImportLimits.bucketMinutes);
    expect(c['maxClockSkewSeconds'], HealthImportLimits.maxClockSkewSeconds);
  });

  group('record', () {
    for (final item in vectors['parse']! as List<Object?>) {
      final testCase = item! as Map<String, Object?>;
      test(testCase['name']! as String, () {
        void check() =>
            validateHealthImportRecord(body(testCase), sourceKeys, now);
        if (testCase['valid'] == true) {
          check();
        } else {
          expect(
            check,
            throwsA(
              isA<HealthRecordViolation>().having(
                (v) => v.field,
                'field',
                testCase['field'],
              ),
            ),
          );
        }
      });
    }
  });

  group('sources', () {
    for (final item in vectors['sourceCases']! as List<Object?>) {
      final testCase = item! as Map<String, Object?>;
      test(testCase['name']! as String, () {
        void check() => validateHealthImportSources(testCase['sources']);
        if (testCase['valid'] == true) {
          check();
        } else {
          expect(
            check,
            throwsA(
              isA<HealthRecordViolation>().having(
                (v) => v.field,
                'field',
                testCase['field'],
              ),
            ),
          );
        }
      });
    }
  });

  group('selectSessions', () {
    for (final item in vectors['selectSessions']! as List<Object?>) {
      final testCase = item! as Map<String, Object?>;
      test(testCase['name']! as String, () {
        final sessions = [
          for (final raw
              in (testCase['sessions']! as List<Object?>)
                  .cast<Map<String, Object?>>())
            SessionCandidate(
              id: raw['id']! as String,
              origin: raw['origin']! as String,
              start: DateTime.parse(raw['startUtc']! as String),
              end: DateTime.parse(raw['endUtc']! as String),
              hasStages: raw['hasStages'] == true,
            ),
        ];
        expect(
          selectSessions(sessions).map((s) => s.id).toList(),
          testCase['expected'],
        );
      });
    }
  });

  group('selectDailyValues', () {
    for (final item in vectors['selectDailyValues']! as List<Object?>) {
      final testCase = item! as Map<String, Object?>;
      test(testCase['name']! as String, () {
        final values = [
          for (final raw
              in (testCase['values']! as List<Object?>)
                  .cast<Map<String, Object?>>())
            DailyValueCandidate(
              id: raw['id']! as String,
              origin: raw['origin']! as String,
              at: DateTime.parse(raw['atUtc']! as String),
              localDate: raw['localDate']! as String,
            ),
        ];
        expect(
          selectDailyValues(values).map((v) => v.id).toList(),
          testCase['expected'],
        );
      });
    }
  });
}
