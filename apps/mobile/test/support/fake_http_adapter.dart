import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// A request as the fake server saw it.
class FakeRequest {
  FakeRequest(
    this.method,
    this.path,
    this.headers,
    this.body, {
    this.compressed = false,
    this.bodyBytes = 0,
  });

  final String method;
  final String path;
  final Map<String, Object?> headers;

  /// The decoded JSON body, or `null`.
  final Object? body;

  /// Whether the body was sent gzip-compressed.
  final bool compressed;

  /// The body's size on the wire.
  final int bodyBytes;

  String? get authorization => headers['authorization'] as String?;
}

class FakeResponse {
  const FakeResponse(this.status, {this.body = '', this.headers = const {}});

  factory FakeResponse.json(
    Object? json, {
    int status = 200,
    Map<String, String> headers = const {},
  }) => FakeResponse(status, body: jsonEncode(json), headers: headers);

  const FakeResponse.empty([int status = 204]) : this(status);

  final int status;
  final String body;
  final Map<String, String> headers;
}

typedef FakeHandler = FutureOr<FakeResponse> Function(FakeRequest request);

/// A Dio transport that answers from [handler] instead of the network.
/// Throwing from the handler (for example a `SocketException`) simulates a
/// network failure.
class FakeHttpAdapter implements HttpClientAdapter {
  FakeHttpAdapter([FakeHandler? handler])
    : handler = handler ?? ((_) => const FakeResponse(500));

  FakeHandler handler;
  final List<FakeRequest> requests = [];

  List<String> get paths => [for (final r in requests) r.path];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    Object? body;
    var size = 0;
    final compressed = options.headers['content-encoding'] == 'gzip';
    if (requestStream != null) {
      final bytes = await requestStream.expand((chunk) => chunk).toList();
      size = bytes.length;
      if (bytes.isNotEmpty) {
        body = jsonDecode(utf8.decode(compressed ? gzip.decode(bytes) : bytes));
      }
    }
    final request = FakeRequest(
      options.method,
      options.uri.path,
      Map.of(options.headers),
      body,
      compressed: compressed,
      bodyBytes: size,
    );
    requests.add(request);
    final response = await handler(request);
    return ResponseBody.fromString(
      response.body,
      response.status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
        for (final entry in response.headers.entries) entry.key: [entry.value],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

/// The operations of a `POST /v1/sync/batch` request.
List<Map<String, Object?>> batchOperations(FakeRequest request) => [
  for (final operation in (request.body! as Map)['operations'] as List)
    (operation as Map).cast<String, Object?>(),
];

/// Answers a `POST /v1/sync/batch` request with one result per operation,
/// [outcome] unless [outcomeOf] says otherwise.
FakeResponse batchResponse(
  FakeRequest request, {
  String outcome = 'applied',
  Map<String, Object?> Function(Map<String, Object?> operation)? outcomeOf,
}) => FakeResponse.json({
  'results': [
    for (final operation in batchOperations(request))
      {
        'operationId': operation['operationId'],
        'outcome': outcome,
        ...?outcomeOf?.call(operation),
      },
  ],
});
