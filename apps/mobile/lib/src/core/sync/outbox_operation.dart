import 'package:freezed_annotation/freezed_annotation.dart';

part 'outbox_operation.freezed.dart';

enum OutboxStatus {
  /// Waiting to be sent, now or after [OutboxOperation.nextAttemptAt].
  pending('pending'),

  /// Refused by the API for good; kept so the user can see it and retry.
  rejected('rejected'),

  /// Failed too many times in a row; waits for a manual retry or a newer
  /// version of the record (decision 0021).
  deadLetter('dead_letter');

  const OutboxStatus(this.storedName);

  /// The value in `outbox_operations.status`.
  final String storedName;

  static OutboxStatus fromStored(String value) => values.firstWhere(
    (status) => status.storedName == value,
    orElse: () => throw ArgumentError.value(value, 'status'),
  );
}

/// One queued write (decision 0007).
@freezed
abstract class OutboxOperation with _$OutboxOperation {
  const factory OutboxOperation({
    /// Equal to the ID of the entity it uploads, so enqueuing twice is a
    /// no-op and the API can replay it safely (rule 7).
    required String id,
    required String kind,
    required String payload,
    required DateTime createdAt,
    @Default(0) int attempts,
    required DateTime nextAttemptAt,
    @Default(OutboxStatus.pending) OutboxStatus status,
    String? lastError,
  }) = _OutboxOperation;
}

/// Counts shown on the data and privacy screen.
@freezed
abstract class OutboxSummary with _$OutboxSummary {
  const factory OutboxSummary({
    @Default(0) int pending,
    @Default(0) int rejected,
    @Default(0) int deadLetter,
  }) = _OutboxSummary;
}

/// The queue of one operation kind, for the status per data category.
@freezed
abstract class OutboxKindSummary with _$OutboxKindSummary {
  const factory OutboxKindSummary({
    required String kind,
    @Default(0) int pending,
    @Default(0) int rejected,
    @Default(0) int deadLetter,

    /// The earliest next attempt of a pending operation.
    DateTime? nextAttemptAt,

    /// Whether a pending operation already failed at least once.
    @Default(false) bool retrying,
  }) = _OutboxKindSummary;
}
