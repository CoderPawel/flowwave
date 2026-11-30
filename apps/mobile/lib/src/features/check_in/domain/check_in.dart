import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/time/zoned_timestamp.dart';
import 'check_in_rules.dart';

part 'check_in.freezed.dart';

/// What the user entered. Optional values are `null` when skipped; they are
/// stored and sent as skipped, never guessed (rules 11 and 12).
@freezed
abstract class CheckInValues with _$CheckInValues {
  const factory CheckInValues({
    required int energy,
    required int focus,
    required int overload,
    int? mood,
    int? sleepiness,
    int? stress,
    String? note,
  }) = _CheckInValues;
}

/// One self check-in of form version 2 (decision 0016).
@freezed
abstract class CheckIn with _$CheckIn {
  const CheckIn._();

  const factory CheckIn({
    required String id,

    /// 1 when created, plus one for each saved edit.
    required int version,

    /// When the check-in was first saved. Never changes.
    required ZonedTimestamp recordedAt,

    /// When the current version was saved.
    required ZonedTimestamp changedAt,
    required CheckInValues values,

    /// The highest version the server confirmed; `null` until the first.
    int? syncedVersion,
  }) = _CheckIn;

  /// Whether the server has this version.
  bool get isSynced => syncedVersion != null && syncedVersion! >= version;

  /// The end of the 15-minute edit window.
  DateTime get editableUntil => recordedAt.instant.add(checkInEditWindow);

  bool isEditableAt(DateTime now) => !now.toUtc().isAfter(editableUntil);

  /// The body of `PUT /v1/check-ins/{id}`.
  Map<String, Object?> toRequestJson() => {
    'version': version,
    'recordedAt': recordedAt.toJson(),
    'changedAt': changedAt.toJson(),
    'energy': values.energy,
    'focus': values.focus,
    'overload': values.overload,
    'mood': values.mood,
    'sleepiness': values.sleepiness,
    'stress': values.stress,
    'note': values.note,
  };
}
