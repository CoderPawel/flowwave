import 'dart:async';

import '../errors/error_mapper.dart';
import 'outbox_operation.dart';
import 'outbox_repository.dart';
import 'sync_category.dart';
import 'sync_platform.dart';
import 'sync_service.dart';

/// What sync is doing, for the data and privacy screen (decision 0021).
enum SyncPhase {
  signedOut,
  idle,
  syncing,
  waitingForRetry,
  waitingForNetwork,
  needsSignIn,
}

/// Decides when [SyncService] runs: at start, after something is enqueued,
/// when sync turns on, when the app returns to the foreground, when a retry
/// becomes due, when the network returns, on request, and from the
/// background job (decisions 0015 and 0021).
class SyncScheduler {
  SyncScheduler({
    required this._service,
    required this._outbox,
    required Iterable<SyncParticipant> participants,
    bool Function()? isSignedIn,
    this._network = const AlwaysOnlineNetworkMonitor(),
    this._background = const NoBackgroundSync(),
    DateTime Function()? now,
  }) : _participants = List.unmodifiable(participants),
       _isSignedIn = isSignedIn ?? (() => true),
       _now = now ?? (() => DateTime.now().toUtc());

  final SyncService _service;
  final OutboxRepository _outbox;
  final List<SyncParticipant> _participants;
  final bool Function() _isSignedIn;
  final NetworkMonitor _network;
  final BackgroundSync _background;
  final DateTime Function() _now;

  /// How long to wait while the background job holds the sync lock.
  static const Duration busyRetry = Duration(seconds: 30);

  final StreamController<SyncPhase> _phases =
      StreamController<SyncPhase>.broadcast();
  StreamSubscription<OutboxSummary>? _summaries;
  StreamSubscription<bool>? _networkChanges;
  Timer? _retryTimer;
  DateTime? _backgroundDue;
  bool _backgroundScheduled = false;
  bool _disposed = false;
  int _lastPending = 0;
  late SyncPhase _phase = _isSignedIn() ? SyncPhase.idle : SyncPhase.signedOut;

  SyncPhase get phase => _phase;

  /// Emits every phase change.
  Stream<SyncPhase> get phases => _phases.stream;

  void start() {
    _summaries ??= _outbox.watchSummary().listen((summary) {
      final grew = summary.pending > _lastPending;
      _lastPending = summary.pending;
      if (grew) unawaited(run());
    });
    _background.setSyncHandler(() => run());
    unawaited(_startNetwork());
  }

  Future<void> _startNetwork() async {
    try {
      await _network.start();
    } on Object {
      // Without network events sync still runs on every other trigger.
    }
    if (_disposed) return;
    _networkChanges ??= _network.changes.listen((online) {
      if (online) {
        unawaited(onNetworkRestored());
      } else if (_isSignedIn()) {
        _setPhase(SyncPhase.waitingForNetwork);
      }
    });
    await run();
  }

  /// Sync just turned on (the user signed in): queue what the server does
  /// not have yet and send it without waiting for backoff.
  Future<SyncReport> onSyncEnabled() => _guard(() async {
    for (final participant in _participants) {
      await participant.prepareForSync();
    }
    await _outbox.resetBackoff(_now());
    return run();
  });

  /// The user signed out: the queue was deleted with the account data.
  Future<void> onSignedOut() async {
    _retryTimer?.cancel();
    _retryTimer = null;
    _setPhase(SyncPhase.signedOut);
    await _cancelBackground();
  }

  /// The user asked to sync now.
  Future<SyncReport> syncNow() => _guard(() async {
    await _outbox.resetBackoff(_now());
    return run();
  });

  /// "Try again" for one data category: its refused and dead-letter
  /// operations become pending again and are sent.
  Future<SyncReport> retryCategory(SyncCategory category) => _guard(() async {
    await _service.retryCategory(category);
    return run();
  });

  /// A network is back: failures caused by the lost connection are retried
  /// at once; server backoffs stay.
  Future<SyncReport> onNetworkRestored() => _guard(() async {
    await _outbox.resetBackoff(_now(), onlyErrors: const {'network'});
    return run();
  });

  void onAppResumed() => unawaited(run());

  /// Never throws: callers trigger it without waiting for the result.
  Future<SyncReport> run() => _guard(() async {
    if (_disposed) return const SyncReport(stop: SyncStop.disabled);
    if (_isSignedIn() && _network.isOnline) _setPhase(SyncPhase.syncing);
    final report = await _service.syncNow();
    if (_disposed) return report;
    final next = await _outbox.nextDueAt();
    _setPhase(_phaseAfter(report, next));
    await _scheduleRetry(report, next);
    return report;
  });

  SyncPhase _phaseAfter(SyncReport report, DateTime? next) =>
      switch (report.stop) {
        SyncStop.disabled => SyncPhase.signedOut,
        SyncStop.needsSignIn => SyncPhase.needsSignIn,
        SyncStop.offline => SyncPhase.waitingForNetwork,
        SyncStop.willRetry || SyncStop.busy => SyncPhase.waitingForRetry,
        SyncStop.completed =>
          next == null ? SyncPhase.idle : SyncPhase.waitingForRetry,
      };

  void _setPhase(SyncPhase phase) {
    if (_disposed || phase == _phase) return;
    _phase = phase;
    _phases.add(phase);
  }

  Future<SyncReport> _guard(Future<SyncReport> Function() body) async {
    if (_disposed) return const SyncReport(stop: SyncStop.disabled);
    try {
      return await body();
    } catch (error) {
      if (_disposed) return const SyncReport(stop: SyncStop.disabled);
      _setPhase(SyncPhase.waitingForRetry);
      return SyncReport(stop: SyncStop.willRetry, failure: mapError(error));
    }
  }

  Future<void> _scheduleRetry(SyncReport report, DateTime? next) async {
    _retryTimer?.cancel();
    _retryTimer = null;
    if (_disposed) return;
    if (!_isSignedIn() || next == null) {
      await _cancelBackground();
      return;
    }
    final now = _now();
    var wait = next.difference(now);
    if (report.stop == SyncStop.busy && wait < busyRetry) wait = busyRetry;
    if (wait > Duration.zero) {
      _retryTimer = Timer(wait, () => unawaited(run()));
    }
    // The job takes over when the app is closed; it waits for a network.
    final due = now.add(wait.isNegative ? Duration.zero : wait);
    if (_backgroundScheduled && _backgroundDue == due) return;
    _backgroundDue = due;
    _backgroundScheduled = true;
    await _background.schedule(due.difference(now));
  }

  Future<void> _cancelBackground() async {
    if (!_backgroundScheduled) return;
    _backgroundScheduled = false;
    _backgroundDue = null;
    await _background.cancel();
  }

  Future<void> dispose() async {
    _disposed = true;
    _retryTimer?.cancel();
    await _summaries?.cancel();
    await _networkChanges?.cancel();
    await _phases.close();
  }
}
