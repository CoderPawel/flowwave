import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../domain/device_usage_service.dart';
import 'method_channel_usage_stats_platform.dart';

/// One collection in the headless engine started by the background job
/// (decision 0019): opens the encrypted database, restores the session so a
/// signed-in phone queues the upload, collects, and reports back so the job
/// can stop the engine. Never uploads: that happens when the app runs.
Future<void> runDeviceUsageBackgroundCollection({
  ProviderContainer? container,
  Future<void> Function({required bool ok}) report =
      MethodChannelUsageStatsPlatform.reportBackgroundFinished,
}) async {
  final providers = container ?? ProviderContainer();
  var ok = false;
  try {
    await providers.read(appDatabaseProvider.future);
    await providers.read(authSessionProvider).restore();
    final result = await providers
        .read(deviceUsageServiceProvider)
        .collectNow();
    ok = result.outcome != DeviceUsageCollectOutcome.failed;
  } on Object {
    // Nothing from the failure is logged; the next period runs again.
    ok = false;
  } finally {
    await report(ok: ok);
    if (container == null) providers.dispose();
  }
}
