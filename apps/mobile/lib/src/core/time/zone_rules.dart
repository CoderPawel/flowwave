import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import 'zoned_timestamp.dart';

// Offsets of times other than "now", from the time zone database bundled
// with the `timezone` package (decision 0016), so that an event moved across
// a daylight saving change, or recorded in another zone while travelling,
// gets the offset its own zone had then (rule 9).

bool _loaded = false;

tz.Location? _location(String timeZone) {
  if (!_loaded) {
    tz_data.initializeTimeZones();
    _loaded = true;
  }
  try {
    return tz.getLocation(timeZone);
  } on tz.LocationNotFoundException {
    return null;
  }
}

/// The offset of [timeZone] at [instant], or `null` for a zone the database
/// does not know.
int? offsetMinutesAt(String timeZone, DateTime instant) =>
    _location(timeZone)
        ?.timeZone(instant.millisecondsSinceEpoch)
        .offset
        .inMinutes;

/// Every zone in the bundled database, sorted by name.
List<String> knownTimeZones() {
  _location('UTC');
  return tz.timeZoneDatabase.locations.keys.toList()..sort();
}

/// [instant] in [timeZone]. A zone the database does not know keeps
/// [fallbackOffsetMinutes].
ZonedTimestamp zonedTimestampIn(
  String timeZone,
  DateTime instant, {
  required int fallbackOffsetMinutes,
}) {
  final location = _location(timeZone);
  final offset = location == null
      ? fallbackOffsetMinutes
      : location.timeZone(instant.millisecondsSinceEpoch).offset.inMinutes;
  return ZonedTimestamp.at(
    instant,
    timeZone: timeZone,
    utcOffsetMinutes: offset,
  );
}

/// The moment the clocks in [timeZone] showed [wallClock] (whose own zone
/// is ignored). In a daylight saving gap or overlap the database picks one.
ZonedTimestamp zonedTimestampFromWallClock(
  String timeZone,
  DateTime wallClock, {
  required int fallbackOffsetMinutes,
}) {
  final location = _location(timeZone);
  if (location == null) {
    final asUtc = DateTime.utc(
      wallClock.year,
      wallClock.month,
      wallClock.day,
      wallClock.hour,
      wallClock.minute,
    );
    return ZonedTimestamp.at(
      asUtc.subtract(Duration(minutes: fallbackOffsetMinutes)),
      timeZone: timeZone,
      utcOffsetMinutes: fallbackOffsetMinutes,
    );
  }
  final local = tz.TZDateTime(
    location,
    wallClock.year,
    wallClock.month,
    wallClock.day,
    wallClock.hour,
    wallClock.minute,
  );
  return ZonedTimestamp.at(
    local.toUtc(),
    timeZone: timeZone,
    utcOffsetMinutes: local.timeZoneOffset.inMinutes,
  );
}

/// What the clocks showed where [at] was recorded, as a UTC `DateTime`
/// whose fields are that wall-clock time.
DateTime wallClockOf(ZonedTimestamp at) =>
    at.instant.toUtc().add(Duration(minutes: at.utcOffsetMinutes));
