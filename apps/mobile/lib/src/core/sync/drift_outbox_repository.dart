import 'package:drift/drift.dart';

import '../database/app_database.dart';
import 'outbox_operation.dart';
import 'outbox_repository.dart';

class DriftOutboxRepository implements OutboxRepository {
  DriftOutboxRepository(this._db);

  final AppDatabase _db;

  $OutboxOperationsTable get _table => _db.outboxOperations;

  static final String _pending = OutboxStatus.pending.storedName;

  @override
  Future<bool> enqueue(OutboxOperation operation) => _db.transaction(() async {
    if (await _exists(operation.id)) return false;
    await _db
        .into(_table)
        .insert(
          OutboxOperationsCompanion.insert(
            id: operation.id,
            kind: operation.kind,
            payload: operation.payload,
            createdAtUtc: operation.createdAt.toUtc(),
            attempts: Value(operation.attempts),
            nextAttemptAtUtc: operation.nextAttemptAt.toUtc(),
            status: Value(operation.status.storedName),
            lastError: Value(operation.lastError),
          ),
        );
    return true;
  });

  @override
  Future<bool> enqueueOrReplace(OutboxOperation operation) => _db.transaction(
    () async {
      final existing = await (_db.select(
        _table,
      )..where((t) => t.id.equals(operation.id))).getSingleOrNull();
      if (existing == null) return enqueue(operation);
      if (existing.payload == operation.payload) return false;
      await (_db.update(_table)..where((t) => t.id.equals(operation.id))).write(
        OutboxOperationsCompanion(
          payload: Value(operation.payload),
          attempts: const Value(0),
          nextAttemptAtUtc: Value(operation.nextAttemptAt.toUtc()),
          status: Value(_pending),
          lastError: const Value(null),
        ),
      );
      return true;
    },
  );

  Future<bool> _exists(String id) async =>
      await (_db.select(
        _table,
      )..where((t) => t.id.equals(id))).getSingleOrNull() !=
      null;

  @override
  Future<List<OutboxOperation>> due(DateTime now, {int limit = 50}) async {
    final rows =
        await (_db.select(_table)
              ..where(
                (t) =>
                    t.status.equals(_pending) &
                    t.nextAttemptAtUtc.isSmallerOrEqualValue(now.toUtc()),
              )
              ..orderBy([
                (t) => OrderingTerm.asc(t.createdAtUtc),
                (t) => OrderingTerm.asc(t.id),
              ])
              ..limit(limit))
            .get();
    return rows.map(_toDomain).toList();
  }

  @override
  Future<DateTime?> nextDueAt() async {
    // Not MIN(): on dates stored as text drift wraps it in datetime(), which
    // drops the milliseconds, so the retry timer would fire too early.
    final row =
        await (_db.select(_table)
              ..where((t) => t.status.equals(_pending))
              ..orderBy([(t) => OrderingTerm.asc(t.nextAttemptAtUtc)])
              ..limit(1))
            .getSingleOrNull();
    return row?.nextAttemptAtUtc.toUtc();
  }

  @override
  Future<void> complete(
    String id, {
    String? sentPayload,
    Future<void> Function()? onSent,
  }) => _db.transaction(() async {
    await (_db.delete(_table)..where((t) => _matches(t, id, sentPayload))).go();
    if (onSent != null) await onSent();
  });

  Expression<bool> _matches(
    $OutboxOperationsTable t,
    String id,
    String? payload,
  ) => payload == null
      ? t.id.equals(id)
      : t.id.equals(id) & t.payload.equals(payload);

  @override
  Future<void> scheduleRetry(
    String id, {
    required int attempts,
    required DateTime nextAttemptAt,
    required String error,
  }) => (_db.update(_table)..where((t) => t.id.equals(id))).write(
    OutboxOperationsCompanion(
      attempts: Value(attempts),
      nextAttemptAtUtc: Value(nextAttemptAt.toUtc()),
      lastError: Value(error),
    ),
  );

  @override
  Future<void> markRejected(
    String id, {
    required String error,
    String? sentPayload,
  }) => (_db.update(_table)..where((t) => _matches(t, id, sentPayload))).write(
    OutboxOperationsCompanion(
      status: Value(OutboxStatus.rejected.storedName),
      lastError: Value(error),
    ),
  );

  @override
  Future<void> markDeadLetter(
    String id, {
    required int attempts,
    required String error,
    String? sentPayload,
  }) => (_db.update(_table)..where((t) => _matches(t, id, sentPayload))).write(
    OutboxOperationsCompanion(
      status: Value(OutboxStatus.deadLetter.storedName),
      attempts: Value(attempts),
      lastError: Value(error),
    ),
  );

  @override
  Future<int> retryFailed(Set<String> kinds, DateTime now) =>
      (_db.update(_table)..where(
            (t) =>
                t.kind.isIn(kinds) &
                t.status.isIn([
                  OutboxStatus.rejected.storedName,
                  OutboxStatus.deadLetter.storedName,
                ]),
          ))
          .write(
            OutboxOperationsCompanion(
              status: Value(_pending),
              attempts: const Value(0),
              nextAttemptAtUtc: Value(now.toUtc()),
              lastError: const Value(null),
            ),
          );

  @override
  Future<void> resetBackoff(DateTime now, {Set<String>? onlyErrors}) =>
      (_db.update(_table)..where((t) {
            final pending = t.status.equals(_pending);
            return onlyErrors == null
                ? pending
                : pending & t.lastError.isIn(onlyErrors);
          }))
          .write(
            OutboxOperationsCompanion(nextAttemptAtUtc: Value(now.toUtc())),
          );

  @override
  Stream<OutboxSummary> watchSummary() =>
      _summaryQuery().watchSingle().map(_readSummary);

  @override
  Future<OutboxSummary> summary() async =>
      _readSummary(await _summaryQuery().getSingle());

  Selectable<QueryRow> _summaryQuery() => _db.customSelect(
    'SELECT '
    "COALESCE(SUM(status = 'pending'), 0) AS pending, "
    "COALESCE(SUM(status = 'rejected'), 0) AS rejected, "
    "COALESCE(SUM(status = 'dead_letter'), 0) AS dead_letter "
    'FROM outbox_operations',
    readsFrom: {_table},
  );

  OutboxSummary _readSummary(QueryRow row) => OutboxSummary(
    pending: row.read<int>('pending'),
    rejected: row.read<int>('rejected'),
    deadLetter: row.read<int>('dead_letter'),
  );

  @override
  Stream<List<OutboxKindSummary>> watchKindSummaries() => _db
      .customSelect(
        'SELECT kind, '
        "COALESCE(SUM(status = 'pending'), 0) AS pending, "
        "COALESCE(SUM(status = 'rejected'), 0) AS rejected, "
        "COALESCE(SUM(status = 'dead_letter'), 0) AS dead_letter, "
        "MIN(CASE WHEN status = 'pending' THEN next_attempt_at_utc END) "
        'AS next_attempt, '
        "COALESCE(MAX(status = 'pending' AND attempts > 0), 0) AS retrying "
        'FROM outbox_operations GROUP BY kind ORDER BY kind',
        readsFrom: {_table},
      )
      .watch()
      .map(
        (rows) => [
          for (final row in rows)
            OutboxKindSummary(
              kind: row.read<String>('kind'),
              pending: row.read<int>('pending'),
              rejected: row.read<int>('rejected'),
              deadLetter: row.read<int>('dead_letter'),
              nextAttemptAt: row
                  .readNullableWithType(
                    _table.nextAttemptAtUtc.type,
                    'next_attempt',
                  )
                  ?.toUtc(),
              retrying: row.read<int>('retrying') == 1,
            ),
        ],
      );

  @override
  Future<void> deleteAll() => _db.delete(_table).go();

  OutboxOperation _toDomain(OutboxOperationRow row) => OutboxOperation(
    id: row.id,
    kind: row.kind,
    payload: row.payload,
    createdAt: row.createdAtUtc.toUtc(),
    attempts: row.attempts,
    nextAttemptAt: row.nextAttemptAtUtc.toUtc(),
    status: OutboxStatus.fromStored(row.status),
    lastError: row.lastError,
  );
}
