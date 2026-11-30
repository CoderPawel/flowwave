import '../../../core/time/zoned_timestamp.dart';
import 'check_in.dart';

// The same rules as `checkIn` in @flowwave/core. Both are checked against
// packages/core/test-vectors/check-in.json (decision 0016).

const int checkInFormVersion = 2;
const int checkInNoteMaxCharacters = 280;
const Duration checkInEditWindow = Duration(minutes: 15);
const Duration checkInMaxClockSkew = Duration(seconds: 300);

enum CheckInScale {
  energy(1, 10),
  focus(1, 10),
  overload(1, 10),
  mood(1, 5),
  sleepiness(1, 5),
  stress(1, 5);

  const CheckInScale(this.min, this.max);

  final int min;
  final int max;

  bool get isOptional => index >= CheckInScale.mood.index;

  /// Every value of the scale, lowest first.
  List<int> get options => [for (var v = min; v <= max; v++) v];
}

/// A check-in that breaks a rule; [field] uses the API's field names.
class CheckInRuleViolation implements Exception {
  const CheckInRuleViolation(this.field, this.message);

  final String field;
  final String message;

  @override
  String toString() => 'CheckInRuleViolation($field: $message)';
}

/// The check-in is older than 15 minutes and can no longer be changed.
class CheckInEditWindowClosed implements Exception {
  const CheckInEditWindowClosed(this.editableUntil);

  final DateTime editableUntil;

  @override
  String toString() => 'CheckInEditWindowClosed($editableUntil)';
}

/// Unicode code points, as PostgreSQL counts `varchar(280)`: an emoji is one.
int codePointLength(String text) => text.runes.length;

/// Trims the note with Dart's `String.trim`, whose character set the API
/// uses too; an empty note is no note.
String? normalizeCheckInNote(Object? value) {
  if (value == null) return null;
  if (value is! String) {
    throw const CheckInRuleViolation('note', 'Expected text or null.');
  }
  if (value.contains('\u0000')) {
    throw const CheckInRuleViolation('note', 'Must not contain NUL.');
  }
  // Unpaired surrogates appear as runes in the surrogate range.
  if (value.runes.any((r) => r >= 0xd800 && r <= 0xdfff)) {
    throw const CheckInRuleViolation('note', 'Must be valid Unicode text.');
  }
  final trimmed = value.trim();
  if (trimmed.isEmpty) return null;
  if (codePointLength(trimmed) > checkInNoteMaxCharacters) {
    throw const CheckInRuleViolation(
      'note',
      'At most $checkInNoteMaxCharacters characters.',
    );
  }
  return trimmed;
}

int _scaleValue(CheckInScale scale, Object? value) {
  if (value is! int || value < scale.min || value > scale.max) {
    throw CheckInRuleViolation(
      scale.name,
      'Expected a whole number from ${scale.min} to ${scale.max}.',
    );
  }
  return value;
}

int? _optionalScaleValue(CheckInScale scale, Object? value) =>
    value == null ? null : _scaleValue(scale, value);

/// Checks [values] and returns them with the note normalized.
CheckInValues validateCheckInValues(CheckInValues values) => CheckInValues(
  energy: _scaleValue(CheckInScale.energy, values.energy),
  focus: _scaleValue(CheckInScale.focus, values.focus),
  overload: _scaleValue(CheckInScale.overload, values.overload),
  mood: _optionalScaleValue(CheckInScale.mood, values.mood),
  sleepiness: _optionalScaleValue(CheckInScale.sleepiness, values.sleepiness),
  stress: _optionalScaleValue(CheckInScale.stress, values.stress),
  note: normalizeCheckInNote(values.note),
);

ZonedTimestamp _zoned(String field, Object? value) {
  if (value is! Map) {
    throw CheckInRuleViolation(field, 'Expected a zoned timestamp.');
  }
  final utc = value['utc'];
  final zone = value['timeZone'];
  final offset = value['utcOffsetMinutes'];
  if (utc is! String || !utc.endsWith('Z') || DateTime.tryParse(utc) == null) {
    throw CheckInRuleViolation(field, 'Expected a UTC instant ending in Z.');
  }
  if (zone is! String || zone.isEmpty || offset is! int) {
    throw CheckInRuleViolation(field, 'Expected a time zone and offset.');
  }
  return ZonedTimestamp.at(
    DateTime.parse(utc),
    timeZone: zone,
    utcOffsetMinutes: offset,
  );
}

/// Validates a check-in in its API form, as the server does, except that the
/// offset is not checked against the zone's rules: the phone creates its own
/// timestamps from the platform. Used to keep the phone's rules in step with
/// the shared vectors.
({
  int version,
  ZonedTimestamp recordedAt,
  ZonedTimestamp changedAt,
  CheckInValues values,
})
parseCheckInRequest(Map<String, Object?> body, DateTime now) {
  final version = body['version'];
  if (version is! int || version < 1 || version > 2147483647) {
    throw const CheckInRuleViolation('version', 'Expected a whole number.');
  }
  final recordedAt = _zoned('recordedAt', body['recordedAt']);
  final changedAt = _zoned('changedAt', body['changedAt']);
  final values = CheckInValues(
    energy: _scaleValue(CheckInScale.energy, body['energy']),
    focus: _scaleValue(CheckInScale.focus, body['focus']),
    overload: _scaleValue(CheckInScale.overload, body['overload']),
    mood: _optionalScaleValue(CheckInScale.mood, body['mood']),
    sleepiness: _optionalScaleValue(
      CheckInScale.sleepiness,
      body['sleepiness'],
    ),
    stress: _optionalScaleValue(CheckInScale.stress, body['stress']),
    note: normalizeCheckInNote(body['note']),
  );
  final latest = now.toUtc().add(checkInMaxClockSkew);
  final recorded = recordedAt.instant;
  final changed = changedAt.instant;
  if (recorded.isAfter(latest)) {
    throw const CheckInRuleViolation('recordedAt', 'In the future.');
  }
  if (changed.isAfter(latest)) {
    throw const CheckInRuleViolation('changedAt', 'In the future.');
  }
  if (changed.isBefore(recorded)) {
    throw const CheckInRuleViolation('changedAt', 'Before recordedAt.');
  }
  if (changed.difference(recorded) > checkInEditWindow) {
    throw const CheckInRuleViolation('changedAt', 'Edit window closed.');
  }
  return (
    version: version,
    recordedAt: recordedAt,
    changedAt: changedAt,
    values: values,
  );
}
