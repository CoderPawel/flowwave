import 'dart:convert';
import 'dart:io';

import 'package:flowwave_mobile/src/features/check_in/domain/check_in_rules.dart';
import 'package:flutter_test/flutter_test.dart';

/// The same cases as packages/core/test/checkInVectors.test.ts, so the phone
/// and the API accept and reject the same check-ins (decision 0016).
void main() {
  final vectors = jsonDecode(
    File('../../packages/core/test-vectors/check-in.json').readAsStringSync(),
  ) as Map<String, Object?>;
  final now = DateTime.parse(vectors['now']! as String);
  final base = vectors['base']! as Map<String, Object?>;

  Map<String, Object?> body(Map<String, Object?> testCase) {
    final result = {...base, ...?testCase['patch'] as Map<String, Object?>?};
    for (final key in (testCase['remove'] as List<Object?>?) ?? const []) {
      result.remove(key);
    }
    final repeat = testCase['noteRepeat'] as Map<String, Object?>?;
    if (repeat != null) {
      result['note'] =
          (repeat['text']! as String) * (repeat['times']! as int) +
          ((testCase['notePadding'] as String?) ?? '');
    }
    return result;
  }

  test('constants match the shared rules', () {
    final constants = vectors['constants']! as Map<String, Object?>;
    expect(constants['formVersion'], checkInFormVersion);
    expect(constants['noteMaxCharacters'], checkInNoteMaxCharacters);
    expect(constants['editWindowMinutes'], checkInEditWindow.inMinutes);
    expect(constants['maxClockSkewSeconds'], checkInMaxClockSkew.inSeconds);
    expect(constants['scales'], {
      for (final scale in CheckInScale.values)
        scale.name: [scale.min, scale.max],
    });
  });

  for (final raw in vectors['parse']! as List<Object?>) {
    final testCase = raw! as Map<String, Object?>;
    final name = testCase['name']! as String;
    test(
      'parse: $name',
      skip: testCase['serverOnly'] == true
          ? 'needs time zone rules; the phone creates its own timestamps'
          : false,
      () {
        final input = body(testCase);
        if (testCase['valid'] != true) {
          expect(
            () => parseCheckInRequest(input, now),
            throwsA(
              isA<CheckInRuleViolation>().having(
                (e) => e.field,
                'field',
                testCase['field'],
              ),
            ),
          );
          return;
        }
        final values = parseCheckInRequest(input, now).values;
        final actual = {
          'energy': values.energy,
          'focus': values.focus,
          'overload': values.overload,
          'mood': values.mood,
          'sleepiness': values.sleepiness,
          'stress': values.stress,
          'note': values.note,
        };
        final expected = testCase['expected'] as Map<String, Object?>? ?? {};
        for (final entry in expected.entries) {
          expect(actual[entry.key], entry.value, reason: entry.key);
        }
      },
    );
  }

  test('notes count characters, not UTF-16 units', () {
    expect(codePointLength('😀'), 1);
    expect('😀'.length, 2);
    expect(codePointLength('zażółć'), 6);
  });
}
