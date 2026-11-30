import 'package:dio/dio.dart';

import '../../../core/errors/app_failure.dart';
import '../../../core/errors/error_mapper.dart';

/// The server's answer for one uploaded bucket.
class DeviceUsageUploadResult {
  const DeviceUsageUploadResult({required this.outcome, this.code});

  /// `inserted`, `unchanged`, `updated`, `stale` or `rejected`.
  final String outcome;

  /// Stable error code of a rejection.
  final String? code;

  bool get isRejected => outcome == 'rejected';
}

/// The device usage endpoint of the API.
abstract interface class DeviceUsageRemoteDataSource {
  /// `POST /v1/device-usage`. Safe to repeat (rule 7). Returns one result
  /// per bucket, in request order.
  Future<List<DeviceUsageUploadResult>> upload(
    List<Map<String, Object?>> buckets,
  );
}

/// Uses the authenticated Dio client (with `AuthInterceptor`).
class DioDeviceUsageRemoteDataSource implements DeviceUsageRemoteDataSource {
  DioDeviceUsageRemoteDataSource(this._dio);

  final Dio _dio;

  @override
  Future<List<DeviceUsageUploadResult>> upload(
    List<Map<String, Object?>> buckets,
  ) async {
    try {
      final response = await _dio.post<Map<String, Object?>>(
        'v1/device-usage',
        data: {'buckets': buckets},
      );
      final results = response.data?['results'];
      if (results is! List) throw const AppFailure.unknown();
      return [
        for (final item in results.cast<Map<String, Object?>>())
          DeviceUsageUploadResult(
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
class UnconfiguredDeviceUsageRemoteDataSource
    implements DeviceUsageRemoteDataSource {
  const UnconfiguredDeviceUsageRemoteDataSource();

  @override
  Future<List<DeviceUsageUploadResult>> upload(
    List<Map<String, Object?>> buckets,
  ) async => throw const AppFailure.notConfigured();
}
