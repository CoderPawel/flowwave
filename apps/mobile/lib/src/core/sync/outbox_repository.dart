import 'outbox_operation.dart';

/// The offline write queue. Callers enqueue inside the same database
/// transaction as the entity write (decision 0007).
abstract interface class OutboxRepository {
  /// Adds [operation] unless an operation with the same ID exists.
  /// Returns whether it was added.
  Future<bool> enqueue(OutboxOperation operation);

  /// For records sent whole with a version (decision 0016): adds
  /// [operation], or replaces the payload of the queued operation with the
  /// same ID so only the latest version is sent. A replaced operation is
  /// pending again, even if an earlier payload was rejected or dead-lettered.
  /// Returns `false` when the same payload is already queued.
  Future<bool> enqueueOrReplace(OutboxOperation operation);

  /// Pending operations due at [now], oldest first.
  Future<List<OutboxOperation>> due(DateTime now, {int limit = 50});

  /// The earliest time a pending operation becomes due, or `null`.
  Future<DateTime?> nextDueAt();

  /// Removes the sent operation and runs [onSent] (for example marking the
  /// entity synced) in the same transaction. With [sentPayload], the
  /// operation is removed only if its payload is still that one: a payload
  /// replaced while it was being sent stays queued, and [onSent] still runs.
  Future<void> complete(
    String id, {
    String? sentPayload,
    Future<void> Function()? onSent,
  });

  Future<void> scheduleRetry(
    String id, {
    required int attempts,
    required DateTime nextAttemptAt,
    required String error,
  });

  /// Marks the operation as refused for good. With [sentPayload], only if
  /// its payload is still that one; a newer payload stays pending.
  Future<void> markRejected(
    String id, {
    required String error,
    String? sentPayload,
  });

  /// Gives up on the operation after too many failed attempts. With
  /// [sentPayload], only if its payload is still that one.
  Future<void> markDeadLetter(
    String id, {
    required int attempts,
    required String error,
    String? sentPayload,
  });

  /// Makes rejected and dead-letter operations of [kinds] pending again with
  /// no attempts, due at [now]. Returns how many there were.
  Future<int> retryFailed(Set<String> kinds, DateTime now);

  /// Makes pending operations due now, for "sync now" and after sign-in.
  /// With [onlyErrors], only those whose last failure has one of these
  /// codes, for example `network` when the connection returns.
  Future<void> resetBackoff(DateTime now, {Set<String>? onlyErrors});

  Stream<OutboxSummary> watchSummary();

  Future<OutboxSummary> summary();

  /// One summary per kind that has queued operations.
  Stream<List<OutboxKindSummary>> watchKindSummaries();

  Future<void> deleteAll();
}
