import 'package:dio/dio.dart';

import '../errors/app_failure.dart';
import '../errors/error_mapper.dart';

/// One record operation in `POST /v1/sync/batch`.
class SyncBatchItem {
  const SyncBatchItem({
    required this.operationId,
    required this.kind,
    required this.payload,
  });

  final String operationId;

  /// `consent_decision`, `check_in` or `life_event`.
  final String kind;
  final Map<String, Object?> payload;

  Map<String, Object?> toJson() => {
    'operationId': operationId,
    'kind': kind,
    'payload': payload,
  };
}

enum SyncBatchOutcome { applied, replayed, rejected, failed }

/// The server's answer for one operation.
class SyncBatchResult {
  const SyncBatchResult({
    required this.operationId,
    required this.outcome,
    this.code,
    this.field,
  });

  final String operationId;
  final SyncBatchOutcome outcome;
  final String? code;
  final String? field;
}

/// The generic sync endpoint (decision 0021). The API accepts at most this
/// many operations per request.
const int syncBatchMaxOperations = 100;

abstract interface class SyncBatchRemoteDataSource {
  /// `POST /v1/sync/batch`. Safe to repeat (rule 7). Returns one result per
  /// item, in request order. Throws [AppFailure] when the request as a whole
  /// fails.
  Future<List<SyncBatchResult>> send(List<SyncBatchItem> items);
}

/// Uses the authenticated Dio client (with `AuthInterceptor`).
class DioSyncBatchRemoteDataSource implements SyncBatchRemoteDataSource {
  DioSyncBatchRemoteDataSource(this._dio);

  final Dio _dio;

  @override
  Future<List<SyncBatchResult>> send(List<SyncBatchItem> items) async {
    final Object? results;
    try {
      final response = await _dio.post<Map<String, Object?>>(
        'v1/sync/batch',
        data: {
          'operations': [for (final item in items) item.toJson()],
        },
      );
      results = response.data?['results'];
    } on DioException catch (error) {
      throw mapError(error);
    }
    if (results is! List || results.length != items.length) {
      throw const AppFailure.server();
    }
    final parsed = <SyncBatchResult>[];
    for (final (index, item) in results.indexed) {
      if (item is! Map) throw const AppFailure.server();
      final outcome = SyncBatchOutcome.values
          .where((value) => value.name == item['outcome'])
          .firstOrNull;
      final operationId = item['operationId'];
      if (outcome == null || operationId != items[index].operationId) {
        throw const AppFailure.server();
      }
      parsed.add(
        SyncBatchResult(
          operationId: operationId as String,
          outcome: outcome,
          code: item['code'] is String ? item['code'] as String : null,
          field: item['field'] is String ? item['field'] as String : null,
        ),
      );
    }
    return parsed;
  }
}

/// Used when the build has no API configured.
class UnconfiguredSyncBatchRemoteDataSource
    implements SyncBatchRemoteDataSource {
  const UnconfiguredSyncBatchRemoteDataSource();

  @override
  Future<List<SyncBatchResult>> send(List<SyncBatchItem> items) async =>
      throw const AppFailure.notConfigured();
}
