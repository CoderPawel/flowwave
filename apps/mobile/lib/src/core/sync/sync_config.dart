import 'dart:convert';
import 'dart:math';

/// Sync limits, set at build time (decision 0021):
///
/// ```sh
/// flutter run --dart-define=FLOWWAVE_SYNC_MAX_BATCH_SIZE=100 \
///   --dart-define=FLOWWAVE_SYNC_MAX_ATTEMPTS=8 \
///   --dart-define=FLOWWAVE_SYNC_COMPRESS_ABOVE_BYTES=8192
/// ```
///
/// Values outside the allowed range are clamped, so a build can never ask
/// the API for more than it accepts.
class SyncConfig {
  const SyncConfig._({
    required this.maxBatchSize,
    required this.maxAttempts,
    required this.compressAboveBytes,
  });

  factory SyncConfig({
    int maxBatchSize = defaultMaxBatchSize,
    int maxAttempts = defaultMaxAttempts,
    int compressAboveBytes = defaultCompressAboveBytes,
  }) => SyncConfig._(
    maxBatchSize: maxBatchSize.clamp(1, maxBatchSizeLimit),
    maxAttempts: maxAttempts.clamp(1, maxAttemptsLimit),
    compressAboveBytes: compressAboveBytes.clamp(
      minCompressAboveBytes,
      maxRequestBytes,
    ),
  );

  factory SyncConfig.fromEnvironment() => SyncConfig(
    maxBatchSize: const int.fromEnvironment(
      'FLOWWAVE_SYNC_MAX_BATCH_SIZE',
      defaultValue: defaultMaxBatchSize,
    ),
    maxAttempts: const int.fromEnvironment(
      'FLOWWAVE_SYNC_MAX_ATTEMPTS',
      defaultValue: defaultMaxAttempts,
    ),
    compressAboveBytes: const int.fromEnvironment(
      'FLOWWAVE_SYNC_COMPRESS_ABOVE_BYTES',
      defaultValue: defaultCompressAboveBytes,
    ),
  );

  static const int defaultMaxBatchSize = 200;
  static const int maxBatchSizeLimit = 200;
  static const int defaultMaxAttempts = 8;
  static const int maxAttemptsLimit = 50;
  static const int defaultCompressAboveBytes = 8 * 1024;
  static const int minCompressAboveBytes = 1024;

  /// Request bodies stay below this before compression; the API refuses
  /// bodies over 100 KB after inflating.
  static const int maxRequestBytes = 90 * 1024;

  /// Records or operations per request, before the endpoint's own limit.
  final int maxBatchSize;

  /// Failed attempts in a row before an operation becomes dead letter.
  final int maxAttempts;

  /// Larger request bodies are sent gzip-compressed.
  final int compressAboveBytes;

  /// [maxBatchSize] within an endpoint that accepts [endpointLimit] items.
  int batchSizeFor(int endpointLimit) => min(maxBatchSize, endpointLimit);
}

/// Exponential backoff with "equal jitter" (decision 0021): half of the
/// doubled delay is fixed, the other half random, so phones that failed
/// together do not retry together.
class SyncBackoff {
  SyncBackoff({
    Random? random,
    this.base = const Duration(seconds: 30),
    this.max = const Duration(hours: 1),
  }) : _random = random ?? Random();

  final Random _random;
  final Duration base;
  final Duration max;

  /// The longest wait after [attempts] failed attempts:
  /// `min(max, base × 2^(attempts − 1))`.
  Duration ceiling(int attempts) {
    if (attempts <= 1) return base;
    final doublings = attempts - 1;
    // 2^30 × 30 s is far beyond an hour; avoids integer overflow.
    if (doublings >= 30) return max;
    final delay = base * (1 << doublings);
    return delay > max ? max : delay;
  }

  /// The wait before the next attempt, between half the ceiling and the
  /// ceiling.
  Duration after(int attempts) {
    final ceiling = this.ceiling(attempts).inMilliseconds;
    final half = ceiling ~/ 2;
    return Duration(
      milliseconds: half + (_random.nextDouble() * (ceiling - half)).floor(),
    );
  }
}

/// The first items of [items] whose request body, built by [body], stays
/// within [maxBytes]: halves the list until it fits, keeping at least one
/// item. The rest wait for the next request.
List<T> takeWithinBytes<T>(
  List<T> items,
  Object? Function(List<T> items) body, {
  int maxBytes = SyncConfig.maxRequestBytes,
}) {
  var taken = items;
  while (taken.length > 1 &&
      utf8.encode(jsonEncode(body(taken))).length > maxBytes) {
    taken = taken.sublist(0, taken.length ~/ 2);
  }
  return taken;
}
