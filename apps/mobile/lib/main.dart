import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'src/app/background_sync.dart';
import 'src/app/flowwave_app.dart';
import 'src/features/device_usage/data/device_usage_background.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: FlowWaveApp()));
}

/// Started by `UsageCollectionWorker.kt` in a headless engine when FlowWave
/// is not running (decision 0019).
@pragma('vm:entry-point')
Future<void> deviceUsageBackgroundMain() async {
  WidgetsFlutterBinding.ensureInitialized();
  await runDeviceUsageBackgroundCollection();
}

/// Started by `SyncWorker.kt` in a headless engine when FlowWave is not
/// running (decision 0021).
@pragma('vm:entry-point')
Future<void> syncBackgroundMain() async {
  WidgetsFlutterBinding.ensureInitialized();
  await runBackgroundSync();
}
