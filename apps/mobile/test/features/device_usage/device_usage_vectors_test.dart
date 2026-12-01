import 'dart:convert';
import 'dart:io';

import 'package:flowwave_mobile/src/features/device_usage/domain/device_usage_category.dart';
import 'package:flowwave_mobile/src/features/device_usage/domain/device_usage_rules.dart';
import 'package:flutter_test/flutter_test.dart';

/// The same cases as packages/core/test/deviceUsageVectors.test.ts, so the
/// phone queues only buckets the API accepts (decision 0019).
void main() {
  final vectors = jsonDecode(
    File('../../packages/core/test-vectors/device-usage.json')
        .readAsStringSync(),
  ) as Map<String, Object?>;
  final now = DateTime.parse(vectors['now']! as String);
  final base = vectors['base']! as Map<String, Object?>;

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
    expect(c['categories'], [
      for (final category in DeviceUsageCategory.values) category.wireName,
    ]);
    expect(c['missingReasons'], deviceUsageMissingReasons);
    expect(c['maxBuckets'], DeviceUsageLimits.maxBuckets);
    expect(c['bucketMinutes'], DeviceUsageLimits.bucketMinutes);
    expect(c['maxCountPerBucket'], DeviceUsageLimits.maxCountPerBucket);
    expect(c['maxClockSkewSeconds'], DeviceUsageLimits.maxClockSkewSeconds);
  });

  group('bucket', () {
    for (final item in vectors['parse']! as List<Object?>) {
      final testCase = item! as Map<String, Object?>;
      test(testCase['name']! as String, () {
        void check() => validateDeviceUsageBucket(body(testCase), now);
        if (testCase['valid'] == true) {
          check();
        } else if (testCase['error'] != null) {
          // The server's privacy guard; the phone refuses the unknown key.
          expect(check, throwsA(isA<DeviceUsageViolation>()));
        } else {
          expect(
            check,
            throwsA(
              isA<DeviceUsageViolation>().having(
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
}
