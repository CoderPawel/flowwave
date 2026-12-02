import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flowwave_mobile/src/core/network/gzip_request_interceptor.dart';
import 'package:flowwave_mobile/src/core/sync/outbox_operation.dart';
import 'package:flowwave_mobile/src/core/sync/sync_category.dart';
import 'package:flowwave_mobile/src/core/sync/sync_config.dart';
import 'package:flowwave_mobile/src/core/sync/sync_log.dart';
import 'package:flowwave_mobile/src/core/sync/sync_scheduler.dart';
import 'package:flowwave_mobile/src/core/sync/sync_state_repository.dart';
import 'package:flowwave_mobile/src/core/sync/sync_status.dart';
import 'package:flutter_test/flutter_test.dart';

class _Captured extends RequestInterceptorHandler {
  RequestOptions? options;

  @override
  void next(RequestOptions requestOptions) => options = requestOptions;
}

RequestOptions _intercept(GzipRequestInterceptor gzipper, RequestOptions o) {
  final handler = _Captured();
  gzipper.onRequest(o, handler);
  return handler.options!;
}

void main() {
  group('configuration', () {
    test('defaults', () {
      final config = SyncConfig.fromEnvironment();
      expect(config.maxBatchSize, 200);
      expect(config.maxAttempts, 8);
      expect(config.compressAboveBytes, 8192);
    });

    test('values outside the allowed range are clamped', () {
      final low = SyncConfig(
        maxBatchSize: 0,
        maxAttempts: -3,
        compressAboveBytes: 10,
      );
      expect(low.maxBatchSize, 1);
      expect(low.maxAttempts, 1);
      expect(low.compressAboveBytes, SyncConfig.minCompressAboveBytes);

      final high = SyncConfig(
        maxBatchSize: 5000,
        maxAttempts: 1000,
        compressAboveBytes: 1 << 30,
      );
      expect(high.maxBatchSize, SyncConfig.maxBatchSizeLimit);
      expect(high.maxAttempts, SyncConfig.maxAttemptsLimit);
      expect(high.compressAboveBytes, SyncConfig.maxRequestBytes);
    });

    test("the batch size never exceeds an endpoint's limit", () {
      expect(SyncConfig().batchSizeFor(100), 100);
      expect(SyncConfig(maxBatchSize: 50).batchSizeFor(200), 50);
    });

    test('takeWithinBytes halves until the body fits, keeping one', () {
      final items = List.generate(8, (i) => 'x' * 1000);
      Object body(List<String> list) => {'items': list};
      expect(takeWithinBytes(items, body, maxBytes: 100000), hasLength(8));
      expect(takeWithinBytes(items, body, maxBytes: 3500), hasLength(2));
      expect(takeWithinBytes(items, body, maxBytes: 10), hasLength(1));
    });
  });

  group('compression', () {
    final gzipper = GzipRequestInterceptor(
      thresholdBytes: 1024,
      paths: const {'v1/health-imports'},
    );

    test('compresses bodies above the threshold', () {
      final data = {'records': List.filled(100, 'heart rate sample')};
      final options = _intercept(
        gzipper,
        RequestOptions(path: 'v1/health-imports', method: 'POST', data: data),
      );
      expect(options.headers['content-encoding'], 'gzip');
      final bytes = options.data as Uint8List;
      expect(jsonDecode(utf8.decode(gzip.decode(bytes))), data);
    });

    test('leaves small bodies and other paths alone', () {
      final small = _intercept(
        gzipper,
        RequestOptions(
          path: 'v1/health-imports',
          method: 'POST',
          data: {'records': <Object>[]},
        ),
      );
      expect(small.headers.containsKey('content-encoding'), isFalse);
      expect(small.data, isA<Map<String, Object?>>());

      final other = _intercept(
        gzipper,
        RequestOptions(
          path: 'v1/auth/login',
          method: 'POST',
          data: {'password': 'p' * 5000},
        ),
      );
      expect(other.headers.containsKey('content-encoding'), isFalse);
    });
  });

  group('status per category', () {
    SyncCategory? categoryOf(String kind) => switch (kind) {
      'consent_decision' => SyncCategory.consents,
      'check_in' => SyncCategory.checkIns,
      'health_upload' => SyncCategory.healthData,
      _ => null,
    };
    final next = DateTime.utc(2026, 11, 28, 10, 5);
    final kinds = [
      const OutboxKindSummary(kind: 'consent_decision', deadLetter: 1),
      OutboxKindSummary(
        kind: 'check_in',
        pending: 2,
        nextAttemptAt: next,
        retrying: true,
      ),
      const OutboxKindSummary(kind: 'health_upload', rejected: 1, pending: 1),
      const OutboxKindSummary(kind: 'from_a_newer_version', pending: 4),
    ];
    final success = DateTime.utc(2026, 11, 28, 9);

    Map<SyncCategory, SyncCategoryStatus> statuses(SyncPhase phase) => {
      for (final status in categoryStatuses(
        kinds: kinds,
        states: [
          SyncCategoryState(
            category: SyncCategory.lifeEvents,
            lastSuccessAt: success,
          ),
        ],
        phase: phase,
        categoryOf: categoryOf,
      ))
        status.category: status,
    };

    test('combines the queue, the progress and the phase', () {
      final idle = statuses(SyncPhase.waitingForRetry);
      expect(idle.keys, SyncCategory.values);
      expect(idle[SyncCategory.consents]!.condition, SyncCondition.failed);
      expect(idle[SyncCategory.consents]!.canRetry, isTrue);
      expect(idle[SyncCategory.checkIns]!.condition, SyncCondition.retrying);
      expect(idle[SyncCategory.checkIns]!.retryAt, next);
      expect(idle[SyncCategory.healthData]!.condition, SyncCondition.refused);
      expect(idle[SyncCategory.lifeEvents]!.condition, SyncCondition.upToDate);
      expect(idle[SyncCategory.lifeEvents]!.lastSuccessAt, success);
      expect(idle[SyncCategory.deviceUsage]!.condition, SyncCondition.upToDate);
    });

    test('waiting changes follow the network and the session', () {
      expect(
        statuses(SyncPhase.waitingForNetwork)[SyncCategory.checkIns]!.condition,
        SyncCondition.waitingForNetwork,
      );
      expect(
        statuses(SyncPhase.needsSignIn)[SyncCategory.checkIns]!.condition,
        SyncCondition.needsSignIn,
      );
      expect(
        statuses(SyncPhase.signedOut).values.map((s) => s.condition).toSet(),
        {SyncCondition.off},
      );
    });
  });

  test('the log keeps stable codes and replaces anything else', () {
    final lines = <String>[];
    SyncLog(sink: lines.add)
      ..record(SyncLogEvent.operationRejected, code: 'validation_failed:energy')
      ..record(SyncLogEvent.operationRejected, code: 'Bearer fwat_abc def')
      ..record(SyncLogEvent.batchSent, count: 3);
    expect(lines, [
      'sync operationRejected code=validation_failed:energy',
      'sync operationRejected code=other',
      'sync batchSent count=3',
    ]);
  });
}
