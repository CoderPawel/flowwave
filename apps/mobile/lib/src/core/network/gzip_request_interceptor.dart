import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// Sends large JSON bodies of [paths] gzip-compressed with
/// `Content-Encoding: gzip` (decision 0021). The API inflates them and
/// applies its size limit to the inflated body.
class GzipRequestInterceptor extends Interceptor {
  GzipRequestInterceptor({required this.thresholdBytes, required this.paths});

  /// Bodies of at most this many bytes are sent as they are.
  final int thresholdBytes;

  /// Request paths relative to the API base URL, for example
  /// `v1/health-imports`.
  final Set<String> paths;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final data = options.data;
    if (paths.contains(options.path) && (data is Map || data is List)) {
      final bytes = utf8.encode(jsonEncode(data));
      if (bytes.length > thresholdBytes) {
        options
          ..data = Uint8List.fromList(gzip.encode(bytes))
          ..contentType = Headers.jsonContentType
          ..headers['content-encoding'] = 'gzip';
      }
    }
    handler.next(options);
  }
}
