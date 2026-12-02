import 'outbox_operation.dart';
import 'sync_category.dart';
import 'sync_scheduler.dart';
import 'sync_state_repository.dart';

/// What the data and privacy screen says about one data category
/// (decision 0021).
enum SyncCondition {
  /// Signed out: nothing is uploaded.
  off,

  /// Nothing waiting.
  upToDate,

  /// Changes are waiting and will be sent shortly.
  waiting,

  /// Changes are waiting for a network connection.
  waitingForNetwork,

  /// An upload failed; it is retried at [SyncCategoryStatus.retryAt].
  retrying,

  /// The session ended; changes wait until the user signs in again.
  needsSignIn,

  /// The server refused changes; "Try again" sends them again.
  refused,

  /// Uploads failed too often and stopped; "Try again" restarts them.
  failed,
}

class SyncCategoryStatus {
  const SyncCategoryStatus({
    required this.category,
    required this.condition,
    this.waiting = 0,
    this.stuck = 0,
    this.retryAt,
    this.lastSuccessAt,
  });

  final SyncCategory category;
  final SyncCondition condition;

  /// Pending operations.
  final int waiting;

  /// Refused and dead-letter operations.
  final int stuck;

  final DateTime? retryAt;
  final DateTime? lastSuccessAt;

  /// Whether the screen offers "Try again".
  bool get canRetry =>
      condition == SyncCondition.refused || condition == SyncCondition.failed;
}

/// Combines the queue per operation kind, the stored progress and the
/// scheduler's phase into one status per category, in [SyncCategory] order.
List<SyncCategoryStatus> categoryStatuses({
  required List<OutboxKindSummary> kinds,
  required List<SyncCategoryState> states,
  required SyncPhase phase,
  required SyncCategory? Function(String kind) categoryOf,
}) {
  final progress = {for (final state in states) state.category: state};
  return [
    for (final category in SyncCategory.values)
      _statusOf(
        category,
        [
          for (final summary in kinds)
            if (categoryOf(summary.kind) == category) summary,
        ],
        progress[category],
        phase,
      ),
  ];
}

SyncCategoryStatus _statusOf(
  SyncCategory category,
  List<OutboxKindSummary> kinds,
  SyncCategoryState? progress,
  SyncPhase phase,
) {
  var pending = 0;
  var rejected = 0;
  var deadLetter = 0;
  var retrying = false;
  DateTime? next;
  for (final kind in kinds) {
    pending += kind.pending;
    rejected += kind.rejected;
    deadLetter += kind.deadLetter;
    retrying = retrying || kind.retrying;
    final at = kind.nextAttemptAt;
    if (at != null && (next == null || at.isBefore(next))) next = at;
  }
  final condition = switch (phase) {
    SyncPhase.signedOut => SyncCondition.off,
    _ when deadLetter > 0 => SyncCondition.failed,
    _ when rejected > 0 => SyncCondition.refused,
    _ when pending == 0 => SyncCondition.upToDate,
    SyncPhase.needsSignIn => SyncCondition.needsSignIn,
    SyncPhase.waitingForNetwork => SyncCondition.waitingForNetwork,
    _ when retrying && next != null => SyncCondition.retrying,
    _ => SyncCondition.waiting,
  };
  return SyncCategoryStatus(
    category: category,
    condition: condition,
    waiting: pending,
    stuck: rejected + deadLetter,
    retryAt: condition == SyncCondition.retrying ? next : null,
    lastSuccessAt: progress?.lastSuccessAt,
  );
}
