import 'package:dio/dio.dart';

import '../../../core/errors/app_failure.dart';
import '../../../core/errors/error_mapper.dart';

/// The server's answer for one uploaded record.
class HealthImportResult {
  const HealthImportResult({
    required this.idempotencyKey,
    required this.outcome,
    this.code,
  });

  final String? idempotencyKey;

  /// `inserted`, `unchanged`, `updated`, `stale`, `deleted` or `rejected`.
  final String outcome;

  /// Stable error code of a rejection.
  final String? code;

  bool get isRejected => outcome == 'rejected';
}

/// The Health Connect upload endpoint of the API.
abstract interface class HealthImportRemoteDataSource {
  /// `POST /v1/health-imports`. Safe to repeat (rule 7). Returns one result
  /// per record, in request order.
  Future<List<HealthImportResult>> upload(Map<String, Object?> body);
}

/// Uses the authenticated Dio client (with `AuthInterceptor`).
class DioHealthImportRemoteDataSource implements HealthImportRemoteDataSource {
  DioHealthImportRemoteDataSource(this._dio);

  final Dio _dio;

  @override
  Future<List<HealthImportResult>> upload(Map<String, Object?> body) async {
    try {
      final response = await _dio.post<Map<String, Object?>>(
        'v1/health-imports',
        data: body,
      );
      final results = response.data?['results'];
      if (results is! List) throw const AppFailure.unknown();
      return [
        for (final item in results.cast<Map<String, Object?>>())
          HealthImportResult(
            idempotencyKey: item['idempotencyKey'] as String?,
            outcome: item['outcome']! as String,
            code: item['code'] as String?,
          ),
      ];
    } on DioException catch (error) {
      throw mapError(error);
    }
  }
}

/// Used when the build has no API configured.
class UnconfiguredHealthImportRemoteDataSource
    implements HealthImportRemoteDataSource {
  const UnconfiguredHealthImportRemoteDataSource();

  @override
  Future<List<HealthImportResult>> upload(Map<String, Object?> body) async =>
      throw const AppFailure.notConfigured();
}
