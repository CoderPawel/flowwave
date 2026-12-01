import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';
import '../features/settings/domain/app_settings.dart';
import 'notification_routes.dart';
import 'providers.dart';
import 'router.dart';
import 'routes.dart';
import 'theme.dart';

final _notificationTargetProvider =
    Provider<({bool? onboardingCompleted, String? route})>(
      (ref) => (
        onboardingCompleted: ref.watch(onboardingCompletedProvider),
        route: ref.watch(pendingNotificationRouteProvider),
      ),
    );

class FlowWaveApp extends ConsumerStatefulWidget {
  const FlowWaveApp({super.key});

  @override
  ConsumerState<FlowWaveApp> createState() => _FlowWaveAppState();
}

class _FlowWaveAppState extends ConsumerState<FlowWaveApp> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () {
        if (ref.read(onboardingCompletedProvider) != null) {
          ref.read(syncSchedulerProvider).onAppResumed();
          unawaited(ref.read(healthAutoImportProvider).onAppResumed());
          unawaited(ref.read(deviceUsageAutoCollectProvider).onAppResumed());
          // Usage access may have changed in Android's settings.
          ref.invalidate(deviceUsageAccessProvider);
          // The device may have moved to another time zone.
          unawaited(ref.read(reminderServiceProvider).refresh());
          // A new day, or a new zone, changes which events are today's.
          ref.invalidate(todayLifeEventsProvider);
        }
      },
    );
    ref.listenManual(
      _notificationTargetProvider,
      (_, target) => _onNotificationTarget(target),
      fireImmediately: true,
    );
  }

  void _onNotificationTarget(
    ({bool? onboardingCompleted, String? route}) target,
  ) {
    if (target.route == null || target.onboardingCompleted == null) return;
    if (target.onboardingCompleted == false &&
        target.route != Routes.healthConnectRationale) {
      // A check-in makes no sense before the welcome flow is done; the
      // Health Connect rationale is shown at any time.
      ref.read(pendingNotificationRouteProvider.notifier).take();
      return;
    }
    _openPendingRoute();
  }

  /// Opens the route after the frame, once the router has left the startup
  /// screen, so on a cold start the check-in opens on top of Today.
  void _openPendingRoute([int framesWaited = 0]) {
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        if (!mounted) return;
        final router = ref.read(routerProvider);
        final current = router.routerDelegate.currentConfiguration;
        final location = current.isEmpty ? Routes.splash : current.uri.path;
        if (location == Routes.splash && framesWaited < 20) {
          _openPendingRoute(framesWaited + 1);
          return;
        }
        final route = ref
            .read(pendingNotificationRouteProvider.notifier)
            .take();
        if (route == null || location == route) return;
        unawaited(router.push(route));
      })
      ..scheduleFrame();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final started = ref.watch(onboardingCompletedProvider) != null;
    if (started) {
      ref
        ..watch(reminderSyncProvider)
        ..watch(deviceUsageScheduleProvider);
    }
    final settings = started
        ? ref.watch(settingsProvider).value ?? const AppSettings()
        : const AppSettings();
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: themeModeFor(settings.theme),
      locale: localeFor(settings.language),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        // From material_ui, which also adds the widgets and Cupertino
        // delegates; the SDK's flutter_localizations copy targets the
        // built-in Material library.
        ...GlobalMaterialLocalizations.delegates,
      ],
      routerConfig: ref.watch(routerProvider),
    );
  }
}
