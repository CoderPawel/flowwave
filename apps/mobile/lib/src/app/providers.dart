import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../core/config/api_config.dart';
import '../core/database/app_database.dart';
import '../core/database/database_key_store.dart';
import '../core/database/encrypted_database.dart';
import '../core/network/api_dio.dart';
import '../core/network/auth_interceptor.dart';
import '../core/network/gzip_request_interceptor.dart';
import '../core/sync/drift_outbox_repository.dart';
import '../core/sync/method_channel_sync_platform.dart';
import '../core/sync/outbox_operation.dart';
import '../core/sync/outbox_repository.dart';
import '../core/sync/sync_batch_remote.dart';
import '../core/sync/sync_config.dart';
import '../core/sync/sync_log.dart';
import '../core/sync/sync_platform.dart';
import '../core/sync/sync_scheduler.dart';
import '../core/sync/sync_service.dart';
import '../core/sync/sync_state_repository.dart';
import '../core/sync/sync_status.dart';
import '../core/time/zoned_clock.dart';
import '../features/auth/data/dio_auth_api.dart';
import '../features/auth/data/secure_token_store.dart';
import '../features/auth/domain/auth_api.dart';
import '../features/auth/domain/auth_session.dart';
import '../features/auth/domain/logout_cleanup.dart';
import '../features/auth/domain/token_store.dart';
import '../features/check_in/data/check_in_sync_handler.dart';
import '../features/check_in/data/dio_check_in_remote_data_source.dart';
import '../features/check_in/data/drift_check_in_repository.dart';
import '../features/check_in/domain/check_in.dart';
import '../features/check_in/domain/check_in_repository.dart';
import '../features/consent/data/consent_sync_handler.dart';
import '../features/consent/data/dio_consent_remote_data_source.dart';
import '../features/consent/data/drift_consent_repository.dart';
import '../features/consent/domain/consent_catalog.dart';
import '../features/consent/domain/consent_decision.dart';
import '../features/consent/domain/consent_repository.dart';
import '../features/consent/domain/consent_status.dart';
import '../features/device_usage/data/device_usage_upload_sync_handler.dart';
import '../features/device_usage/data/dio_device_usage_remote_data_source.dart';
import '../features/device_usage/data/drift_device_usage_store.dart';
import '../features/device_usage/data/method_channel_usage_stats_platform.dart';
import '../features/device_usage/domain/device_usage_auto_collect.dart';
import '../features/device_usage/domain/device_usage_bucket.dart';
import '../features/device_usage/domain/device_usage_service.dart';
import '../features/device_usage/domain/device_usage_store.dart';
import '../features/device_usage/domain/usage_stats_platform.dart';
import '../features/health_connect/data/dio_health_import_remote_data_source.dart';
import '../features/health_connect/data/drift_health_store.dart';
import '../features/health_connect/data/health_upload_sync_handler.dart';
import '../features/health_connect/data/method_channel_health_connect_platform.dart';
import '../features/health_connect/domain/health_auto_import.dart';
import '../features/health_connect/domain/health_connect_platform.dart';
import '../features/health_connect/domain/health_import_service.dart';
import '../features/health_connect/domain/health_record.dart';
import '../features/health_connect/domain/health_store.dart';
import '../features/life_events/data/dio_life_event_remote_data_source.dart';
import '../features/life_events/data/drift_life_event_repository.dart';
import '../features/life_events/data/life_event_sync_handler.dart';
import '../features/life_events/domain/life_event.dart';
import '../features/life_events/domain/life_event_repository.dart';
import '../features/privacy/data/dio_account_repository.dart';
import '../features/privacy/domain/account_repository.dart';
import '../features/reminders/data/local_reminder_notifications.dart';
import '../features/reminders/domain/reminder_notifications.dart';
import '../features/reminders/domain/reminder_service.dart';
import '../features/reminders/presentation/reminder_text.dart';
import '../features/settings/data/drift_settings_repository.dart';
import '../features/settings/domain/app_settings.dart';
import '../features/settings/domain/settings_repository.dart';
import 'notification_routes.dart';
import 'routes.dart';

// The composition root: every dependency is created here and overridden in
// tests. Screens read repositories through these providers only.

/// `null` when the build has no API: the app runs fully offline.
final apiBaseUrlProvider = Provider<Uri?>((ref) => apiBaseUrl());

final secureStorageProvider = Provider<FlutterSecureStorage>(
  (ref) => const FlutterSecureStorage(),
);

final databaseKeyStoreProvider = Provider<DatabaseKeyStore>(
  (ref) => SecureDatabaseKeyStore(storage: ref.watch(secureStorageProvider)),
);

/// Opens the database. Tests replace it with an in-memory database.
final databaseOpenerProvider = Provider<Future<AppDatabase> Function()>(
  (ref) =>
      () => openEncryptedDatabase(keys: ref.read(databaseKeyStoreProvider)),
);

/// Deletes the database file and its key. Tests replace it.
final databaseResetterProvider = Provider<Future<void> Function()>(
  (ref) =>
      () => deleteDatabaseFiles(keys: ref.read(databaseKeyStoreProvider)),
);

/// Startup failures are shown to the user instead of retried silently: a
/// wrong database key never fixes itself.
Duration? _noRetry(int retryCount, Object error) => null;

final appDatabaseProvider = FutureProvider<AppDatabase>((ref) async {
  final database = await ref.watch(databaseOpenerProvider)();
  ref.onDispose(database.close);
  return database;
}, retry: _noRetry);

/// The open database. Only read after startup finished.
final databaseProvider = Provider<AppDatabase>(
  (ref) => ref.watch(appDatabaseProvider).requireValue,
);

final zonedClockProvider = Provider<ZonedClock>((ref) => DeviceZonedClock());

/// Replaced in tests with a fake transport.
final httpClientAdapterProvider = Provider<HttpClientAdapter?>((ref) => null);

Dio? _createDio(Ref ref) {
  final baseUrl = ref.watch(apiBaseUrlProvider);
  if (baseUrl == null) return null;
  final dio = createApiDio(
    baseUrl,
    adapter: ref.watch(httpClientAdapterProvider),
  );
  ref.onDispose(dio.close);
  return dio;
}

/// For the authentication endpoints, which take no access token.
final publicDioProvider = Provider<Dio?>(_createDio);

/// Sync limits from the build (decision 0021).
final syncConfigProvider = Provider<SyncConfig>(
  (ref) => SyncConfig.fromEnvironment(),
);

final _syncPlatformProvider = Provider<MethodChannelSyncPlatform>(
  (ref) => MethodChannelSyncPlatform(),
);

/// Shared by the app and the background engine. Replaced in tests.
final processLockProvider = Provider<ProcessLock>(
  (ref) => ref.watch(_syncPlatformProvider),
);

/// Replaced in tests with a fake network.
final networkMonitorProvider = Provider<NetworkMonitor>(
  (ref) => ref.watch(_syncPlatformProvider),
);

/// Replaced in tests with a recording fake.
final backgroundSyncProvider = Provider<BackgroundSync>(
  (ref) => ref.watch(_syncPlatformProvider),
);

/// Replaced in tests to read what sync logs.
final syncLogProvider = Provider<SyncLog>((ref) => SyncLog());

/// For every other endpoint: adds and refreshes the access token, and
/// compresses large upload bodies.
final authenticatedDioProvider = Provider<Dio?>((ref) {
  final dio = _createDio(ref);
  if (dio == null) return null;
  final AccessTokenSource tokens = ref.watch(authSessionProvider);
  dio.interceptors
    ..add(AuthInterceptor(tokens: tokens, dio: dio))
    ..add(
      GzipRequestInterceptor(
        thresholdBytes: ref.watch(syncConfigProvider).compressAboveBytes,
        paths: const {'v1/health-imports', 'v1/device-usage', 'v1/sync/batch'},
      ),
    );
  return dio;
});

final tokenStoreProvider = Provider<TokenStore>(
  (ref) => SecureTokenStore(storage: ref.watch(secureStorageProvider)),
);

final authApiProvider = Provider<AuthApi>((ref) {
  final dio = ref.watch(publicDioProvider);
  return dio == null ? const UnconfiguredAuthApi() : DioAuthApi(dio: dio);
});

/// Account data removed from the phone at sign-out (decision 0013). Each
/// feature that stores account data adds its table here.
final Provider<LogoutCleanup> logoutCleanupProvider = Provider<LogoutCleanup>(
  (ref) => LogoutCleanup()
    ..register(
      'outbox_operations',
      () => ref.read(outboxRepositoryProvider).deleteAll(),
    )
    ..register(
      'consent_decisions',
      () => ref.read(consentRepositoryProvider).deleteAll(),
    )
    ..register(
      'check_ins',
      () => ref.read(checkInRepositoryProvider).deleteAll(),
    )
    ..register(
      'life_events',
      () => ref.read(lifeEventRepositoryProvider).deleteAll(),
    )
    ..register(
      'health_records, health_sync_states',
      () => ref.read(healthStoreProvider).deleteAll(),
    )
    ..register(
      'device_usage_buckets, device_usage_states',
      () => ref.read(deviceUsageStoreProvider).deleteAll(),
    )
    ..register(
      'sync_category_states',
      () => ref.read(syncStateRepositoryProvider).deleteAll(),
    ),
);

final Provider<AuthSession> authSessionProvider = Provider<AuthSession>((ref) {
  final session = AuthSession(
    api: ref.watch(authApiProvider),
    store: ref.watch(tokenStoreProvider),
    cleanup: ref.watch(logoutCleanupProvider),
    lock: ref.watch(processLockProvider),
    now: ref.watch(zonedClockProvider).nowUtc,
  );
  ref.onDispose(session.dispose);
  return session;
});

/// Rebuilds dependents when the user signs in or out.
final isSignedInProvider = Provider<bool>((ref) {
  final session = ref.watch(authSessionProvider);
  void changed() => ref.invalidateSelf();
  session.addListener(changed);
  ref.onDispose(() => session.removeListener(changed));
  return session.isSignedIn;
});

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => DriftSettingsRepository(ref.watch(databaseProvider)),
);

final settingsProvider = StreamProvider<AppSettings>(
  (ref) => ref.watch(settingsRepositoryProvider).watch(),
);

final outboxRepositoryProvider = Provider<OutboxRepository>(
  (ref) => DriftOutboxRepository(ref.watch(databaseProvider)),
);

final outboxSummaryProvider = StreamProvider<OutboxSummary>(
  (ref) => ref.watch(outboxRepositoryProvider).watchSummary(),
);

final outboxKindSummariesProvider = StreamProvider<List<OutboxKindSummary>>(
  (ref) => ref.watch(outboxRepositoryProvider).watchKindSummaries(),
);

final syncStateRepositoryProvider = Provider<SyncStateRepository>(
  (ref) => DriftSyncStateRepository(ref.watch(databaseProvider)),
);

final syncCategoryStatesProvider = StreamProvider<List<SyncCategoryState>>(
  (ref) => ref.watch(syncStateRepositoryProvider).watchAll(),
);

final syncBatchRemoteProvider = Provider<SyncBatchRemoteDataSource>((ref) {
  final dio = ref.watch(authenticatedDioProvider);
  return dio == null
      ? const UnconfiguredSyncBatchRemoteDataSource()
      : DioSyncBatchRemoteDataSource(dio);
});

final Provider<ConsentRepository> consentRepositoryProvider =
    Provider<ConsentRepository>(
      (ref) => DriftConsentRepository(
        db: ref.watch(databaseProvider),
        outbox: ref.watch(outboxRepositoryProvider),
        // Read lazily: the session's sign-out cleanup uses this repository,
        // so watching the session here would be a dependency cycle.
        isSyncEnabled: () => ref.read(authSessionProvider).isSignedIn,
        now: ref.watch(zonedClockProvider).nowUtc,
      ),
    );

final consentLogProvider = StreamProvider<List<ConsentDecision>>(
  (ref) => ref.watch(consentRepositoryProvider).watchLog(),
);

final consentRemoteProvider = Provider<ConsentRemoteDataSource>((ref) {
  final dio = ref.watch(authenticatedDioProvider);
  return dio == null
      ? const UnconfiguredConsentRemoteDataSource()
      : DioConsentRemoteDataSource(dio);
});

final accountRepositoryProvider = Provider<AccountRepository>((ref) {
  final dio = ref.watch(authenticatedDioProvider);
  return dio == null
      ? const UnconfiguredAccountRepository()
      : DioAccountRepository(dio);
});

final consentSyncHandlerProvider = Provider<ConsentSyncHandler>(
  (ref) => ConsentSyncHandler(
    repository: ref.watch(consentRepositoryProvider),
    remote: ref.watch(consentRemoteProvider),
    now: ref.watch(zonedClockProvider).nowUtc,
  ),
);

final Provider<CheckInRepository> checkInRepositoryProvider =
    Provider<CheckInRepository>(
      (ref) => DriftCheckInRepository(
        db: ref.watch(databaseProvider),
        outbox: ref.watch(outboxRepositoryProvider),
        clock: ref.watch(zonedClockProvider),
        // Read lazily, as for consent: sign-out cleanup uses this repository.
        isSyncEnabled: () => ref.read(authSessionProvider).isSignedIn,
      ),
    );

final recentCheckInsProvider = StreamProvider<List<CheckIn>>(
  (ref) => ref.watch(checkInRepositoryProvider).watchRecent(),
);

final checkInRemoteProvider = Provider<CheckInRemoteDataSource>((ref) {
  final dio = ref.watch(authenticatedDioProvider);
  return dio == null
      ? const UnconfiguredCheckInRemoteDataSource()
      : DioCheckInRemoteDataSource(dio);
});

final checkInSyncHandlerProvider = Provider<CheckInSyncHandler>(
  (ref) => CheckInSyncHandler(
    repository: ref.watch(checkInRepositoryProvider),
    remote: ref.watch(checkInRemoteProvider),
  ),
);

final Provider<LifeEventRepository> lifeEventRepositoryProvider =
    Provider<LifeEventRepository>(
      (ref) => DriftLifeEventRepository(
        db: ref.watch(databaseProvider),
        outbox: ref.watch(outboxRepositoryProvider),
        clock: ref.watch(zonedClockProvider),
        // Read lazily, as for consent: sign-out cleanup uses this repository.
        isSyncEnabled: () => ref.read(authSessionProvider).isSignedIn,
      ),
    );

/// Today's events in the phone's current zone, newest first. Invalidated
/// when the app returns to the foreground, so a new day starts empty.
final todayLifeEventsProvider = StreamProvider<List<LifeEvent>>((ref) {
  final now = ref.watch(zonedClockProvider).nowUtc().toLocal();
  final start = DateTime(now.year, now.month, now.day);
  final end = DateTime(now.year, now.month, now.day + 1);
  return ref.watch(lifeEventRepositoryProvider).watchDay(start, end);
});

final runningFocusProvider = StreamProvider<LifeEvent?>(
  (ref) => ref.watch(lifeEventRepositoryProvider).watchRunningFocus(),
);

final recentChoicesProvider = StreamProvider<List<QuickChoice>>(
  (ref) => ref.watch(lifeEventRepositoryProvider).watchRecentChoices(),
);

final lifeEventRemoteProvider = Provider<LifeEventRemoteDataSource>((ref) {
  final dio = ref.watch(authenticatedDioProvider);
  return dio == null
      ? const UnconfiguredLifeEventRemoteDataSource()
      : DioLifeEventRemoteDataSource(dio);
});

final lifeEventSyncHandlerProvider = Provider<LifeEventSyncHandler>(
  (ref) => LifeEventSyncHandler(
    repository: ref.watch(lifeEventRepositoryProvider),
    remote: ref.watch(lifeEventRemoteProvider),
  ),
);

/// Replaced in tests with a fake Health Connect.
final healthConnectPlatformProvider = Provider<HealthConnectPlatform>(
  (ref) => MethodChannelHealthConnectPlatform(),
);

final Provider<HealthStore> healthStoreProvider = Provider<HealthStore>(
  (ref) => DriftHealthStore(
    db: ref.watch(databaseProvider),
    // Read lazily, as for consent: sign-out cleanup uses this store.
    isSyncEnabled: () => ref.read(authSessionProvider).isSignedIn,
  ),
);

final healthImportRemoteProvider = Provider<HealthImportRemoteDataSource>((
  ref,
) {
  final dio = ref.watch(authenticatedDioProvider);
  return dio == null
      ? const UnconfiguredHealthImportRemoteDataSource()
      : DioHealthImportRemoteDataSource(dio);
});

final healthUploadSyncHandlerProvider = Provider<HealthUploadSyncHandler>(
  (ref) => HealthUploadSyncHandler(
    store: ref.watch(healthStoreProvider),
    remote: ref.watch(healthImportRemoteProvider),
    outbox: ref.watch(outboxRepositoryProvider),
    consent: ref.watch(consentRepositoryProvider),
    isSyncEnabled: () => ref.read(authSessionProvider).isSignedIn,
    config: ref.watch(syncConfigProvider),
    now: ref.watch(zonedClockProvider).nowUtc,
  ),
);

final healthImportServiceProvider = Provider<HealthImportService>(
  (ref) => HealthImportService(
    platform: ref.watch(healthConnectPlatformProvider),
    store: ref.watch(healthStoreProvider),
    consent: ref.watch(consentRepositoryProvider),
    clock: ref.watch(zonedClockProvider),
    uploads: ref.watch(healthUploadSyncHandlerProvider),
  ),
);

/// Imports at startup and when the app returns, at most every 15 minutes.
final healthAutoImportProvider = Provider<HealthAutoImport>(
  (ref) => HealthAutoImport(
    service: ref.watch(healthImportServiceProvider),
    consent: ref.watch(consentRepositoryProvider),
    now: ref.watch(zonedClockProvider).nowUtc,
  ),
);

final healthSyncStatesProvider = StreamProvider<List<HealthSyncState>>(
  (ref) => ref.watch(healthStoreProvider).watchStates(),
);

final healthSummariesProvider = StreamProvider<List<HealthKindSummary>>(
  (ref) => ref.watch(healthStoreProvider).watchSummaries(),
);

/// Replaced in tests with a fake usage channel.
final usageStatsPlatformProvider = Provider<UsageStatsPlatform>(
  (ref) => MethodChannelUsageStatsPlatform(),
);

final Provider<DeviceUsageStore> deviceUsageStoreProvider =
    Provider<DeviceUsageStore>(
      (ref) => DriftDeviceUsageStore(ref.watch(databaseProvider)),
    );

final deviceUsageRemoteProvider = Provider<DeviceUsageRemoteDataSource>((ref) {
  final dio = ref.watch(authenticatedDioProvider);
  return dio == null
      ? const UnconfiguredDeviceUsageRemoteDataSource()
      : DioDeviceUsageRemoteDataSource(dio);
});

final deviceUsageUploadSyncHandlerProvider =
    Provider<DeviceUsageUploadSyncHandler>(
      (ref) => DeviceUsageUploadSyncHandler(
        store: ref.watch(deviceUsageStoreProvider),
        remote: ref.watch(deviceUsageRemoteProvider),
        outbox: ref.watch(outboxRepositoryProvider),
        consent: ref.watch(consentRepositoryProvider),
        isSyncEnabled: () => ref.read(authSessionProvider).isSignedIn,
        config: ref.watch(syncConfigProvider),
        now: ref.watch(zonedClockProvider).nowUtc,
      ),
    );

final deviceUsageServiceProvider = Provider<DeviceUsageService>(
  (ref) => DeviceUsageService(
    platform: ref.watch(usageStatsPlatformProvider),
    store: ref.watch(deviceUsageStoreProvider),
    consent: ref.watch(consentRepositoryProvider),
    clock: ref.watch(zonedClockProvider),
    uploads: ref.watch(deviceUsageUploadSyncHandlerProvider),
  ),
);

/// Collects at startup and when the app returns, at most every 30 minutes.
final deviceUsageAutoCollectProvider = Provider<DeviceUsageAutoCollect>(
  (ref) => DeviceUsageAutoCollect(
    service: ref.watch(deviceUsageServiceProvider),
    now: ref.watch(zonedClockProvider).nowUtc,
  ),
);

/// The consent and Android's usage access. Invalidated when the app returns
/// to the foreground, because access is changed in Android's settings.
final deviceUsageAccessProvider = FutureProvider<DeviceUsageAccess>((ref) {
  ref.watch(consentLogProvider);
  return ref.watch(deviceUsageServiceProvider).access();
});

final deviceUsageStateProvider = StreamProvider<DeviceUsageState>(
  (ref) => ref.watch(deviceUsageStoreProvider).watchState(),
);

final deviceUsageSummaryProvider = StreamProvider<DeviceUsageSummary>(
  (ref) => ref.watch(deviceUsageStoreProvider).watchSummary(),
);

/// While watched, keeps the background job scheduled exactly while the
/// device usage consent is given, whichever screen changed it.
final deviceUsageScheduleProvider = Provider<void>((ref) {
  final service = ref.watch(deviceUsageServiceProvider);
  ref.listen(consentLogProvider, (_, next) {
    if (next.hasValue) unawaited(service.applySchedule());
  }, fireImmediately: true);
});

/// The sync handlers, consent first: the server needs the grant before
/// health and device usage uploads.
final syncHandlersProvider = Provider<List<SyncHandler>>(
  (ref) => [
    ref.watch(consentSyncHandlerProvider),
    ref.watch(checkInSyncHandlerProvider),
    ref.watch(lifeEventSyncHandlerProvider),
    ref.watch(healthUploadSyncHandlerProvider),
    ref.watch(deviceUsageUploadSyncHandlerProvider),
  ],
);

/// Also used alone by the background job's headless engine.
final syncServiceProvider = Provider<SyncService>((ref) {
  final session = ref.watch(authSessionProvider);
  final network = ref.watch(networkMonitorProvider);
  return SyncService(
    outbox: ref.watch(outboxRepositoryProvider),
    handlers: ref.watch(syncHandlersProvider),
    isEnabled: () => session.isSignedIn,
    batchRemote: ref.watch(syncBatchRemoteProvider),
    states: ref.watch(syncStateRepositoryProvider),
    config: ref.watch(syncConfigProvider),
    isOnline: () => network.isOnline,
    lock: ref.watch(processLockProvider),
    log: ref.watch(syncLogProvider),
    now: ref.watch(zonedClockProvider).nowUtc,
  );
});

final syncSchedulerProvider = Provider<SyncScheduler>((ref) {
  final session = ref.watch(authSessionProvider);
  final outbox = ref.watch(outboxRepositoryProvider);
  final scheduler = SyncScheduler(
    service: ref.watch(syncServiceProvider),
    outbox: outbox,
    participants: [
      ref.watch(consentSyncHandlerProvider),
      ref.watch(checkInSyncHandlerProvider),
      ref.watch(lifeEventSyncHandlerProvider),
      ref.watch(healthUploadSyncHandlerProvider),
      ref.watch(deviceUsageUploadSyncHandlerProvider),
    ],
    isSignedIn: () => session.isSignedIn,
    network: ref.watch(networkMonitorProvider),
    background: ref.watch(backgroundSyncProvider),
    now: ref.watch(zonedClockProvider).nowUtc,
  );
  var signedIn = session.isSignedIn;
  void authChanged() {
    if (session.isSignedIn && !signedIn) unawaited(scheduler.onSyncEnabled());
    if (!session.isSignedIn && signedIn) unawaited(scheduler.onSignedOut());
    signedIn = session.isSignedIn;
  }

  session.addListener(authChanged);
  ref.onDispose(() {
    session.removeListener(authChanged);
    unawaited(scheduler.dispose());
  });
  return scheduler;
});

/// What sync is doing right now.
final syncPhaseProvider = StreamProvider<SyncPhase>((ref) async* {
  final scheduler = ref.watch(syncSchedulerProvider);
  yield scheduler.phase;
  yield* scheduler.phases;
});

/// The upload state of every data category, for the data and privacy
/// screen (decision 0021).
final syncCategoryStatusesProvider = Provider<List<SyncCategoryStatus>>((ref) {
  final service = ref.watch(syncServiceProvider);
  final signedIn = ref.watch(isSignedInProvider);
  final phase = ref.watch(syncPhaseProvider).value;
  return categoryStatuses(
    kinds: ref.watch(outboxKindSummariesProvider).value ?? const [],
    states: ref.watch(syncCategoryStatesProvider).value ?? const [],
    phase: signedIn ? (phase ?? SyncPhase.idle) : SyncPhase.signedOut,
    categoryOf: service.categoryOf,
  );
});

final reminderNotificationsProvider = Provider<ReminderNotifications>(
  (ref) => LocalReminderNotifications(),
);

final reminderServiceProvider = Provider<ReminderService>((ref) {
  final service = ReminderService(
    notifications: ref.watch(reminderNotificationsProvider),
    clock: ref.watch(zonedClockProvider),
    textFor: reminderTextFor,
    payload: Routes.newCheckIn,
  );
  ref.onDispose(service.dispose);
  return service;
});

/// While watched, keeps the scheduled reminders equal to the settings and
/// the notifications consent.
final reminderSyncProvider = Provider<void>((ref) {
  final service = ref.watch(reminderServiceProvider);
  void apply() {
    final settings = ref.read(settingsProvider).value;
    final log = ref.read(consentLogProvider).value;
    if (settings == null || log == null) return;
    unawaited(
      service.apply(
        settings: settings,
        consentGranted: consentState(log, ConsentType.notifications).isGranted,
      ),
    );
  }

  ref
    ..listen(settingsProvider, (_, _) => apply())
    ..listen(consentLogProvider, (_, _) => apply());
  apply();
});

/// Opens storage, restores the session, starts sync and notes the reminder
/// that started the app, if any. The router shows the startup screen until
/// this completes.
final startupProvider = FutureProvider<AppSettings>((ref) async {
  await ref.watch(appDatabaseProvider.future);
  final session = ref.read(authSessionProvider);
  await session.restore();
  final settings = await ref.read(settingsRepositoryProvider).load();
  final scheduler = ref.read(syncSchedulerProvider)..start();
  if (session.isSignedIn) unawaited(scheduler.onSyncEnabled());
  final reminders = ref.read(reminderServiceProvider);
  final pendingRoute = ref.read(pendingNotificationRouteProvider.notifier);
  await reminders.initialize(pendingRoute.open);
  pendingRoute.open(await reminders.launchPayload());
  await _openHealthConnectRationale(ref, pendingRoute.open);
  unawaited(ref.read(healthAutoImportProvider).onAppStarted());
  final deviceUsage = ref.read(deviceUsageServiceProvider);
  ref
      .read(usageStatsPlatformProvider)
      .setCollectHandler(() => deviceUsage.collectNow());
  unawaited(ref.read(deviceUsageAutoCollectProvider).onAppStarted());
  return settings;
}, retry: _noRetry);

/// Health Connect opens FlowWave with a rationale action from its permission
/// screen, at launch or while the app runs.
Future<void> _openHealthConnectRationale(
  Ref ref,
  void Function(String? route) open,
) async {
  final platform = ref.read(healthConnectPlatformProvider);
  String? routeFor(String? action) => action == 'show_permissions_rationale'
      ? Routes.healthConnectRationale
      : null;
  final subscription = platform.launchActions.listen(
    (action) => open(routeFor(action)),
  );
  ref.onDispose(subscription.cancel);
  try {
    open(routeFor(await platform.takeLaunchAction()));
  } on HealthConnectException {
    // No Health Connect: nothing opened FlowWave from it.
  }
}

/// `null` while starting; then whether onboarding is complete.
final onboardingCompletedProvider = Provider<bool?>((ref) {
  final startup = ref.watch(startupProvider);
  if (!startup.hasValue || startup.hasError) return null;
  final settings = ref.watch(settingsProvider).value ?? startup.requireValue;
  return settings.onboardingCompleted;
});
