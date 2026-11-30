import 'package:dio/dio.dart';

import '../../../core/errors/app_failure.dart';
import '../../../core/errors/error_mapper.dart';
import '../domain/life_event_repository.dart';

/// Uses the authenticated Dio client (with `AuthInterceptor`).
class DioLifeEventRemoteDataSource implements LifeEventRemoteDataSource {
  DioLifeEventRemoteDataSource(this._dio);

  final Dio _dio;

  @override
  Future<void> save(String id, Map<String, Object?> body) async {
    try {
      await _dio.put<Object?>(
        'v1/life-events/${Uri.encodeComponent(id)}',
        data: body,
      );
    } on DioException catch (error) {
      throw mapError(error);
    }
  }
}

/// Used when the build has no API configured.
class UnconfiguredLifeEventRemoteDataSource
    implements LifeEventRemoteDataSource {
  const UnconfiguredLifeEventRemoteDataSource();

  @override
  Future<void> save(String id, Map<String, Object?> body) async =>
      throw const AppFailure.notConfigured();
}
