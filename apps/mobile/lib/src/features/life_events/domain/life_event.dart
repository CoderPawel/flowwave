import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/time/zoned_timestamp.dart';

part 'life_event.freezed.dart';

/// The lifestyle events (decision 0017) and sleep entered by hand (decision
/// 0018). The names are the API's.
enum LifeEventType {
  meal,
  caffeine,
  exercise,
  rest,
  focus,
  sleep;

  /// Logged as just finished, with a start and an end.
  bool get hasDuration => this == exercise || this == rest;

  /// One moment only: meals and caffeine.
  bool get isInstant => this == meal || this == caffeine;

  static LifeEventType? tryParse(Object? name) {
    for (final type in values) {
      if (type.name == name) return type;
    }
    return null;
  }
}

/// What the user logged. Values the user did not give are `null`, and are
/// stored and sent as not given, never guessed (rules 11 and 12).
@freezed
abstract class LifeEventDetails with _$LifeEventDetails {
  const LifeEventDetails._();

  const factory LifeEventDetails({
    required LifeEventType type,

    /// When it happened, or started.
    required ZonedTimestamp startAt,

    /// `null` for meals and caffeine, and while a focus session runs. Sleep
    /// starts at bedtime and ends at wake time.
    ZonedTimestamp? endAt,

    /// One of `lifeEventChoices[type]`; `null` for focus and sleep.
    String? choice,

    /// Caffeine only; `null` when left out.
    String? amount,
    String? note,

    /// A deletion is a version too, so it synchronizes and can be undone.
    @Default(false) bool deleted,
  }) = _LifeEventDetails;

  Duration? get duration => endAt?.instant.difference(startAt.instant);
}

/// One lifestyle event on this phone.
@freezed
abstract class LifeEvent with _$LifeEvent {
  const LifeEvent._();

  const factory LifeEvent({
    required String id,

    /// 1 when created, plus one for each saved change.
    required int version,
    required LifeEventDetails details,

    /// The highest version the server confirmed; `null` until the first.
    int? syncedVersion,
  }) = _LifeEvent;

  LifeEventType get type => details.type;

  /// Whether the server has this version.
  bool get isSynced => syncedVersion != null && syncedVersion! >= version;

  bool get isRunningFocus =>
      type == LifeEventType.focus && details.endAt == null && !details.deleted;

  /// The body of `PUT /v1/life-events/{id}`.
  Map<String, Object?> toRequestJson() => {
    'version': version,
    'type': type.name,
    'startAt': details.startAt.toJson(),
    'endAt': details.endAt?.toJson(),
    'choice': details.choice,
    'amount': details.amount,
    'note': details.note,
    'deleted': details.deleted,
  };
}

/// Something the user can log in one tap: a choice from the sheet, or a
/// recent choice repeated. [duration] is `null` for meals and caffeine, and
/// for exercise and rest means "the duration last used for this choice".
@freezed
abstract class QuickChoice with _$QuickChoice {
  const factory QuickChoice({
    required LifeEventType type,
    required String choice,
    String? amount,
    Duration? duration,
  }) = _QuickChoice;
}
