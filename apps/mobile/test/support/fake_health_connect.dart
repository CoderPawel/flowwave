import 'dart:async';

import 'package:flowwave_mobile/src/features/health_connect/domain/health_connect_platform.dart';
import 'package:flowwave_mobile/src/features/health_connect/domain/health_metric.dart';

/// A steps record written by [origin].
class FakeSteps {
  FakeSteps(this.id, this.origin, this.start, this.end, this.count);

  final String id;
  final String origin;
  final DateTime start;
  final DateTime end;
  final int count;
}

/// One heart rate measurement written by [origin].
class FakeHeartRate {
  FakeHeartRate(this.id, this.origin, this.time, this.bpm);

  final String id;
  final String origin;
  final DateTime time;
  final num bpm;
}

/// An in-memory Health Connect: records, changes tokens, permissions and the
/// aggregate API. Steps from several apps in one bucket count the
/// [priority] app only, as Health Connect's app priority does; heart rate
/// pools every measurement. Empty buckets are returned with `null` values.
class FakeHealthConnect implements HealthConnectPlatform {
  HealthConnectAvailability availabilityValue =
      HealthConnectAvailability.available;
  HealthConnectFeatures featuresValue = const HealthConnectFeatures(
    backgroundRead: false,
    historyRead: true,
  );
  final Set<String> granted = {};

  /// Permissions the user switches off in the dialog.
  final Set<String> refuseOnRequest = {};
  final List<Set<String>> requests = [];
  bool revoked = false;
  bool storeOpened = false;
  bool settingsOpened = false;

  /// Method names that fail with the given code.
  final Map<String, String> failures = {};

  /// Records returned per page and changes per call.
  int pageSize = 2;
  List<String> priority = const [];
  String? pendingLaunchAction;
  final StreamController<String> _launchActions =
      StreamController<String>.broadcast();

  final List<FakeSteps> steps = [];
  final List<FakeHeartRate> heartRates = [];
  final Map<HealthMetric, Map<String, HealthConnectRecord>> records = {
    HealthMetric.restingHeartRate: {},
    HealthMetric.sleep: {},
    HealthMetric.exercise: {},
  };

  final List<(HealthMetric, HealthConnectChange)> _changes = [];
  final Map<String, (HealthMetric, int)> _tokens = {};
  final Set<String> expiredTokens = {};
  int _tokenCount = 0;
  int readCalls = 0;
  int aggregateCalls = 0;
  int changesCalls = 0;

  static final DateTime _modified = DateTime.utc(2026, 11, 30, 9);

  void _fail(String method) {
    final code = failures[method];
    if (code != null) throw HealthConnectException(code);
  }

  void addSteps(FakeSteps record) {
    steps.add(record);
    _changes.add((
      HealthMetric.steps,
      HealthConnectChange.upsert(
        HealthConnectIntervalRecord(
          id: record.id,
          origin: record.origin,
          lastModified: _modified,
          metric: HealthMetric.steps,
          start: record.start,
          end: record.end,
        ),
      ),
    ));
  }

  void deleteSteps(String id) {
    steps.removeWhere((s) => s.id == id);
    _changes.add((HealthMetric.steps, HealthConnectChange.deletion(id)));
  }

  void addHeartRate(FakeHeartRate sample) {
    heartRates.add(sample);
    _changes.add((
      HealthMetric.heartRate,
      HealthConnectChange.upsert(
        HealthConnectIntervalRecord(
          id: sample.id,
          origin: sample.origin,
          lastModified: _modified,
          metric: HealthMetric.heartRate,
          start: sample.time,
          end: sample.time,
        ),
      ),
    ));
  }

  void put(HealthMetric metric, HealthConnectRecord record) {
    records[metric]![record.id] = record;
    _changes.add((metric, HealthConnectChange.upsert(record)));
  }

  void delete(HealthMetric metric, String id) {
    records[metric]!.remove(id);
    _changes.add((metric, HealthConnectChange.deletion(id)));
  }

  void expireTokens() => expiredTokens.addAll(_tokens.keys);

  void sendLaunchAction(String action) => _launchActions.add(action);

  String _newToken(HealthMetric metric) {
    final token = 'token-${_tokenCount++}';
    _tokens[token] = (metric, _changes.length);
    return token;
  }

  @override
  Future<HealthConnectAvailability> availability() async => availabilityValue;

  @override
  Future<HealthConnectFeatures> features() async => featuresValue;

  @override
  Future<bool> openInstallOrUpdate() async => storeOpened = true;

  @override
  Future<bool> openSettings() async => settingsOpened = true;

  @override
  Future<Set<String>> grantedPermissions() async {
    _fail('grantedPermissions');
    return {...granted};
  }

  @override
  Future<Set<String>> requestPermissions(Set<String> permissions) async {
    _fail('requestPermissions');
    requests.add(permissions);
    granted.addAll(permissions.difference(refuseOnRequest));
    return {...granted};
  }

  @override
  Future<void> revokeAllPermissions() async {
    revoked = true;
    granted.clear();
  }

  void _checkPermission(HealthMetric metric) {
    if (!granted.contains(metric.permission)) {
      throw const HealthConnectException('permission_denied');
    }
  }

  @override
  Future<String> changesToken(HealthMetric metric) async {
    _fail('changesToken');
    _checkPermission(metric);
    return _newToken(metric);
  }

  @override
  Future<HealthConnectChanges> changes(String token) async {
    _fail('changes');
    changesCalls += 1;
    final (metric, position) = _tokens[token]!;
    _checkPermission(metric);
    if (expiredTokens.contains(token)) {
      return HealthConnectChanges(
        changes: const [],
        nextToken: token,
        hasMore: false,
        tokenExpired: true,
      );
    }
    final pending = <HealthConnectChange>[];
    var next = position;
    while (next < _changes.length && pending.length < pageSize) {
      final (changeMetric, change) = _changes[next];
      if (changeMetric == metric) pending.add(change);
      next += 1;
    }
    final more = _changes.skip(next).any((c) => c.$1 == metric);
    final nextToken = 'token-${_tokenCount++}';
    _tokens[nextToken] = (metric, more ? next : _changes.length);
    return HealthConnectChanges(
      changes: pending,
      nextToken: nextToken,
      hasMore: more,
      tokenExpired: false,
    );
  }

  static DateTime _startOf(HealthConnectRecord record) => switch (record) {
    HealthConnectRestingHeartRate(:final time) => time,
    HealthConnectSleepSession(:final start) => start,
    HealthConnectExerciseSession(:final start) => start,
    HealthConnectIntervalRecord(:final start) => start,
  };

  @override
  Future<HealthConnectPage> readRecords(
    HealthMetric metric, {
    required DateTime start,
    required DateTime end,
    String? pageToken,
  }) async {
    _fail('readRecords');
    _checkPermission(metric);
    readCalls += 1;
    final matching =
        records[metric]!.values
            .where(
              (r) => !_startOf(r).isBefore(start) && _startOf(r).isBefore(end),
            )
            .toList()
          ..sort((a, b) => a.id.compareTo(b.id));
    final offset = int.parse(pageToken ?? '0');
    final page = matching.skip(offset).take(pageSize).toList();
    final next = offset + page.length;
    return HealthConnectPage(
      records: page,
      nextPageToken: next < matching.length ? '$next' : null,
    );
  }

  int _rank(String origin) {
    final index = priority.indexOf(origin);
    return index < 0 ? priority.length : index;
  }

  @override
  Future<List<HealthConnectBucket>> aggregate(
    HealthMetric metric, {
    required DateTime start,
    required DateTime end,
    required Duration bucket,
  }) async {
    _fail('aggregate');
    _checkPermission(metric);
    aggregateCalls += 1;
    final buckets = <HealthConnectBucket>[];
    for (var at = start; at.isBefore(end); at = at.add(bucket)) {
      final to = at.add(bucket);
      bool inside(DateTime time) => !time.isBefore(at) && time.isBefore(to);
      if (metric == HealthMetric.steps) {
        final inBucket = steps.where((s) => inside(s.start)).toList();
        final origins = {for (final s in inBucket) s.origin}.toList()
          ..sort((a, b) => _rank(a).compareTo(_rank(b)));
        buckets.add(
          HealthConnectBucket(
            start: at,
            end: to,
            offsetSeconds: 3600,
            dataOrigins: origins,
            count: origins.isEmpty
                ? null
                : inBucket
                      .where((s) => s.origin == origins.first)
                      .fold<int>(0, (sum, s) => sum + s.count),
          ),
        );
      } else {
        final inBucket = heartRates.where((h) => inside(h.time)).toList();
        final values = [for (final h in inBucket) h.bpm];
        buckets.add(
          HealthConnectBucket(
            start: at,
            end: to,
            offsetSeconds: 3600,
            dataOrigins: {for (final h in inBucket) h.origin}.toList()..sort(),
            minBpm: values.isEmpty
                ? null
                : values.reduce((a, b) => a < b ? a : b),
            maxBpm: values.isEmpty
                ? null
                : values.reduce((a, b) => a > b ? a : b),
            avgBpm: values.isEmpty
                ? null
                : values.reduce((a, b) => a + b) / values.length,
            sampleCount: values.isEmpty ? null : values.length,
          ),
        );
      }
    }
    return buckets;
  }

  @override
  Future<String?> takeLaunchAction() async {
    final action = pendingLaunchAction;
    pendingLaunchAction = null;
    return action;
  }

  @override
  Stream<String> get launchActions => _launchActions.stream;
}

/// Every read permission FlowWave asks for.
Set<String> allHealthPermissions() => {
  for (final metric in HealthMetric.values) metric.permission,
};
