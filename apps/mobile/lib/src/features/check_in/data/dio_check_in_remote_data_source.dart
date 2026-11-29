import 'package:dio/dio.dart';

import '../../../core/errors/app_failure.dart';
import '../../../core/errors/error_mapper.dart';
import '../domain/check_in_repository.dart';

/// Uses the authenticated Dio client (with `AuthInterceptor`).
class DioCheckInRemoteDataSource implements CheckInRemoteDataSource {
  DioCheckInRemoteDataSource(this._dio);

  final Dio _dio;

  @override
  Future<void> save(String id, Map<String, Object?> body) async {
    try {
      await _dio.put<Object?>(
        'v1/check-ins/${Uri.encodeComponent(id)}',
        data: body,
      );
    } on DioException catch (error) {
      throw mapError(error);
    }
  }
}

/// Used when the build has no API configured.
class UnconfiguredCheckInRemoteDataSource implements CheckInRemoteDataSource {
  const UnconfiguredCheckInRemoteDataSource();

  @override
  Future<void> save(String id, Map<String, Object?> body) async =>
      throw const AppFailure.notConfigured();
}
