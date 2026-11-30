import '../../../core/time/zone_rules.dart';
import 'device_usage_category.dart';

/// Limits of `DEVICE_USAGE_LIMITS` in `@flowwave/core`.
abstract final class DeviceUsageLimits {
  static const int maxBuckets = 200;
  static const int bucketMinutes = 30;
  static const int bucketSeconds = 1800;
  static const int maxCountPerBucket = 1800;
  static const int maxClockSkewSeconds = 300;
}

/// `DEVICE_USAGE_MISSING_REASONS`: `no_consent` while usage access is not
/// granted, `source_unavailable` for time Android no longer had events for.
const String deviceUsageNoAccessReason = 'no_consent';
const String deviceUsageUnavailableReason = 'source_unavailable';
const List<String> deviceUsageMissingReasons = [
  deviceUsageNoAccessReason,
  deviceUsageUnavailableReason,
];

const Set<String> _presentKeys = {
  'bucketStart',
  'computedAt',
  'status',
  'screenOnSeconds',
  'unlockCount',
  'appSwitchCount',
  'categorySeconds',
};
const Set<String> _missingKeys = {
  'bucketStart',
  'computedAt',
  'status',
  'reason',
};

/// An upload bucket that breaks a rule; [field] uses the API's names.
class DeviceUsageViolation implements Exception {
  const DeviceUsageViolation(this.field, this.message);

  final String field;
  final String message;

  @override
  String toString() => 'DeviceUsageViolation($field: $message)';
}

Map<String, Object?> _object(String field, Object? value) {
  if (value is! Map) throw DeviceUsageViolation(field, 'Expected an object.');
  return value.cast<String, Object?>();
}

DateTime _instant(String field, Object? value) {
  if (value is! String || !value.endsWith('Z')) {
    throw DeviceUsageViolation(field, 'Expected a UTC instant ending in Z.');
  }
  return DateTime.tryParse(value) ??
      (throw DeviceUsageViolation(field, 'Not a valid date-time.'));
}

int _wholeNumber(String field, Object? value, int max) {
  if (value is! num || value != value.roundToDouble() || value < 0) {
    throw DeviceUsageViolation(field, 'Expected a whole number from 0.');
  }
  if (value > max) throw DeviceUsageViolation(field, 'At most $max.');
  return value.toInt();
}

/// Key names are not echoed: an unexpected key could be an app name.
void _onlyKeys(String field, Map<String, Object?> body, Set<String> allowed) {
  final unknown = body.keys.where((key) => !allowed.contains(key)).length;
  if (unknown > 0) {
    throw DeviceUsageViolation(field, '$unknown unknown field(s).');
  }
}

/// Port of `parseDeviceUsageBucket` in `@flowwave/core`, checked against the
/// shared test vectors, so the phone uploads only buckets the API accepts.
void validateDeviceUsageBucket(Object? value, DateTime now) {
  final body = _object('bucket', value);

  final rawStart = body['bucketStart'];
  if (rawStart is! Map) {
    throw const DeviceUsageViolation('bucketStart', 'Expected an object.');
  }
  final start = _instant('bucketStart', rawStart['utc']);
  final zone = rawStart['timeZone'];
  final offset = rawStart['utcOffsetMinutes'];
  if (zone is! String || offset is! int) {
    throw const DeviceUsageViolation(
      'bucketStart',
      'Expected a time zone and offset.',
    );
  }
  if (offsetMinutesAt(zone, start) != offset) {
    throw const DeviceUsageViolation(
      'bucketStart',
      'The offset does not match the zone.',
    );
  }
  const bucketMs = DeviceUsageLimits.bucketSeconds * 1000;
  const skew = Duration(seconds: DeviceUsageLimits.maxClockSkewSeconds);
  if (start.millisecondsSinceEpoch % bucketMs != 0) {
    throw const DeviceUsageViolation(
      'bucketStart',
      'A bucket starts on a :00 or :30 UTC boundary.',
    );
  }
  if (start
      .add(const Duration(milliseconds: bucketMs))
      .isAfter(now.add(skew))) {
    throw const DeviceUsageViolation(
      'bucketStart',
      'The bucket has not ended yet.',
    );
  }

  final computedAt = _instant('computedAt', body['computedAt']);
  if (computedAt.isAfter(now.add(skew))) {
    throw const DeviceUsageViolation(
      'computedAt',
      'Must not be in the future.',
    );
  }

  final status = body['status'];
  if (status == 'missing') {
    _onlyKeys('bucket', body, _missingKeys);
    if (!deviceUsageMissingReasons.contains(body['reason'])) {
      throw const DeviceUsageViolation('reason', 'Unknown missing reason.');
    }
    return;
  }
  if (status != 'present') {
    throw const DeviceUsageViolation(
      'status',
      'Expected "present" or "missing".',
    );
  }
  _onlyKeys('bucket', body, _presentKeys);
  final screen = _wholeNumber(
    'screenOnSeconds',
    body['screenOnSeconds'],
    DeviceUsageLimits.bucketSeconds,
  );
  _wholeNumber(
    'unlockCount',
    body['unlockCount'],
    DeviceUsageLimits.maxCountPerBucket,
  );
  _wholeNumber(
    'appSwitchCount',
    body['appSwitchCount'],
    DeviceUsageLimits.maxCountPerBucket,
  );
  final categories = _object('categorySeconds', body['categorySeconds']);
  _onlyKeys('categorySeconds', categories, {
    for (final category in DeviceUsageCategory.values) category.wireName,
  });
  var total = 0;
  for (final category in DeviceUsageCategory.values) {
    total += _wholeNumber(
      'categorySeconds.${category.wireName}',
      categories[category.wireName],
      DeviceUsageLimits.bucketSeconds,
    );
  }
  if (total > screen) {
    throw const DeviceUsageViolation(
      'categorySeconds',
      'Category seconds together exceed the screen-active seconds.',
    );
  }
}
