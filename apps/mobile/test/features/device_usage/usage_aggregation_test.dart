import 'package:flowwave_mobile/src/features/device_usage/domain/device_usage_category.dart';
import 'package:flowwave_mobile/src/features/device_usage/domain/usage_aggregation.dart';
import 'package:flowwave_mobile/src/features/device_usage/domain/usage_event.dart';
import 'package:flutter_test/flutter_test.dart';

DateTime t(int hour, int minute, [int second = 0, int ms = 0]) =>
    DateTime.utc(2026, 11, 30, hour, minute, second, ms);

UsageEvent on(DateTime at) => UsageEvent(UsageEventType.screenInteractive, at);
UsageEvent off(DateTime at) =>
    UsageEvent(UsageEventType.screenNonInteractive, at);
UsageEvent resumed(String package, DateTime at) =>
    UsageEvent(UsageEventType.activityResumed, at, package);
UsageEvent paused(String package, DateTime at) =>
    UsageEvent(UsageEventType.activityPaused, at, package);
UsageEvent unlocked(DateTime at) =>
    UsageEvent(UsageEventType.keyguardHidden, at);

const categories = {
  'chat': DeviceUsageCategory.communication,
  'video': DeviceUsageCategory.video,
  'mail': DeviceUsageCategory.work,
};

DeviceUsageCategory? categoryOf(String package) =>
    package == 'launcher' ? null : categories[package];

Map<DateTime, UsageMeasurement> aggregate(
  List<UsageEvent> events, {
  DateTime? from,
  DateTime? to,
}) => aggregateUsage(
  events: events,
  from: from ?? t(8, 0),
  to: to ?? t(9, 0),
  categoryOf: categoryOf,
);

void main() {
  test('every bucket between the boundaries gets a measurement, zero without '
      'events', () {
    final result = aggregate(const []);
    expect(result.keys, [t(8, 0), t(8, 30)]);
    expect(result.values, everyElement(const UsageMeasurement.none()));
  });

  test('screen time and category time are cut at bucket edges', () {
    final result = aggregate([
      on(t(8, 20)),
      resumed('chat', t(8, 20)),
      paused('chat', t(8, 40)),
      off(t(8, 40)),
    ]);
    expect(result[t(8, 0)]!.screenOnSeconds, 600);
    expect(result[t(8, 0)]!.secondsIn(DeviceUsageCategory.communication), 600);
    expect(result[t(8, 30)]!.screenOnSeconds, 600);
    expect(result[t(8, 30)]!.secondsIn(DeviceUsageCategory.communication), 600);
  });

  test(
    'time with the screen off counts nowhere, even with an app in front',
    () {
      final result = aggregate([
        on(t(8, 0)),
        resumed('video', t(8, 0)),
        off(t(8, 10)),
        on(t(8, 20)),
        paused('video', t(8, 25)),
        off(t(8, 25)),
      ]);
      final bucket = result[t(8, 0)]!;
      expect(bucket.screenOnSeconds, 15 * 60);
      expect(bucket.secondsIn(DeviceUsageCategory.video), 15 * 60);
    },
  );

  test('a resumed activity proves the screen is on', () {
    final result = aggregate([
      resumed('mail', t(8, 5)),
      paused('mail', t(8, 15)),
      off(t(8, 15)),
    ]);
    expect(result[t(8, 0)]!.screenOnSeconds, 600);
    expect(result[t(8, 0)]!.secondsIn(DeviceUsageCategory.work), 600);
  });

  test('the launcher is screen time in no category and never a switch', () {
    final result = aggregate([
      on(t(8, 0)),
      resumed('chat', t(8, 0)),
      paused('chat', t(8, 5)),
      resumed('launcher', t(8, 5)),
      paused('launcher', t(8, 6)),
      resumed('video', t(8, 6)),
      paused('video', t(8, 10)),
      resumed('launcher', t(8, 10)),
      paused('launcher', t(8, 11)),
      resumed('video', t(8, 11)),
      paused('video', t(8, 12)),
      off(t(8, 12)),
    ]);
    final bucket = result[t(8, 0)]!;
    expect(bucket.appSwitchCount, 1, reason: 'chat, home, video is one switch');
    expect(bucket.screenOnSeconds, 12 * 60);
    expect(bucket.secondsIn(DeviceUsageCategory.communication), 5 * 60);
    expect(bucket.secondsIn(DeviceUsageCategory.video), 5 * 60);
    expect(
      DeviceUsageCategory.values.fold(0, (sum, c) => sum + bucket.secondsIn(c)),
      10 * 60,
      reason: 'two minutes on the home screen are in no category',
    );
  });

  test('a switch belongs to the bucket in which the next app came to the '
      'front', () {
    final result = aggregate([
      on(t(8, 25)),
      resumed('chat', t(8, 25)),
      paused('chat', t(8, 31)),
      resumed('mail', t(8, 31)),
      paused('mail', t(8, 33)),
      resumed('chat', t(8, 33)),
      off(t(8, 35)),
    ]);
    expect(result[t(8, 0)]!.appSwitchCount, 0);
    expect(result[t(8, 30)]!.appSwitchCount, 2);
  });

  test('unlocks are counted where the keyguard went away', () {
    final result = aggregate([
      unlocked(t(8, 1)),
      unlocked(t(8, 29, 59)),
      unlocked(t(8, 30)),
      UsageEvent(UsageEventType.keyguardShown, t(8, 31)),
    ]);
    expect(result[t(8, 0)]!.unlockCount, 2);
    expect(result[t(8, 30)]!.unlockCount, 1);
  });

  test('replayed events set the state at the first bucket but are not '
      'counted', () {
    final result = aggregate([
      on(t(7, 50)),
      unlocked(t(7, 50)),
      resumed('chat', t(7, 50)),
      paused('chat', t(7, 55)),
      resumed('video', t(7, 55)),
    ]);
    final first = result[t(8, 0)]!;
    expect(first.unlockCount, 0);
    expect(first.appSwitchCount, 0);
    expect(first.screenOnSeconds, 1800, reason: 'still watching at 8:00');
    expect(first.secondsIn(DeviceUsageCategory.video), 1800);
    expect(result[t(8, 30)]!.secondsIn(DeviceUsageCategory.video), 1800);
  });

  test('startup and shutdown end screen time and the app in front', () {
    final result = aggregate([
      on(t(8, 0)),
      resumed('chat', t(8, 0)),
      UsageEvent(UsageEventType.deviceShutdown, t(8, 10)),
      UsageEvent(UsageEventType.deviceStartup, t(8, 20)),
    ]);
    expect(result[t(8, 0)]!.screenOnSeconds, 600);
    expect(result[t(8, 30)]!.screenOnSeconds, 0);
  });

  test('categories rounded down never add up to more than the screen time', () {
    final result = aggregate([
      on(t(8, 0)),
      resumed('chat', t(8, 0)),
      paused('chat', t(8, 0, 1, 600)),
      resumed('mail', t(8, 0, 1, 600)),
      paused('mail', t(8, 0, 3, 200)),
      off(t(8, 0, 3, 200)),
    ]);
    final bucket = result[t(8, 0)]!;
    final categoryTotal = DeviceUsageCategory.values.fold(
      0,
      (sum, c) => sum + bucket.secondsIn(c),
    );
    expect(bucket.screenOnSeconds, 3);
    expect(categoryTotal, lessThanOrEqualTo(bucket.screenOnSeconds));
  });

  test('events at the same moment keep their order', () {
    final result = aggregate([
      on(t(8, 0)),
      resumed('chat', t(8, 0)),
      paused('chat', t(8, 10)),
      resumed('mail', t(8, 10)),
      off(t(8, 20)),
    ]);
    expect(result[t(8, 0)]!.secondsIn(DeviceUsageCategory.work), 600);
    expect(result[t(8, 0)]!.appSwitchCount, 1);
  });

  test('counts are capped at the server limit', () {
    final result = aggregate([
      for (var i = 0; i < 2000; i++) unlocked(t(8, 0, 0, i)),
    ]);
    expect(result[t(8, 0)]!.unlockCount, 1800);
  });

  test('buckets must start on a half hour', () {
    expect(() => aggregate(const [], from: t(8, 10)), throwsArgumentError);
  });

  test('bucket helpers align to :00 and :30 UTC', () {
    expect(usageBucketFloor(t(8, 29, 59)), t(8, 0));
    expect(usageBucketFloor(t(8, 30)), t(8, 30));
    expect(usageBucketCeil(t(8, 0, 1)), t(8, 30));
    expect(usageBucketCeil(t(8, 30)), t(8, 30));
    expect(usageBucketStarts(t(8, 0), t(9, 30)), [t(8, 0), t(8, 30), t(9, 0)]);
  });
}
