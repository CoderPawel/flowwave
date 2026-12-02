import 'package:flutter/foundation.dart';

import 'sync_category.dart';

enum SyncLogEvent {
  runStarted,
  runFinished,
  batchSent,
  operationApplied,
  operationRejected,
  operationRetry,
  operationDeadLetter,
  operationFailed,
  waitingForNetwork,
  manualRetry,
}

/// The only way sync writes to the application log (decision 0021). It
/// takes enumerated values and numbers only: payloads, record IDs, tokens,
/// URLs and server messages cannot be passed, so they are never logged.
/// Printed in debug builds only.
class SyncLog {
  SyncLog({void Function(String line)? sink})
    : _sink = sink ?? (kDebugMode ? debugPrint : null);

  final void Function(String line)? _sink;

  /// [code] is a stable failure code from `failureCode` or the API, for
  /// example `network` or `validation_failed:energy`: a field name, never a
  /// value. Anything else is replaced by `other`.
  void record(
    SyncLogEvent event, {
    SyncCategory? category,
    String? code,
    int? attempt,
    int? count,
  }) {
    final sink = _sink;
    if (sink == null) return;
    final parts = [
      'sync',
      event.name,
      if (category != null) 'category=${category.storedName}',
      if (code != null) 'code=${_safeCode(code)}',
      if (attempt != null) 'attempt=$attempt',
      if (count != null) 'count=$count',
    ];
    sink(parts.join(' '));
  }

  static final RegExp _code = RegExp(
    r'^[a-z_]{1,40}(:[A-Za-z0-9_.\[\]]{1,80})?$',
  );

  static String _safeCode(String code) => _code.hasMatch(code) ? code : 'other';
}
