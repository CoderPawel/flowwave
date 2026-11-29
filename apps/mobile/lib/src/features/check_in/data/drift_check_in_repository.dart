import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/sync/outbox_operation.dart';
import '../../../core/sync/outbox_repository.dart';
import '../../../core/time/zoned_clock.dart';
import '../../../core/time/zoned_timestamp.dart';
import '../domain/check_in.dart';
import '../domain/check_in_repository.dart';
import '../domain/check_in_rules.dart';

/// Outbox kind for check-ins, sent to `PUT /v1/check-ins/{id}`.
const String checkInOperationKind = 'check_in';

class DriftCheckInRepository implements CheckInRepository {
  DriftCheckInRepository({
    required this._db,
    required this._outbox,
    required this._clock,
    required this._isSyncEnabled,
  });

  final AppDatabase _db;
  final OutboxRepository _outbox;
  final ZonedClock _clock;
  final bool Function() _isSyncEnabled;

  $CheckInsTable get _table => _db.checkIns;

  SimpleSelectStatement<$CheckInsTable, CheckInRow> get _newestFirst =>
      _db.select(_table)..orderBy([
        (t) => OrderingTerm.desc(t.recordedAtUtc),
        (t) => OrderingTerm.desc(t.id),
      ]);

  @override
  Stream<List<CheckIn>> watchRecent({int limit = 30}) =>
      (_newestFirst..limit(limit)).watch().map(
        (rows) => rows.map(_toDomain).toList(),
      );

  @override
  Future<CheckIn?> find(String id) async {
    final row = await (_db.select(
      _table,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    return row == null ? null : _toDomain(row);
  }

  @override
  Future<CheckIn?> latestEditable(DateTime now) async {
    final row = await (_newestFirst..limit(1)).getSingleOrNull();
    if (row == null) return null;
    final latest = _toDomain(row);
    return latest.isEditableAt(now) ? latest : null;
  }

  @override
  Future<CheckInSaveResult> save(String id, CheckInValues values) async {
    final valid = validateCheckInValues(values);
    final now = await _clock.now();
    return _db.transaction(() async {
      final existing = await find(id);
      final CheckIn saved;
      if (existing == null) {
        saved = CheckIn(
          id: id,
          version: 1,
          recordedAt: now,
          changedAt: now,
          values: valid,
        );
        await _db.into(_table).insert(_toRow(saved));
      } else {
        if (existing.values == valid) {
          return CheckInSaveResult(
            checkIn: existing,
            created: false,
            changed: false,
          );
        }
        if (!existing.isEditableAt(now.instant)) {
          throw CheckInEditWindowClosed(existing.editableUntil);
        }
        saved = existing.copyWith(
          version: existing.version + 1,
          // A clock set back must not date the edit before the check-in.
          changedAt: now.instant.isBefore(existing.recordedAt.instant)
              ? existing.recordedAt
              : now,
          values: valid,
        );
        await (_db.update(
          _table,
        )..where((t) => t.id.equals(id))).write(_toRow(saved));
      }
      if (_isSyncEnabled()) await _enqueue(saved);
      return CheckInSaveResult(
        checkIn: saved,
        created: existing == null,
        changed: true,
      );
    });
  }

  @override
  Future<int> enqueueUnsynced() => _db.transaction(() async {
    final rows =
        await (_db.select(_table)
              ..where(
                (t) =>
                    t.syncedVersion.isNull() |
                    t.syncedVersion.isSmallerThan(t.version),
              )
              ..orderBy([(t) => OrderingTerm.asc(t.recordedAtUtc)]))
            .get();
    var queued = 0;
    for (final row in rows) {
      if (await _enqueue(_toDomain(row))) queued += 1;
    }
    return queued;
  });

  @override
  Future<void> markSynced(String id, int version) =>
      (_db.update(_table)..where(
            (t) =>
                t.id.equals(id) &
                (t.syncedVersion.isNull() |
                    t.syncedVersion.isSmallerThanValue(version)),
          ))
          .write(CheckInsCompanion(syncedVersion: Value(version)));

  @override
  Future<void> deleteAll() => _db.delete(_table).go();

  Future<bool> _enqueue(CheckIn checkIn) {
    final now = _clock.nowUtc();
    return _outbox.enqueueOrReplace(
      OutboxOperation(
        id: checkIn.id,
        kind: checkInOperationKind,
        payload: jsonEncode(checkIn.toRequestJson()),
        createdAt: now,
        nextAttemptAt: now,
      ),
    );
  }

  static CheckInsCompanion _toRow(CheckIn checkIn) => CheckInsCompanion(
    id: Value(checkIn.id),
    recordedAtUtc: Value(checkIn.recordedAt.instant),
    recordedTimeZone: Value(checkIn.recordedAt.timeZone),
    recordedUtcOffsetMinutes: Value(checkIn.recordedAt.utcOffsetMinutes),
    changedAtUtc: Value(checkIn.changedAt.instant),
    changedTimeZone: Value(checkIn.changedAt.timeZone),
    changedUtcOffsetMinutes: Value(checkIn.changedAt.utcOffsetMinutes),
    energyLevel: Value(checkIn.values.energy),
    focusLevel: Value(checkIn.values.focus),
    overloadLevel: Value(checkIn.values.overload),
    moodLevel: Value(checkIn.values.mood),
    sleepinessLevel: Value(checkIn.values.sleepiness),
    stressLevel: Value(checkIn.values.stress),
    note: Value(checkIn.values.note),
    version: Value(checkIn.version),
    syncedVersion: Value(checkIn.syncedVersion),
  );

  static CheckIn _toDomain(CheckInRow row) => CheckIn(
    id: row.id,
    version: row.version,
    recordedAt: ZonedTimestamp.at(
      row.recordedAtUtc,
      timeZone: row.recordedTimeZone,
      utcOffsetMinutes: row.recordedUtcOffsetMinutes,
    ),
    changedAt: ZonedTimestamp.at(
      row.changedAtUtc,
      timeZone: row.changedTimeZone,
      utcOffsetMinutes: row.changedUtcOffsetMinutes,
    ),
    values: CheckInValues(
      energy: row.energyLevel,
      focus: row.focusLevel,
      overload: row.overloadLevel,
      mood: row.moodLevel,
      sleepiness: row.sleepinessLevel,
      stress: row.stressLevel,
      note: row.note,
    ),
    syncedVersion: row.syncedVersion,
  );
}
