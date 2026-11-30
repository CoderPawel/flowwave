import 'dart:math' as math;

import '../../../core/time/zone_rules.dart';
import '../../../core/time/zoned_timestamp.dart';

// The same rules as `healthImport` in @flowwave/core. Both are checked
// against packages/core/test-vectors/health-import.json (decision 0018).

const List<String> healthImportRecordKinds = [
  'steps',
  'heart_rate',
  'resting_heart_rate',
  'sleep_session',
  'exercise_session',
];

const List<String> healthActivityTypes = [
  'walking',
  'running',
  'cycling',
  'strength_training',
  'sports',
  'other',
];

const String healthConnectAggregateSourceKey = 'health_connect:aggregate';
const String healthConnectSourceKeyPrefix = 'health_connect:';

/// Origin of sessions entered by hand; they win over imported ones.
const String manualEntryOrigin = 'manual_entry';

abstract final class HealthImportLimits {
  static const int maxRecords = 200;
  static const int maxSources = 50;
  static const int maxDataOrigins = 20;
  static const int maxKeyLength = 200;
  static const int maxPackageLength = 150;
  static const int stepsPerHourMax = 100000;
  static const int heartRateMin = 20;
  static const int heartRateMax = 250;
  static const int sessionMaxMinutes = 1440;
  static const Map<String, int> bucketMinutes = {'steps': 60, 'heart_rate': 5};
  static const int maxClockSkewSeconds = 300;
}

const List<String> missingReasons = [
  'not_recorded',
  'user_skipped',
  'no_consent',
  'source_unavailable',
];

final RegExp _androidPackage = RegExp(
  r'^[A-Za-z][A-Za-z0-9_]*(\.[A-Za-z][A-Za-z0-9_]*)*$',
);

/// A record or source that breaks a rule; [field] uses the API's names.
class HealthRecordViolation implements Exception {
  const HealthRecordViolation(this.field, this.message);

  final String field;
  final String message;

  @override
  String toString() => 'HealthRecordViolation($field: $message)';
}

Map<String, Object?> _object(String field, Object? value) {
  if (value is! Map) throw HealthRecordViolation(field, 'Expected an object.');
  return value.cast<String, Object?>();
}

String _key(String field, Object? value) {
  if (value is! String ||
      value.trim().isEmpty ||
      value.length > HealthImportLimits.maxKeyLength) {
    throw HealthRecordViolation(field, 'Expected a non-blank string.');
  }
  return value;
}

bool isAndroidPackage(Object? value) =>
    value is String &&
    value.length <= HealthImportLimits.maxPackageLength &&
    _androidPackage.hasMatch(value);

String _package(String field, Object? value) {
  if (!isAndroidPackage(value)) {
    throw HealthRecordViolation(field, 'Expected an Android package name.');
  }
  return value! as String;
}

DateTime _instant(String field, Object? value) {
  if (value is! String || !value.endsWith('Z')) {
    throw HealthRecordViolation(field, 'Expected a UTC instant ending in Z.');
  }
  return DateTime.tryParse(value) ??
      (throw HealthRecordViolation(field, 'Not a valid date-time.'));
}

DateTime _zoned(String field, Object? value) {
  if (value is! Map) {
    throw HealthRecordViolation(field, 'Expected a zoned timestamp.');
  }
  final instant = _instant(field, value['utc']);
  final zone = value['timeZone'];
  final offset = value['utcOffsetMinutes'];
  if (zone is! String || offset is! int) {
    throw HealthRecordViolation(field, 'Expected a time zone and offset.');
  }
  if (offsetMinutesAt(zone, instant) != offset) {
    throw HealthRecordViolation(field, 'The offset does not match the zone.');
  }
  return instant;
}

int _integerIn(String field, Object? value, int min, int max) {
  if (value is! num || value != value.roundToDouble()) {
    throw HealthRecordViolation(field, 'Expected a whole number.');
  }
  if (value < min || value > max) {
    throw HealthRecordViolation(field, 'Expected $min to $max.');
  }
  return value.toInt();
}

num _numberIn(String field, Object? value, int min, int max) {
  if (value is! num || !value.isFinite || value < min || value > max) {
    throw HealthRecordViolation(field, 'Expected a number from $min to $max.');
  }
  return value;
}

void _origins(Object? value) {
  if (value is! List ||
      value.isEmpty ||
      value.length > HealthImportLimits.maxDataOrigins) {
    throw const HealthRecordViolation('dataOrigins', 'Expected packages.');
  }
  for (final (index, origin) in value.indexed) {
    _package('dataOrigins[$index]', origin);
  }
}

/// Checks the source list of a batch, as the API does.
void validateHealthImportSources(Object? value) {
  if (value is! List || value.length > HealthImportLimits.maxSources) {
    throw const HealthRecordViolation('sources', 'Too many sources.');
  }
  final seen = <String>{};
  for (final (index, item) in value.indexed) {
    final body = _object('sources[$index]', item);
    final key = _key('sources[$index].sourceKey', body['sourceKey']);
    if (!seen.add(key)) {
      throw HealthRecordViolation('sources[$index].sourceKey', 'Twice.');
    }
    if (key == healthConnectAggregateSourceKey) {
      if (body['providerPackage'] != null) {
        throw HealthRecordViolation(
          'sources[$index].providerPackage',
          'The aggregate source has no provider.',
        );
      }
      continue;
    }
    if (!key.startsWith(healthConnectSourceKeyPrefix)) {
      throw HealthRecordViolation('sources[$index].sourceKey', 'Not ours.');
    }
    final package = _package(
      'sources[$index].providerPackage',
      body['providerPackage'],
    );
    if (key != '$healthConnectSourceKeyPrefix$package') {
      throw HealthRecordViolation(
        'sources[$index].sourceKey',
        'Must be built from the provider package.',
      );
    }
  }
}

void _window(String kind, DateTime start, DateTime end) {
  final minutes = HealthImportLimits.bucketMinutes[kind]!;
  if (end.difference(start) != Duration(minutes: minutes)) {
    throw HealthRecordViolation('end', 'A bucket lasts $minutes minutes.');
  }
  if (start.millisecondsSinceEpoch % (minutes * 60000) != 0) {
    throw HealthRecordViolation('start', 'Not on a $minutes-minute boundary.');
  }
}

double _session(DateTime start, DateTime end) {
  final minutes = end.difference(start).inMilliseconds / 60000;
  if (minutes <= 0 || minutes > HealthImportLimits.sessionMaxMinutes) {
    throw const HealthRecordViolation('end', 'Too short or too long.');
  }
  return minutes;
}

void _notFuture(String field, DateTime at, DateTime now) {
  final latest = now.add(
    const Duration(seconds: HealthImportLimits.maxClockSkewSeconds),
  );
  if (at.isAfter(latest)) {
    throw HealthRecordViolation(field, 'In the future.');
  }
}

void _stages(Object? value, double sessionMinutes) {
  final body = _object('stages', value);
  if (body['status'] == 'missing') {
    if (!missingReasons.contains(body['reason'])) {
      throw const HealthRecordViolation('stages.reason', 'Unknown reason.');
    }
    return;
  }
  if (body['status'] != 'present') {
    throw const HealthRecordViolation('stages.status', 'Unknown status.');
  }
  var total = 0;
  var any = false;
  for (final field in [
    'deepMinutes',
    'lightMinutes',
    'remMinutes',
    'awakeMinutes',
  ]) {
    final raw = body[field];
    if (raw == null) continue;
    any = true;
    total += _integerIn('stages.$field', raw, 0, 1440);
  }
  if (!any) {
    throw const HealthRecordViolation('stages', 'No stage durations.');
  }
  if (total > sessionMinutes.ceil()) {
    throw const HealthRecordViolation('stages', 'Longer than the session.');
  }
}

/// Checks one upload record against the sources listed in its batch, as the
/// API does. The phone runs it before queueing a record, so an invalid one
/// is skipped instead of rejected.
void validateHealthImportRecord(
  Object? value,
  Set<String> sourceKeys,
  DateTime now,
) {
  final body = _object('record', value);
  final kind = body['kind'];
  if (kind is! String || !healthImportRecordKinds.contains(kind)) {
    throw const HealthRecordViolation('kind', 'Unknown kind.');
  }
  final sourceKey = _key('sourceKey', body['sourceKey']);
  if (!sourceKeys.contains(sourceKey)) {
    throw const HealthRecordViolation('sourceKey', 'Not in the batch.');
  }
  final aggregated = kind == 'steps' || kind == 'heart_rate';
  if (aggregated != (sourceKey == healthConnectAggregateSourceKey)) {
    throw const HealthRecordViolation('sourceKey', 'Wrong source.');
  }
  if (aggregated) {
    if (body['sourceRecordId'] != null) {
      throw const HealthRecordViolation('sourceRecordId', 'Not for buckets.');
    }
  } else {
    _key('sourceRecordId', body['sourceRecordId']);
  }
  _key('idempotencyKey', body['idempotencyKey']);
  _instant('sourceUpdatedAt', body['sourceUpdatedAt']);
  final deleted = body['deleted'];
  if (deleted is! bool) {
    throw const HealthRecordViolation('deleted', 'Expected true or false.');
  }
  if (deleted) return;
  const low = HealthImportLimits.heartRateMin;
  const high = HealthImportLimits.heartRateMax;
  switch (kind) {
    case 'steps':
      final start = _zoned('start', body['start']);
      final end = _zoned('end', body['end']);
      _window('steps', start, end);
      _notFuture('start', start, now);
      _integerIn('count', body['count'], 0, HealthImportLimits.stepsPerHourMax);
      _origins(body['dataOrigins']);
    case 'heart_rate':
      final start = _zoned('start', body['start']);
      final end = _zoned('end', body['end']);
      _window('heart_rate', start, end);
      _notFuture('start', start, now);
      final min = _numberIn('minBpm', body['minBpm'], low, high);
      final avg = _numberIn('avgBpm', body['avgBpm'], low, high);
      final max = _numberIn('maxBpm', body['maxBpm'], low, high);
      if (!(min <= avg && avg <= max)) {
        throw const HealthRecordViolation('avgBpm', 'Not between min and max.');
      }
      _integerIn('sampleCount', body['sampleCount'], 1, 1000000);
      _origins(body['dataOrigins']);
    case 'resting_heart_rate':
      final at = _zoned('at', body['at']);
      _notFuture('at', at, now);
      _numberIn('bpm', body['bpm'], low, high);
    case 'sleep_session':
      final start = _zoned('start', body['start']);
      final end = _zoned('end', body['end']);
      final minutes = _session(start, end);
      _notFuture('end', end, now);
      _stages(body['stages'], minutes);
    case 'exercise_session':
      final start = _zoned('start', body['start']);
      final end = _zoned('end', body['end']);
      _session(start, end);
      _notFuture('end', end, now);
      if (!healthActivityTypes.contains(body['activityType'])) {
        throw const HealthRecordViolation('activityType', 'Unknown type.');
      }
  }
}

/// A session for [selectSessions].
class SessionCandidate {
  const SessionCandidate({
    required this.id,
    required this.origin,
    required this.start,
    required this.end,
    this.hasStages = false,
  });

  final String id;

  /// Package of the app that wrote it, or [manualEntryOrigin].
  final String origin;
  final DateTime start;
  final DateTime end;
  final bool hasStages;
}

int _compareStrings(String a, String b) => a.compareTo(b);

int _preference(SessionCandidate a, SessionCandidate b) {
  int flag(bool value) => value ? 1 : 0;
  final manual =
      flag(b.origin == manualEntryOrigin) - flag(a.origin == manualEntryOrigin);
  if (manual != 0) return manual;
  final stages = flag(b.hasStages) - flag(a.hasStages);
  if (stages != 0) return stages;
  final longer = b.end.difference(b.start).compareTo(a.end.difference(a.start));
  if (longer != 0) return longer;
  if (a.origin != b.origin) return _compareStrings(a.origin, b.origin);
  return _compareStrings(a.id, b.id);
}

/// Sessions from different origins overlapping by at least half of the
/// shorter one are the same activity recorded twice.
bool isDuplicateSession(SessionCandidate a, SessionCandidate b) {
  if (a.origin == b.origin) return false;
  final overlap =
      math.min(a.end.millisecondsSinceEpoch, b.end.millisecondsSinceEpoch) -
      math.max(a.start.millisecondsSinceEpoch, b.start.millisecondsSinceEpoch);
  final shorter = math.min(
    a.end.difference(a.start).inMilliseconds,
    b.end.difference(b.start).inMilliseconds,
  );
  return overlap > 0 && overlap * 2 >= shorter;
}

/// The sessions readers use: of duplicates from other origins, a manual
/// entry first, then detailed stages, then the longer one, then package
/// name and ID. Returned in start order.
List<T> selectSessions<T extends SessionCandidate>(Iterable<T> sessions) {
  final chosen = <T>[];
  for (final candidate in [...sessions]..sort(_preference)) {
    if (!chosen.any((kept) => isDuplicateSession(kept, candidate))) {
      chosen.add(candidate);
    }
  }
  return chosen..sort((a, b) {
    final byStart = a.start.compareTo(b.start);
    return byStart != 0 ? byStart : _compareStrings(a.id, b.id);
  });
}

/// A value for [selectDailyValues].
class DailyValueCandidate {
  const DailyValueCandidate({
    required this.id,
    required this.origin,
    required this.at,
    required this.localDate,
  });

  final String id;
  final String origin;
  final DateTime at;

  /// `YYYY-MM-DD` in the zone where it was measured.
  final String localDate;
}

/// One resting heart rate per local date: the latest, then by package name
/// and ID.
List<T> selectDailyValues<T extends DailyValueCandidate>(Iterable<T> values) {
  final byDate = <String, T>{};
  for (final value in values) {
    final current = byDate[value.localDate];
    if (current == null || _laterOrPreferred(value, current)) {
      byDate[value.localDate] = value;
    }
  }
  return byDate.values.toList()
    ..sort((a, b) => _compareStrings(a.localDate, b.localDate));
}

bool _laterOrPreferred(DailyValueCandidate a, DailyValueCandidate b) {
  final time = a.at.compareTo(b.at);
  if (time != 0) return time > 0;
  if (a.origin != b.origin) return _compareStrings(a.origin, b.origin) < 0;
  return _compareStrings(a.id, b.id) < 0;
}

/// The zone stored for a Health Connect time (decision 0018): the phone's
/// zone when it had [offsetSeconds] at [instant], otherwise `Etc/GMT∓h` for
/// whole hours, otherwise the first zone in the database with that offset.
/// Without an offset the phone's zone is used. `null` when no zone has the
/// offset.
ZonedTimestamp? zonedTimestampForOffset(
  DateTime instant,
  int? offsetSeconds, {
  required String phoneZone,
  required int phoneOffsetMinutes,
}) {
  if (offsetSeconds == null) {
    return zonedTimestampIn(
      phoneZone,
      instant,
      fallbackOffsetMinutes: phoneOffsetMinutes,
    );
  }
  if (offsetSeconds % 60 != 0) return null;
  final minutes = offsetSeconds ~/ 60;
  ZonedTimestamp at(String zone) =>
      ZonedTimestamp.at(instant, timeZone: zone, utcOffsetMinutes: minutes);
  if (offsetMinutesAt(phoneZone, instant) == minutes) return at(phoneZone);
  if (minutes % 60 == 0) {
    final hours = minutes ~/ 60;
    final zone = hours == 0
        ? 'Etc/UTC'
        : 'Etc/GMT${hours > 0 ? '-' : '+'}${hours.abs()}';
    if (offsetMinutesAt(zone, instant) == minutes) return at(zone);
  }
  for (final zone in knownTimeZones()) {
    if (offsetMinutesAt(zone, instant) == minutes) return at(zone);
  }
  return null;
}

/// Health Connect sleep stage numbers.
abstract final class HealthConnectSleepStageType {
  static const int awake = 1;
  static const int outOfBed = 3;
  static const int light = 4;
  static const int deep = 5;
  static const int rem = 6;
  static const int awakeInBed = 7;
}

/// Sleep stages in whole minutes; a stage that was not recorded is `null`,
/// never 0 (rules 11, 12). `null` overall when the session has no detailed
/// stages (only "asleep" or "unknown"), so the stages are missing with
/// `source_unavailable`.
({int? deep, int? light, int? rem, int? awake})? sleepStageMinutes(
  DateTime start,
  DateTime end,
  Iterable<({DateTime start, DateTime end, int stage})> stages,
) {
  final millis = <String, int>{};
  for (final segment in stages) {
    final name = switch (segment.stage) {
      HealthConnectSleepStageType.deep => 'deep',
      HealthConnectSleepStageType.light => 'light',
      HealthConnectSleepStageType.rem => 'rem',
      HealthConnectSleepStageType.awake ||
      HealthConnectSleepStageType.awakeInBed ||
      HealthConnectSleepStageType.outOfBed => 'awake',
      _ => null,
    };
    if (name == null) continue;
    final from = segment.start.isBefore(start) ? start : segment.start;
    final to = segment.end.isAfter(end) ? end : segment.end;
    if (!to.isAfter(from)) continue;
    millis[name] = (millis[name] ?? 0) + to.difference(from).inMilliseconds;
  }
  if (!millis.containsKey('deep') &&
      !millis.containsKey('light') &&
      !millis.containsKey('rem')) {
    return null;
  }
  int? minutes(String name) {
    final value = millis[name];
    return value == null ? null : value ~/ 60000;
  }

  final result = (
    deep: minutes('deep'),
    light: minutes('light'),
    rem: minutes('rem'),
    awake: minutes('awake'),
  );
  final total =
      (result.deep ?? 0) +
      (result.light ?? 0) +
      (result.rem ?? 0) +
      (result.awake ?? 0);
  // Overlapping segments from a faulty app cannot be split reliably.
  if (total > (end.difference(start).inMilliseconds / 60000).ceil()) {
    return null;
  }
  return result;
}

/// FlowWave's activity type for a Health Connect exercise type number.
String activityTypeOf(int exerciseType) => switch (exerciseType) {
  79 || 37 => 'walking',
  56 || 57 => 'running',
  8 || 9 => 'cycling',
  70 || 81 || 13 => 'strength_training',
  2 ||
  4 ||
  5 ||
  14 ||
  27 ||
  28 ||
  29 ||
  31 ||
  32 ||
  35 ||
  38 ||
  50 ||
  52 ||
  55 ||
  64 ||
  65 ||
  66 ||
  75 ||
  76 ||
  78 ||
  80 => 'sports',
  _ => 'other',
};
