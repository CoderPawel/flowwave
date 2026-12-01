import 'device_usage_category.dart';
import 'device_usage_rules.dart';
import 'usage_event.dart';

const Duration usageBucketLength = Duration(
  minutes: DeviceUsageLimits.bucketMinutes,
);
final int _bucketMs = usageBucketLength.inMilliseconds;

/// The start of the bucket containing [instant]: :00 or :30 UTC.
DateTime usageBucketFloor(DateTime instant) {
  final ms = instant.millisecondsSinceEpoch;
  return DateTime.fromMillisecondsSinceEpoch(ms - ms % _bucketMs, isUtc: true);
}

/// The first bucket start at or after [instant].
DateTime usageBucketCeil(DateTime instant) {
  final floor = usageBucketFloor(instant);
  return floor.isBefore(instant) ? floor.add(usageBucketLength) : floor;
}

/// Bucket starts in [[from], [to]); both aligned.
Iterable<DateTime> usageBucketStarts(DateTime from, DateTime to) sync* {
  for (
    var start = from.toUtc();
    start.isBefore(to);
    start = start.add(usageBucketLength)
  ) {
    yield start;
  }
}

/// What was measured in one bucket.
class UsageMeasurement {
  const UsageMeasurement({
    required this.screenOnSeconds,
    required this.unlockCount,
    required this.appSwitchCount,
    required this.categorySeconds,
  });

  const UsageMeasurement.none()
    : screenOnSeconds = 0,
      unlockCount = 0,
      appSwitchCount = 0,
      categorySeconds = const {};

  final int screenOnSeconds;
  final int unlockCount;
  final int appSwitchCount;

  /// Seconds per category; categories without time may be left out.
  final Map<DeviceUsageCategory, int> categorySeconds;

  int secondsIn(DeviceUsageCategory category) => categorySeconds[category] ?? 0;

  @override
  bool operator ==(Object other) =>
      other is UsageMeasurement &&
      other.screenOnSeconds == screenOnSeconds &&
      other.unlockCount == unlockCount &&
      other.appSwitchCount == appSwitchCount &&
      DeviceUsageCategory.values.every(
        (c) => other.secondsIn(c) == secondsIn(c),
      );

  @override
  int get hashCode => Object.hash(
    screenOnSeconds,
    unlockCount,
    appSwitchCount,
    Object.hashAll(DeviceUsageCategory.values.map(secondsIn)),
  );

  @override
  String toString() =>
      'UsageMeasurement(screen $screenOnSeconds s, $unlockCount unlocks, '
      '$appSwitchCount switches, ${{for (final c in DeviceUsageCategory.values)
        if (secondsIn(c) > 0) c.name: secondsIn(c)}})';
}

class _Accumulator {
  int screenMs = 0;
  int unlocks = 0;
  int switches = 0;
  final Map<DeviceUsageCategory, int> categoryMs = {};
}

/// Aggregates usage events into 30-minute buckets (decision 0019). Pure: no
/// clock, no platform, no storage.
///
/// [events] may start before [from]: earlier events only establish which
/// app and screen state were active when the first bucket starts. [from]
/// and [to] are bucket boundaries; every bucket in between gets a
/// measurement. [categoryOf] returns `null` for the launcher and the
/// system UI.
///
/// - Screen-active time runs from screen interactive to non-interactive; a
///   resumed activity proves the screen is on. Startup and shutdown end it.
/// - Category time is the foreground app's time while the screen is on, so
///   the categories together never exceed screen-active time.
/// - An unlock is the keyguard going away.
/// - A switch is a different app coming to the foreground; the launcher and
///   the system UI in between are skipped.
Map<DateTime, UsageMeasurement> aggregateUsage({
  required List<UsageEvent> events,
  required DateTime from,
  required DateTime to,
  required DeviceUsageCategory? Function(String package) categoryOf,
}) {
  final fromMs = from.millisecondsSinceEpoch;
  final toMs = to.millisecondsSinceEpoch;
  if (fromMs % _bucketMs != 0 || toMs % _bucketMs != 0) {
    throw ArgumentError('Buckets start on :00 or :30 UTC');
  }
  final bucketCount = toMs <= fromMs ? 0 : (toMs - fromMs) ~/ _bucketMs;
  final buckets = List.generate(bucketCount, (_) => _Accumulator());

  final categories = <String, DeviceUsageCategory?>{};
  DeviceUsageCategory? category(String package) =>
      categories.putIfAbsent(package, () => categoryOf(package));

  _Accumulator? bucketAt(int ms) =>
      ms < fromMs || ms >= toMs ? null : buckets[(ms - fromMs) ~/ _bucketMs];

  void addScreenTime(int startMs, int endMs, DeviceUsageCategory? inApp) {
    var cursor = startMs < fromMs ? fromMs : startMs;
    final end = endMs > toMs ? toMs : endMs;
    while (cursor < end) {
      final bucketEnd = cursor - (cursor - fromMs) % _bucketMs + _bucketMs;
      final sliceEnd = bucketEnd < end ? bucketEnd : end;
      final bucket = bucketAt(cursor)!;
      bucket.screenMs += sliceEnd - cursor;
      if (inApp != null) {
        bucket.categoryMs.update(
          inApp,
          (ms) => ms + sliceEnd - cursor,
          ifAbsent: () => sliceEnd - cursor,
        );
      }
      cursor = sliceEnd;
    }
  }

  // Sorted by time; events at the same time keep their order.
  final sorted = [for (final (index, event) in events.indexed) (index, event)]
    ..sort((a, b) {
      final byTime = a.$2.at.compareTo(b.$2.at);
      return byTime != 0 ? byTime : a.$1.compareTo(b.$1);
    });

  var screenOn = false;
  String? foreground;
  String? lastApp;
  int? cursor;

  DeviceUsageCategory? foregroundCategory() {
    final package = foreground;
    return package == null ? null : category(package);
  }

  for (final (_, event) in sorted) {
    final at = event.at.millisecondsSinceEpoch;
    if (cursor != null && screenOn) {
      addScreenTime(cursor, at, foregroundCategory());
    }
    cursor = at;
    final package = event.package;
    switch (event.type) {
      case UsageEventType.activityResumed:
        if (package == null) break;
        screenOn = true;
        foreground = package;
        if (category(package) != null) {
          if (lastApp != null && lastApp != package) {
            bucketAt(at)?.switches += 1;
          }
          lastApp = package;
        }
      case UsageEventType.activityPaused || UsageEventType.activityStopped:
        if (package != null && package == foreground) foreground = null;
      case UsageEventType.screenInteractive:
        screenOn = true;
      case UsageEventType.screenNonInteractive:
        screenOn = false;
      case UsageEventType.keyguardHidden:
        bucketAt(at)?.unlocks += 1;
      case UsageEventType.keyguardShown:
        break;
      case UsageEventType.deviceShutdown || UsageEventType.deviceStartup:
        screenOn = false;
        foreground = null;
    }
  }
  if (cursor != null && screenOn) {
    addScreenTime(cursor, toMs, foregroundCategory());
  }

  int count(int value) => value > DeviceUsageLimits.maxCountPerBucket
      ? DeviceUsageLimits.maxCountPerBucket
      : value;

  return {
    for (final (index, bucket) in buckets.indexed)
      DateTime.fromMillisecondsSinceEpoch(
        fromMs + index * _bucketMs,
        isUtc: true,
      ): UsageMeasurement(
        // Whole seconds, rounded down: the categories, each rounded down,
        // then never add up to more than the screen time.
        screenOnSeconds: bucket.screenMs ~/ 1000,
        unlockCount: count(bucket.unlocks),
        appSwitchCount: count(bucket.switches),
        categorySeconds: {
          for (final MapEntry(:key, :value) in bucket.categoryMs.entries)
            if (value >= 1000) key: value ~/ 1000,
        },
      ),
  };
}
