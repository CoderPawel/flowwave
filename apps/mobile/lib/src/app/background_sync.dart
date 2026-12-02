import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/sync/method_channel_sync_platform.dart';
import 'providers.dart';

/// One sync in the headless engine started by the background job
/// (decision 0021): opens the encrypted database, restores the session,
/// sends what is due, and reports when the job should run next. Nothing is
/// logged beyond what `SyncLog` allows.
Future<void> runBackgroundSync({
  ProviderContainer? container,
  Future<void> Function({required bool ok, Duration? nextDelay})? report,
}) async {
  final providers = container ?? ProviderContainer();
  final finished =
      report ?? MethodChannelSyncPlatform().reportBackgroundFinished;
  var ok = false;
  Duration? nextDelay;
  try {
    await providers.read(appDatabaseProvider.future);
    final session = providers.read(authSessionProvider);
    await session.restore();
    if (session.isSignedIn) {
      await providers.read(networkMonitorProvider).start();
      await providers.read(syncServiceProvider).syncNow();
      final due = await providers.read(outboxRepositoryProvider).nextDueAt();
      if (due != null && session.isSignedIn) {
        final wait = due.difference(
          providers.read(zonedClockProvider).nowUtc(),
        );
        nextDelay = wait.isNegative ? Duration.zero : wait;
      }
    }
    ok = true;
  } on Object {
    // Nothing from the failure is logged; WorkManager retries the job.
    ok = false;
  } finally {
    await finished(ok: ok, nextDelay: nextDelay);
    if (container == null) providers.dispose();
  }
}
