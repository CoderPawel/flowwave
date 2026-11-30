import 'dart:convert';
import 'dart:math' as math;

import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/ids.dart';
import '../../../core/sync/outbox_operation.dart';
import '../../../core/sync/outbox_repository.dart';
import '../../../core/time/zone_rules.dart';
import '../../../core/time/zoned_clock.dart';
import '../../../core/time/zoned_timestamp.dart';
import '../domain/life_event.dart';
import '../domain/life_event_repository.dart';
import '../domain/life_event_rules.dart';

/// Outbox kind for lifestyle events, sent to `PUT /v1/life-events/{id}`.
const String lifeEventOperationKind = 'life_event';

/// How many recent events are scanned for distinct recent choices.
const int _recentScanLimit = 50;

class DriftLifeEventRepository implements LifeEventRepository {
  DriftLifeEventRepository({
    required this._db,
    required this._outbox,
    required this._clock,
    required this._isSyncEnabled,
  });

  final AppDatabase _db;
  final OutboxRepository _outbox;
  final ZonedClock _clock;
  final bool Function() _isSyncEnabled;

  $LifeEventsTable get _table => _db.lifeEvents;

  @override
  Stream<List<LifeEvent>> watchDay(DateTime fromUtc, DateTime toUtc) {
    final query = _db.select(_table)
      ..where(
        (t) =>
            t.deleted.equals(false) &
            ((t.startAtUtc.isBiggerOrEqualValue(fromUtc.toUtc()) &
                    t.startAtUtc.isSmallerThanValue(toUtc.toUtc())) |
                (t.type.equals(LifeEventType.focus.name) &
                    t.endAtUtc.isNull()) |
                (t.type.equals(LifeEventType.sleep.name) &
                    t.endAtUtc.isBiggerOrEqualValue(fromUtc.toUtc()) &
                    t.endAtUtc.isSmallerThanValue(toUtc.toUtc()))),
      )
      ..orderBy([
        (t) => OrderingTerm.desc(t.startAtUtc),
        (t) => OrderingTerm.desc(t.id),
      ]);
    return query.watch().map((rows) => rows.map(_toDomain).toList());
  }

  SimpleSelectStatement<$LifeEventsTable, LifeEventRow> get _runningFocus =>
      _db.select(_table)
        ..where(
          (t) =>
              t.deleted.equals(false) &
              t.type.equals(LifeEventType.focus.name) &
              t.endAtUtc.isNull(),
        )
        ..orderBy([(t) => OrderingTerm.desc(t.startAtUtc)])
        ..limit(1);

  @override
  Stream<LifeEvent?> watchRunningFocus() => _runningFocus
      .watchSingleOrNull()
      .map((row) => row == null ? null : _toDomain(row));

  @override
  Stream<List<QuickChoice>> watchRecentChoices({int limit = 4}) {
    final query = _db.select(_table)
      ..where(
        (t) =>
            t.deleted.equals(false) &
            t.type.equals(LifeEventType.focus.name).not() &
            t.choice.isNotNull(),
      )
      ..orderBy([
        // Exercise and rest are logged when they end.
        (t) => OrderingTerm.desc(coalesce([t.endAtUtc, t.startAtUtc])),
        (t) => OrderingTerm.desc(t.id),
      ])
      ..limit(_recentScanLimit);
    return query.watch().map((rows) {
      final choices = <QuickChoice>{};
      for (final row in rows) {
        choices.add(_quickChoiceOf(_toDomain(row)));
        if (choices.length == limit) break;
      }
      return choices.toList();
    });
  }

  @override
  Future<LifeEvent?> find(String id) async {
    final row = await (_db.select(
      _table,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    return row == null ? null : _toDomain(row);
  }

  Future<LifeEvent> _require(String id) async =>
      await find(id) ?? (throw LifeEventNotFound(id));

  @override
  Future<LifeEvent> log(QuickChoice choice) async {
    final now = await _clock.now();
    return _db.transaction(() async {
      final type = choice.type;
      final duration = type.hasDuration
          ? choice.duration ?? await _lastDuration(type, choice.choice)
          : null;
      final details = validateLifeEventDetails(
        LifeEventDetails(
          type: type,
          startAt: duration == null ? now : _before(now, duration),
          endAt: duration == null ? null : now,
          choice: choice.choice,
          amount: type == LifeEventType.caffeine ? choice.amount : null,
        ),
        now.instant,
      );
      return _write(LifeEvent(id: newUuid(), version: 1, details: details));
    });
  }

  @override
  Future<LifeEvent> create(LifeEventDetails details) async {
    final now = _clock.nowUtc();
    return _db.transaction(() async {
      final valid = validateLifeEventDetails(
        details.copyWith(deleted: false),
        now,
      );
      return _write(LifeEvent(id: newUuid(), version: 1, details: valid));
    });
  }

  @override
  Future<LifeEvent?> latestOfType(LifeEventType type) async {
    final row =
        await (_db.select(_table)
              ..where((t) => t.deleted.equals(false) & t.type.equals(type.name))
              ..orderBy([(t) => OrderingTerm.desc(t.startAtUtc)])
              ..limit(1))
            .getSingleOrNull();
    return row == null ? null : _toDomain(row);
  }

  @override
  Future<LifeEvent> startFocus() async {
    final now = await _clock.now();
    return _db.transaction(() async {
      final running = await _runningFocus.getSingleOrNull();
      if (running != null) return _toDomain(running);
      final details = LifeEventDetails(type: LifeEventType.focus, startAt: now);
      return _write(LifeEvent(id: newUuid(), version: 1, details: details));
    });
  }

  @override
  Future<LifeEvent> stopFocus(String id) async {
    final now = await _clock.now();
    return _db.transaction(() async {
      final existing = await _require(id);
      if (!existing.isRunningFocus) return existing;
      final start = existing.details.startAt.instant;
      final longest = Duration(
        minutes: lifeEventDurationMinutes[LifeEventType.focus]!.max,
      );
      final ZonedTimestamp end;
      if (!now.instant.isAfter(start)) {
        // The clock was set back while the session ran.
        end = _after(existing.details.startAt, const Duration(seconds: 1));
      } else if (now.instant.difference(start) > longest) {
        // A session left running for more than a day ends at the longest
        // allowed length; the user can correct the end in the editor.
        end = _after(existing.details.startAt, longest);
      } else {
        end = now;
      }
      return _write(
        existing.copyWith(
          version: existing.version + 1,
          details: existing.details.copyWith(endAt: end),
        ),
      );
    });
  }

  @override
  Future<LifeEvent> save(String id, LifeEventDetails details) async {
    final now = _clock.nowUtc();
    return _db.transaction(() async {
      final existing = await _require(id);
      final valid = validateLifeEventDetails(
        details.copyWith(
          type: existing.type,
          deleted: existing.details.deleted,
        ),
        now,
      );
      if (valid == existing.details) return existing;
      return _write(
        existing.copyWith(version: existing.version + 1, details: valid),
      );
    });
  }

  @override
  Future<LifeEvent> delete(String id) => _db.transaction(() async {
    final existing = await _require(id);
    if (existing.details.deleted) return existing;
    if (_isSyncEnabled()) {
      await _write(
        existing.copyWith(
          version: existing.version + 1,
          details: existing.details.copyWith(deleted: true),
        ),
      );
    } else {
      // Without an account the server never had the event.
      await (_db.delete(_table)..where((t) => t.id.equals(id))).go();
    }
    return existing;
  });

  @override
  Future<LifeEvent> restore(LifeEvent previous) async {
    final now = _clock.nowUtc();
    return _db.transaction(() async {
      final existing = await find(previous.id);
      // Without the row (removed once the server had the deletion), the
      // deletion was the version after [previous].
      final deletedVersion = existing?.version ?? previous.version + 1;
      final details = validateLifeEventDetails(
        previous.details.copyWith(deleted: false),
        now,
      );
      return _write(
        LifeEvent(
          id: previous.id,
          version: math.max(deletedVersion, previous.version) + 1,
          details: details,
          syncedVersion: existing?.syncedVersion ?? previous.syncedVersion,
        ),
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
              ..orderBy([(t) => OrderingTerm.asc(t.startAtUtc)]))
            .get();
    var queued = 0;
    for (final row in rows) {
      if (await _enqueue(_toDomain(row))) queued += 1;
    }
    return queued;
  });

  @override
  Future<void> markSynced(String id, int version) => _db.transaction(() async {
    await (_db.update(_table)..where(
          (t) =>
              t.id.equals(id) &
              (t.syncedVersion.isNull() |
                  t.syncedVersion.isSmallerThanValue(version)),
        ))
        .write(LifeEventsCompanion(syncedVersion: Value(version)));
    await (_db.delete(_table)..where(
          (t) =>
              t.id.equals(id) &
              t.deleted.equals(true) &
              t.syncedVersion.isBiggerOrEqual(t.version),
        ))
        .go();
  });

  @override
  Future<void> deleteAll() => _db.delete(_table).go();

  Future<LifeEvent> _write(LifeEvent event) async {
    await _db.into(_table).insertOnConflictUpdate(_toRow(event));
    if (_isSyncEnabled()) await _enqueue(event);
    return event;
  }

  Future<bool> _enqueue(LifeEvent event) {
    final now = _clock.nowUtc();
    return _outbox.enqueueOrReplace(
      OutboxOperation(
        id: event.id,
        kind: lifeEventOperationKind,
        payload: jsonEncode(event.toRequestJson()),
        createdAt: now,
        nextAttemptAt: now,
      ),
    );
  }

  /// The duration last logged for [choice], or its default.
  Future<Duration> _lastDuration(LifeEventType type, String choice) async {
    final row =
        await (_db.select(_table)
              ..where(
                (t) =>
                    t.deleted.equals(false) &
                    t.type.equals(type.name) &
                    t.choice.equals(choice) &
                    t.endAtUtc.isNotNull(),
              )
              ..orderBy([(t) => OrderingTerm.desc(t.endAtUtc)])
              ..limit(1))
            .getSingleOrNull();
    if (row == null) return defaultLifeEventDuration(type, choice);
    return _wholeMinutes(type, _toDomain(row).details.duration!);
  }

  static Duration _wholeMinutes(LifeEventType type, Duration duration) {
    final bounds = lifeEventDurationMinutes[type]!;
    final minutes = (duration.inSeconds / 60).round();
    return Duration(
      minutes: minutes.clamp(math.max(bounds.min, 1), bounds.max),
    );
  }

  static QuickChoice _quickChoiceOf(LifeEvent event) {
    final details = event.details;
    final duration = details.duration;
    return QuickChoice(
      type: event.type,
      choice: details.choice!,
      amount: details.amount,
      duration: event.type.hasDuration && duration != null
          ? _wholeMinutes(event.type, duration)
          : null,
    );
  }

  static ZonedTimestamp _before(ZonedTimestamp at, Duration duration) =>
      zonedTimestampIn(
        at.timeZone,
        at.instant.subtract(duration),
        fallbackOffsetMinutes: at.utcOffsetMinutes,
      );

  static ZonedTimestamp _after(ZonedTimestamp at, Duration duration) =>
      zonedTimestampIn(
        at.timeZone,
        at.instant.add(duration),
        fallbackOffsetMinutes: at.utcOffsetMinutes,
      );

  static LifeEventsCompanion _toRow(LifeEvent event) {
    final d = event.details;
    return LifeEventsCompanion(
      id: Value(event.id),
      type: Value(d.type.name),
      choice: Value(d.choice),
      amount: Value(d.amount),
      startAtUtc: Value(d.startAt.instant),
      startTimeZone: Value(d.startAt.timeZone),
      startUtcOffsetMinutes: Value(d.startAt.utcOffsetMinutes),
      endAtUtc: Value(d.endAt?.instant),
      endTimeZone: Value(d.endAt?.timeZone),
      endUtcOffsetMinutes: Value(d.endAt?.utcOffsetMinutes),
      note: Value(d.note),
      deleted: Value(d.deleted),
      version: Value(event.version),
      syncedVersion: Value(event.syncedVersion),
    );
  }

  static LifeEvent _toDomain(LifeEventRow row) {
    final endAt = row.endAtUtc;
    return LifeEvent(
      id: row.id,
      version: row.version,
      details: LifeEventDetails(
        type: LifeEventType.tryParse(row.type)!,
        startAt: ZonedTimestamp.at(
          row.startAtUtc,
          timeZone: row.startTimeZone,
          utcOffsetMinutes: row.startUtcOffsetMinutes,
        ),
        endAt: endAt == null
            ? null
            : ZonedTimestamp.at(
                endAt,
                timeZone: row.endTimeZone!,
                utcOffsetMinutes: row.endUtcOffsetMinutes!,
              ),
        choice: row.choice,
        amount: row.amount,
        note: row.note,
        deleted: row.deleted,
      ),
      syncedVersion: row.syncedVersion,
    );
  }
}
