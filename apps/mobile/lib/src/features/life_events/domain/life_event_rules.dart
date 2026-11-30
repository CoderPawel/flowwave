import '../../../core/text/note.dart';
import '../../../core/time/zoned_timestamp.dart';
import 'life_event.dart';

// The same rules as `lifeEvents` in @flowwave/core. Both are checked against
// packages/core/test-vectors/life-events.json (decision 0017).

/// The choices of each type, as stored. The app shows meal sizes as light,
/// normal and heavy, and the exercise intensity `hard` as intense.
const Map<LifeEventType, List<String>> lifeEventChoices = {
  LifeEventType.meal: ['small', 'medium', 'large'],
  LifeEventType.caffeine: ['coffee', 'tea', 'energy_drink', 'other'],
  LifeEventType.exercise: ['light', 'moderate', 'hard'],
  LifeEventType.rest: ['short_break', 'walk', 'nap', 'screen_free'],
  LifeEventType.focus: [],
  LifeEventType.sleep: [],
};

const List<String> caffeineAmounts = ['small', 'medium', 'large'];

/// Allowed length in minutes of the events that have a duration. A focus
/// session only has to end after it starts.
const Map<LifeEventType, ({int min, int max})> lifeEventDurationMinutes = {
  LifeEventType.exercise: (min: 1, max: 600),
  LifeEventType.rest: (min: 1, max: 720),
  LifeEventType.focus: (min: 0, max: 1440),
  LifeEventType.sleep: (min: 30, max: 1080),
};

const Duration lifeEventMaxClockSkew = Duration(seconds: 300);

/// The duration of a quick log before the user has logged that choice with
/// another duration.
Duration defaultLifeEventDuration(LifeEventType type, String choice) =>
    switch ((type, choice)) {
      (LifeEventType.rest, 'short_break') => const Duration(minutes: 10),
      (LifeEventType.rest, 'walk') => const Duration(minutes: 20),
      (LifeEventType.rest, 'nap') => const Duration(minutes: 20),
      (LifeEventType.rest, 'screen_free') => const Duration(minutes: 15),
      _ => const Duration(minutes: 30),
    };

/// An event that breaks a rule; [field] uses the API's field names.
class LifeEventRuleViolation implements Exception {
  const LifeEventRuleViolation(this.field, this.message);

  final String field;
  final String message;

  @override
  String toString() => 'LifeEventRuleViolation($field: $message)';
}

String? _choice(LifeEventType type, Object? value) {
  final choices = lifeEventChoices[type]!;
  if (choices.isEmpty) {
    if (value == null) return null;
    throw LifeEventRuleViolation('choice', 'A ${type.name} has no choice.');
  }
  if (value is! String || !choices.contains(value)) {
    throw LifeEventRuleViolation(
      'choice',
      'Expected one of: ${choices.join(', ')}.',
    );
  }
  return value;
}

String? _amount(LifeEventType type, Object? value) {
  if (value == null) return null;
  if (type != LifeEventType.caffeine) {
    throw const LifeEventRuleViolation('amount', 'Only caffeine has one.');
  }
  if (value is! String || !caffeineAmounts.contains(value)) {
    throw LifeEventRuleViolation(
      'amount',
      'Expected one of: ${caffeineAmounts.join(', ')}, or null.',
    );
  }
  return value;
}

String? _note(Object? value) {
  try {
    return normalizeNote(value);
  } on InvalidNote catch (error) {
    throw LifeEventRuleViolation('note', error.message);
  }
}

void _checkTimes(
  LifeEventType type,
  ZonedTimestamp startAt,
  ZonedTimestamp? endAt,
  DateTime now,
) {
  final latest = now.toUtc().add(lifeEventMaxClockSkew);
  final start = startAt.instant;
  if (start.isAfter(latest)) {
    throw const LifeEventRuleViolation('startAt', 'In the future.');
  }
  if (type.isInstant) {
    if (endAt != null) {
      throw LifeEventRuleViolation('endAt', 'A ${type.name} has one time.');
    }
    return;
  }
  if (endAt == null) {
    if (type == LifeEventType.focus) return;
    throw LifeEventRuleViolation('endAt', 'A ${type.name} needs an end.');
  }
  final end = endAt.instant;
  if (end.isAfter(latest)) {
    throw const LifeEventRuleViolation('endAt', 'In the future.');
  }
  final bounds = lifeEventDurationMinutes[type]!;
  final minutes = end.difference(start).inMilliseconds / 60000;
  if (!end.isAfter(start) || minutes < bounds.min || minutes > bounds.max) {
    throw LifeEventRuleViolation(
      'endAt',
      'Must be ${bounds.min} to ${bounds.max} minutes after the start.',
    );
  }
}

/// Checks [details] at [now] and returns them with the note normalized.
LifeEventDetails validateLifeEventDetails(
  LifeEventDetails details,
  DateTime now,
) {
  final valid = details.copyWith(
    choice: _choice(details.type, details.choice),
    amount: _amount(details.type, details.amount),
    note: _note(details.note),
  );
  _checkTimes(valid.type, valid.startAt, valid.endAt, now);
  return valid;
}

ZonedTimestamp _zoned(String field, Object? value) {
  if (value is! Map) {
    throw LifeEventRuleViolation(field, 'Expected a zoned timestamp.');
  }
  final utc = value['utc'];
  final zone = value['timeZone'];
  final offset = value['utcOffsetMinutes'];
  if (utc is! String || !utc.endsWith('Z') || DateTime.tryParse(utc) == null) {
    throw LifeEventRuleViolation(field, 'Expected a UTC instant ending in Z.');
  }
  if (zone is! String || zone.isEmpty || offset is! int) {
    throw LifeEventRuleViolation(field, 'Expected a time zone and offset.');
  }
  return ZonedTimestamp.at(
    DateTime.parse(utc),
    timeZone: zone,
    utcOffsetMinutes: offset,
  );
}

/// Validates an event in its API form, in the server's order, except that
/// the offset is not checked against the zone's rules. Used to keep the
/// phone's rules in step with the shared vectors.
({int version, LifeEventDetails details}) parseLifeEventRequest(
  Map<String, Object?> body,
  DateTime now,
) {
  final version = body['version'];
  if (version is! int || version < 1 || version > 2147483647) {
    throw const LifeEventRuleViolation('version', 'Expected a whole number.');
  }
  final type = LifeEventType.tryParse(body['type']);
  if (type == null) {
    throw const LifeEventRuleViolation('type', 'Unknown event type.');
  }
  final choice = _choice(type, body['choice']);
  final amount = _amount(type, body['amount']);
  final startAt = _zoned('startAt', body['startAt']);
  final rawEnd = body['endAt'];
  final endAt = rawEnd == null ? null : _zoned('endAt', rawEnd);
  final note = _note(body['note']);
  final deleted = body['deleted'];
  if (deleted is! bool) {
    throw const LifeEventRuleViolation('deleted', 'Expected true or false.');
  }
  _checkTimes(type, startAt, endAt, now);
  return (
    version: version,
    details: LifeEventDetails(
      type: type,
      startAt: startAt,
      endAt: endAt,
      choice: choice,
      amount: amount,
      note: note,
      deleted: deleted,
    ),
  );
}
