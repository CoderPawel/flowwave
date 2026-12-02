import 'dart:convert';
import 'dart:math';

import '../errors/app_failure.dart';
import '../errors/error_mapper.dart';
import 'outbox_operation.dart';
import 'outbox_repository.dart';
import 'sync_batch_remote.dart';
import 'sync_category.dart';
import 'sync_config.dart';
import 'sync_log.dart';
import 'sync_platform.dart';
import 'sync_state_repository.dart';

/// Sends one kind of queued operation to the API.
abstract interface class SyncHandler {
  /// The [OutboxOperation.kind] this handler sends.
  String get kind;

  /// The data category whose status shows this handler's uploads.
  SyncCategory get category;

  /// Sends [operation]. The API must treat a repeated operation ID as a
  /// replay (rule 7). Throws on failure.
  Future<void> send(OutboxOperation operation);

  /// Records that [operation] reached the server, for example by setting
  /// the entity's `synced_at`. Runs in the transaction that removes the
  /// operation from the queue.
  Future<void> markSent(OutboxOperation operation);
}

/// A record handler whose operations can also go through
/// `POST /v1/sync/batch` (decision 0021). Its [kind] is the batch kind.
abstract interface class BatchableSyncHandler implements SyncHandler {
  /// The operation's body in a batch: the same record [send] uploads.
  Map<String, Object?> batchPayload(OutboxOperation operation);
}

/// A feature whose data was written while sync was off. When sync turns on
/// it enqueues what the server does not have yet.
abstract interface class SyncParticipant {
  Future<void> prepareForSync();
}

enum SyncStop {
  /// Every due operation was handled.
  completed,

  /// Sync is off: the user is not signed in.
  disabled,

  /// The session ended; operations wait until the user signs in again.
  needsSignIn,

  /// Rate limited or a server error; retried with backoff.
  willRetry,

  /// No network; sync runs again when it returns. Not counted as attempts.
  offline,

  /// Another engine (the background job) is syncing right now.
  busy,
}

class SyncReport {
  const SyncReport({
    required this.stop,
    this.sent = 0,
    this.rejected = 0,
    this.deadLettered = 0,
    this.failure,
  });

  final SyncStop stop;
  final int sent;
  final int rejected;
  final int deadLettered;

  /// Why the run stopped early, when it did.
  final AppFailure? failure;

  @override
  String toString() =>
      'SyncReport(${stop.name}, sent: $sent, rejected: $rejected, '
      'deadLettered: $deadLettered)';
}

/// Drains the outbox oldest first (decisions 0015 and 0021): record
/// operations in batches, others one by one; transient failures back off
/// with jitter and become dead letter after [SyncConfig.maxAttempts].
class SyncService {
  SyncService({
    required this._outbox,
    required Iterable<SyncHandler> handlers,
    required this._isEnabled,
    this._batchRemote,
    this._states,
    SyncConfig? config,
    SyncBackoff? backoff,
    bool Function()? isOnline,
    ProcessLock? lock,
    SyncLog? log,
    DateTime Function()? now,
  }) : _handlers = {for (final handler in handlers) handler.kind: handler},
       config = config ?? SyncConfig(),
       backoff = backoff ?? SyncBackoff(),
       _isOnline = isOnline ?? (() => true),
       _lock = lock ?? LocalProcessLock(),
       _log = log ?? SyncLog(),
       _now = now ?? (() => DateTime.now().toUtc());

  final OutboxRepository _outbox;
  final Map<String, SyncHandler> _handlers;
  final bool Function() _isEnabled;
  final SyncBatchRemoteDataSource? _batchRemote;
  final SyncStateRepository? _states;
  final SyncConfig config;
  final SyncBackoff backoff;
  final bool Function() _isOnline;
  final ProcessLock _lock;
  final SyncLog _log;
  final DateTime Function() _now;

  /// Name of the [ProcessLock] held while a run sends.
  static const String lockName = 'sync';

  /// Renewed before every request, so it only expires when the holder died.
  static const Duration lockLease = Duration(minutes: 2);

  /// Set when the API has no batch endpoint: older servers get every
  /// operation through its own endpoint.
  bool _batchUnsupported = false;

  Future<SyncReport>? _running;

  /// Runs one sync pass. Concurrent calls share the pass in progress, so an
  /// operation is never sent twice at the same time.
  Future<SyncReport> syncNow() =>
      _running ??= _run().whenComplete(() => _running = null);

  /// The operation kinds of [category].
  Set<String> kindsOf(SyncCategory category) => {
    for (final handler in _handlers.values)
      if (handler.category == category) handler.kind,
  };

  /// The category of operations of [kind], or `null` for unknown kinds.
  SyncCategory? categoryOf(String kind) => _handlers[kind]?.category;

  /// Makes refused and dead-letter operations of [category] pending again.
  /// Returns how many there were.
  Future<int> retryCategory(SyncCategory category) async {
    final count = await _outbox.retryFailed(kindsOf(category), _now());
    _log.record(SyncLogEvent.manualRetry, category: category, count: count);
    return count;
  }

  Future<SyncReport> _run() async {
    if (!_isEnabled()) return const SyncReport(stop: SyncStop.disabled);
    if (!_isOnline()) {
      _log.record(SyncLogEvent.waitingForNetwork);
      return const SyncReport(stop: SyncStop.offline);
    }
    final token = await _lock.tryAcquire(lockName, lockLease);
    if (token == null) return const SyncReport(stop: SyncStop.busy);
    final run = _Run(token);
    _log.record(SyncLogEvent.runStarted);
    try {
      return await _drain(run);
    } finally {
      await _lock.release(lockName, token);
      _log.record(SyncLogEvent.runFinished, count: run.sent);
    }
  }

  Future<SyncReport> _drain(_Run run) async {
    final fetch = max(50, config.batchSizeFor(syncBatchMaxOperations));
    while (true) {
      final due = await _outbox.due(_now(), limit: fetch);
      if (due.isEmpty) break;
      var index = 0;
      while (index < due.length) {
        if (!_isEnabled()) return run.report(SyncStop.disabled);
        final renewed = await _lock.tryAcquire(
          lockName,
          lockLease,
          token: run.token,
        );
        if (renewed == null) return run.report(SyncStop.busy);
        final operation = due[index];
        final handler = _handlers[operation.kind];
        if (handler == null) {
          await _outbox.markRejected(operation.id, error: 'unknown_kind');
          run.rejected += 1;
          index += 1;
          continue;
        }
        final _Stop? stop;
        if (handler is BatchableSyncHandler && _batches) {
          final group = _group(due, index);
          index += group.length;
          stop = await _sendBatch(group, run);
        } else {
          index += 1;
          stop = await _sendOne(operation, handler, run);
        }
        if (stop != null) return run.report(stop.stop, stop.failure);
      }
    }
    return run.report(SyncStop.completed);
  }

  bool get _batches => _batchRemote != null && !_batchUnsupported;

  /// Consecutive batchable operations from [start], within the batch size
  /// and the request size limit; at least one.
  List<_Batched> _group(List<OutboxOperation> due, int start) {
    final limit = config.batchSizeFor(syncBatchMaxOperations);
    final group = <_Batched>[];
    var bytes = _envelopeBytes;
    for (var i = start; i < due.length && group.length < limit; i++) {
      final operation = due[i];
      final handler = _handlers[operation.kind];
      if (handler is! BatchableSyncHandler) break;
      final size = utf8.encode(operation.payload).length + _operationBytes;
      if (group.isNotEmpty && bytes + size > SyncConfig.maxRequestBytes) break;
      group.add((operation: operation, handler: handler));
      bytes += size;
    }
    return group;
  }

  /// `{"operations":[]}` and, per operation, its ID, kind and keys.
  static const int _envelopeBytes = 20;
  static const int _operationBytes = 100;

  Future<_Stop?> _sendOne(
    OutboxOperation operation,
    SyncHandler handler,
    _Run run,
  ) async {
    try {
      await handler.send(operation);
    } catch (error) {
      return _failed([(operation: operation, handler: handler)], error, run);
    }
    await _complete(operation, handler, run);
    await _states?.recordSuccess(handler.category, _now());
    return null;
  }

  Future<_Stop?> _sendBatch(List<_Batched> group, _Run run) async {
    final List<SyncBatchResult> results;
    try {
      results = await _batchRemote!.send([
        for (final (:operation, :handler) in group)
          SyncBatchItem(
            operationId: operation.id,
            kind: operation.kind,
            payload: handler.batchPayload(operation),
          ),
      ]);
    } catch (error) {
      final failure = mapError(error);
      if (_sendSeparately(failure)) {
        // Every operation then gets its own answer from its own endpoint.
        if (failure is NotFoundFailure) _batchUnsupported = true;
        for (final (:operation, :handler) in group) {
          final stop = await _sendOne(operation, handler, run);
          if (stop != null) return stop;
        }
        return null;
      }
      return _failed(group, failure, run);
    }
    _log.record(SyncLogEvent.batchSent, count: group.length);
    // Successes first, so a failure in the same batch stays the category's
    // last error.
    final succeeded = <SyncCategory>{};
    for (final (index, (:operation, :handler)) in group.indexed) {
      final outcome = results[index].outcome;
      if (outcome == SyncBatchOutcome.applied ||
          outcome == SyncBatchOutcome.replayed) {
        await _complete(operation, handler, run);
        succeeded.add(handler.category);
      }
    }
    for (final category in succeeded) {
      await _states?.recordSuccess(category, _now());
    }
    _Stop? stop;
    for (final (index, (:operation, :handler)) in group.indexed) {
      final result = results[index];
      switch (result.outcome) {
        case SyncBatchOutcome.applied || SyncBatchOutcome.replayed:
          break;
        case SyncBatchOutcome.rejected:
          final code = result.code ?? 'rejected';
          await _reject(
            operation,
            handler,
            result.field == null ? code : '$code:${result.field}',
            run,
          );
        case SyncBatchOutcome.failed:
          final failed = await _failed(
            [(operation: operation, handler: handler)],
            const AppFailure.server(),
            run,
          );
          stop ??= failed;
      }
    }
    return stop;
  }

  /// An API without the batch endpoint (`404`), or a batch it refuses as a
  /// whole (`400`, `413`).
  static bool _sendSeparately(AppFailure failure) => switch (failure) {
    NotFoundFailure() || ValidationFailure() => true,
    ServerFailure(:final statusCode) => statusCode == 413,
    _ => false,
  };

  Future<void> _complete(
    OutboxOperation operation,
    SyncHandler handler,
    _Run run,
  ) async {
    await _outbox.complete(
      operation.id,
      sentPayload: operation.payload,
      onSent: () => handler.markSent(operation),
    );
    run.sent += 1;
    _log.record(SyncLogEvent.operationApplied, category: handler.category);
  }

  Future<void> _reject(
    OutboxOperation operation,
    SyncHandler handler,
    String code,
    _Run run,
  ) async {
    await _outbox.markRejected(
      operation.id,
      error: code,
      sentPayload: operation.payload,
    );
    await _states?.recordFailure(handler.category, _now(), code);
    run.rejected += 1;
    _log.record(
      SyncLogEvent.operationRejected,
      category: handler.category,
      code: code,
    );
  }

  /// Handles [error] for every operation of [queued]; returns why the run
  /// stops, or `null` to continue with the next operation.
  Future<_Stop?> _failed(List<_Queued> queued, Object error, _Run run) async {
    final failure = mapError(error);
    final code = failureCode(failure);
    switch (failure) {
      case NotSignedInFailure() ||
          UnauthorizedFailure() ||
          NotConfiguredFailure():
        return (stop: SyncStop.needsSignIn, failure: failure);
      case ValidationFailure() ||
          ConflictFailure() ||
          ForbiddenFailure() ||
          ConsentRequiredFailure() ||
          NotFoundFailure():
        for (final (:operation, :handler) in queued) {
          await _reject(operation, handler, code, run);
        }
        return null;
      case NetworkFailure() when !_isOnline():
        // Lost the connection: not the operation's fault, so not counted.
        for (final (:operation, :handler) in queued) {
          await _outbox.scheduleRetry(
            operation.id,
            attempts: operation.attempts,
            nextAttemptAt: _now().add(backoff.base),
            error: code,
          );
          await _states?.recordFailure(handler.category, _now(), code);
        }
        _log.record(SyncLogEvent.waitingForNetwork);
        return (stop: SyncStop.offline, failure: failure);
      case NetworkFailure() ||
          RateLimitedFailure() ||
          ServerFailure() ||
          StorageFailure() ||
          UnknownFailure():
        final retryAfter = failure is RateLimitedFailure
            ? failure.retryAfter
            : null;
        var retrying = false;
        for (final (:operation, :handler) in queued) {
          final attempts = operation.attempts + 1;
          await _states?.recordFailure(handler.category, _now(), code);
          if (attempts >= config.maxAttempts) {
            await _outbox.markDeadLetter(
              operation.id,
              attempts: attempts,
              error: code,
              sentPayload: operation.payload,
            );
            run.deadLettered += 1;
            _log.record(
              SyncLogEvent.operationDeadLetter,
              category: handler.category,
              code: code,
              attempt: attempts,
            );
            continue;
          }
          retrying = true;
          await _outbox.scheduleRetry(
            operation.id,
            attempts: attempts,
            nextAttemptAt: _now().add(retryAfter ?? backoff.after(attempts)),
            error: code,
          );
          _log.record(
            SyncLogEvent.operationRetry,
            category: handler.category,
            code: code,
            attempt: attempts,
          );
        }
        // Later operations wait for the retry; the queue only moves on past
        // operations that were given up.
        return retrying ? (stop: SyncStop.willRetry, failure: failure) : null;
    }
  }
}

typedef _Queued = ({OutboxOperation operation, SyncHandler handler});
typedef _Batched = ({OutboxOperation operation, BatchableSyncHandler handler});
typedef _Stop = ({SyncStop stop, AppFailure? failure});

class _Run {
  _Run(this.token);

  final String token;
  int sent = 0;
  int rejected = 0;
  int deadLettered = 0;

  SyncReport report(SyncStop stop, [AppFailure? failure]) => SyncReport(
    stop: stop,
    sent: sent,
    rejected: rejected,
    deadLettered: deadLettered,
    failure: failure,
  );
}
