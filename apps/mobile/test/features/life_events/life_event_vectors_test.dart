import 'dart:convert';
import 'dart:io';

import 'package:flowwave_mobile/src/core/text/note.dart';
import 'package:flowwave_mobile/src/features/life_events/domain/life_event.dart';
import 'package:flowwave_mobile/src/features/life_events/domain/life_event_rules.dart';
import 'package:flutter_test/flutter_test.dart';

/// The same cases as packages/core/test/lifeEventVectors.test.ts, so the
/// phone and the API accept and reject the same events (decision 0017). The
/// write cases decide what the server stores and run in TypeScript only.
void main() {
  final vectors = jsonDecode(
    File('../../packages/core/test-vectors/life-events.json')
        .readAsStringSync(),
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
      result['note'] = (repeat['text']! as String) * (repeat['times']! as int);
    }
    return result;
  }

  test('constants match the shared rules', () {
    final constants = vectors['constants']! as Map<String, Object?>;
    expect(constants['types'], [for (final t in LifeEventType.values) t.name]);
    expect(constants['choices'], {
      for (final entry in lifeEventChoices.entries) entry.key.name: entry.value,
    });
    expect(constants['caffeineAmounts'], caffeineAmounts);
    expect(constants['durationMinutes'], {
      for (final entry in lifeEventDurationMinutes.entries)
        entry.key.name: [entry.value.min, entry.value.max],
    });
    expect(constants['noteMaxCharacters'], noteMaxCharacters);
    expect(constants['maxClockSkewSeconds'], lifeEventMaxClockSkew.inSeconds);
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
            () => parseLifeEventRequest(input, now),
            throwsA(
              isA<LifeEventRuleViolation>().having(
                (e) => e.field,
                'field',
                testCase['field'],
              ),
            ),
          );
          return;
        }
        final parsed = parseLifeEventRequest(input, now);
        final details = parsed.details;
        final actual = {
          'version': parsed.version,
          'type': details.type.name,
          'startAt': details.startAt.toJson(),
          'endAt': details.endAt?.toJson(),
          'choice': details.choice,
          'amount': details.amount,
          'note': details.note,
          'deleted': details.deleted,
        };
        final expected = testCase['expected'] as Map<String, Object?>? ?? {};
        for (final entry in expected.entries) {
          expect(actual[entry.key], entry.value, reason: entry.key);
        }
        expect(
          validateLifeEventDetails(details, now),
          details,
          reason: 'what the phone saves passes the same rules',
        );
      },
    );
  }
}
