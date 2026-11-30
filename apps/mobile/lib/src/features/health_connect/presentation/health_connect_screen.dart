import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../app/failure_messages.dart';
import '../../../app/providers.dart';
import '../../../app/routes.dart';
import '../../../core/errors/error_mapper.dart';
import '../../../core/time/zoned_timestamp.dart';
import '../../consent/domain/consent_catalog.dart';
import '../../life_events/presentation/life_event_labels.dart';
import '../domain/health_connect_platform.dart';
import '../domain/health_import_service.dart';
import '../domain/health_metric.dart';
import '../domain/health_record.dart';
import 'health_connect_labels.dart';
import 'health_connect_rationale_screen.dart';

/// Connects FlowWave to Health Connect and shows what is read (decision
/// 0018): availability with install or update, connect, manage
/// permissions, disconnect, the last successful sync, sync now, older
/// history and every metric's state.
class HealthConnectScreen extends ConsumerStatefulWidget {
  const HealthConnectScreen({super.key});

  @override
  ConsumerState<HealthConnectScreen> createState() =>
      _HealthConnectScreenState();
}

class _HealthConnectScreenState extends ConsumerState<HealthConnectScreen> {
  late final AppLifecycleListener _lifecycle;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    // Permissions may have changed in Health Connect's settings, and it may
    // have been installed from the Play Store.
    _lifecycle = AppLifecycleListener(
      onResume: () => ref.invalidate(healthConnectStatusProvider),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  void _show(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _run(Future<String?> Function() action) async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      final message = await action();
      if (mounted && message != null) _show(message);
    } on HealthConnectException catch (error) {
      if (mounted) _show(healthErrorMessage(l10n, error.code));
    } catch (error) {
      if (mounted) _show(failureMessage(l10n, mapError(error)));
    } finally {
      if (mounted) {
        setState(() => _busy = false);
        ref.invalidate(healthConnectStatusProvider);
      }
    }
  }

  String _reportMessage(AppLocalizations l10n, HealthImportReport report) {
    if (report.revoked.isNotEmpty) {
      return l10n.healthRevokedNotice(
        report.revoked.map((m) => healthMetricLabel(l10n, m)).join(', '),
      );
    }
    if (report.errors.isNotEmpty) {
      return healthErrorMessage(l10n, report.errors.values.first);
    }
    return l10n.healthSyncDone(report.changed);
  }

  Future<void> _connect() async {
    final l10n = AppLocalizations.of(context);
    final proceed = await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => const _ConnectSheet(),
    );
    if (proceed != true || !mounted) return;
    await _run(() async {
      final access = await ref
          .read(healthImportServiceProvider)
          .connect(HealthMetric.values.toSet());
      final allowed = HealthMetric.values.where(access.canRead).length;
      return allowed == 0 ? l10n.healthNothingAllowed : l10n.healthConnected;
    });
  }

  Future<void> _disconnect() async {
    final l10n = AppLocalizations.of(context);
    final deleteData = await showDialog<bool>(
      context: context,
      builder: (context) => const _DisconnectDialog(),
    );
    if (deleteData == null || !mounted) return;
    await _run(() async {
      await ref
          .read(healthImportServiceProvider)
          .disconnect(deleteData: deleteData);
      return deleteData
          ? l10n.healthDisconnectedDeleted
          : l10n.healthDisconnected;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final status = ref.watch(healthConnectStatusProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.healthConnectTitle),
        actions: [
          IconButton(
            key: const ValueKey('health-diagnostics'),
            tooltip: l10n.healthDiagnosticsTitle,
            icon: const Icon(Icons.troubleshoot),
            onPressed: () => context.push(Routes.healthConnectDiagnostics),
          ),
        ],
      ),
      body: SafeArea(
        child: switch (status) {
          AsyncData(:final value) => _content(context, l10n, value),
          AsyncError(:final error) => Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              error is HealthConnectException
                  ? healthErrorMessage(l10n, error.code)
                  : failureMessage(l10n, mapError(error)),
            ),
          ),
          _ => const Center(child: CircularProgressIndicator()),
        },
      ),
    );
  }

  Widget _content(
    BuildContext context,
    AppLocalizations l10n,
    HealthConnectStatus status,
  ) {
    final theme = Theme.of(context);
    final states =
        ref.watch(healthSyncStatesProvider).value ?? const <HealthSyncState>[];
    final summaries = {
      for (final summary
          in ref.watch(healthSummariesProvider).value ??
              const <HealthKindSummary>[])
        summary.kind: summary,
    };
    final lastSync = lastSuccessfulSync(states);
    final platform = ref.read(healthConnectPlatformProvider);
    final service = ref.read(healthImportServiceProvider);
    final consentOutdated =
        status.access.consentStatus == ConsentStatus.outdated;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        Text(l10n.healthIntro, style: theme.textTheme.bodyMedium),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    switch (status.availability) {
                      HealthConnectAvailability.notInstalled =>
                        l10n.healthNotInstalled,
                      HealthConnectAvailability.updateRequired =>
                        l10n.healthUpdateRequired,
                      HealthConnectAvailability.available =>
                        status.isConnected
                            ? l10n.healthStatusConnected
                            : l10n.healthStatusNotConnected,
                    },
                    key: const ValueKey('health-status'),
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                if (status.isConnected) ...[
                  const SizedBox(height: 4),
                  Text(
                    lastSync == null
                        ? l10n.healthLastSyncNever
                        : l10n.healthLastSync(
                            formatSyncTime(context, lastSync),
                          ),
                    key: const ValueKey('health-last-sync'),
                  ),
                ],
                if (consentOutdated) ...[
                  const SizedBox(height: 8),
                  Text(l10n.healthConsentOutdated),
                ],
                const SizedBox(height: 12),
                ..._actions(context, l10n, status, platform, service),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Semantics(
          header: true,
          child: Text(
            l10n.healthMetricsTitle,
            style: theme.textTheme.titleMedium,
          ),
        ),
        const SizedBox(height: 4),
        for (final metric in HealthMetric.values)
          _MetricTile(
            metric: metric,
            status: status,
            summary: summaries[metric.recordKind],
          ),
        for (final metric in UnusedHealthMetric.values)
          ListTile(
            key: ValueKey('health-unused-${metric.name}'),
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.block),
            title: Text(unusedHealthMetricLabel(l10n, metric)),
            subtitle: Text(l10n.healthMetricNotUsed),
          ),
        const SizedBox(height: 8),
        Text(l10n.healthNotMedical, style: theme.textTheme.bodySmall),
      ],
    );
  }

  List<Widget> _actions(
    BuildContext context,
    AppLocalizations l10n,
    HealthConnectStatus status,
    HealthConnectPlatform platform,
    HealthImportService service,
  ) {
    Widget button(
      String key,
      String label,
      IconData icon,
      VoidCallback? onPressed, {
      bool primary = false,
    }) {
      final style = FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(48),
      );
      return Padding(
        padding: const EdgeInsets.only(top: 8),
        child: primary
            ? FilledButton.icon(
                key: ValueKey(key),
                style: style,
                onPressed: _busy ? null : onPressed,
                icon: Icon(icon),
                label: Text(label),
              )
            : OutlinedButton.icon(
                key: ValueKey(key),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
                onPressed: _busy ? null : onPressed,
                icon: Icon(icon),
                label: Text(label),
              ),
      );
    }

    Future<String?> openStore() async =>
        await platform.openInstallOrUpdate() ? null : l10n.healthStoreMissing;

    switch (status.availability) {
      case HealthConnectAvailability.notInstalled:
        return [
          Text(l10n.healthNotInstalledBody),
          button(
            'health-install',
            l10n.healthInstall,
            Icons.download,
            () => _run(openStore),
            primary: true,
          ),
        ];
      case HealthConnectAvailability.updateRequired:
        return [
          Text(l10n.healthUpdateRequiredBody),
          button(
            'health-update',
            l10n.healthUpdate,
            Icons.system_update,
            () => _run(openStore),
            primary: true,
          ),
        ];
      case HealthConnectAvailability.available:
        if (!status.isConnected) {
          return [
            button(
              'health-connect',
              l10n.healthConnect,
              Icons.link,
              _connect,
              primary: true,
            ),
          ];
        }
        return [
          button(
            'health-sync-now',
            l10n.healthSyncNow,
            Icons.sync,
            () => _run(
              () async => _reportMessage(l10n, await service.importNow()),
            ),
            primary: true,
          ),
          button(
            'health-connect',
            l10n.healthChooseTypes,
            Icons.tune,
            _connect,
          ),
          button(
            'health-manage',
            l10n.healthManagePermissions,
            Icons.open_in_new,
            () => _run(
              () async => await platform.openSettings()
                  ? null
                  : l10n.healthStoreMissing,
            ),
          ),
          if (status.features?.historyRead ?? false)
            button(
              'health-history',
              l10n.healthImportHistory,
              Icons.history,
              () => _run(
                () async => await service.importHistory()
                    ? l10n.healthHistoryImported
                    : l10n.healthHistoryNotAllowed,
              ),
            ),
          button(
            'health-disconnect',
            l10n.healthDisconnect,
            Icons.link_off,
            _disconnect,
          ),
        ];
    }
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.metric,
    required this.status,
    required this.summary,
  });

  final HealthMetric metric;
  final HealthConnectStatus status;
  final HealthKindSummary? summary;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final access = status.access;
    final latest = summary?.latestStart;
    final String state;
    if (!status.isAvailable) {
      state = l10n.healthMetricUnavailable;
    } else if (access.consented(metric) && !access.permitted(metric)) {
      state = l10n.healthMetricSwitchedOff;
    } else if (!access.consented(metric)) {
      state = l10n.healthMetricNotAllowed;
    } else if (latest == null || (summary?.stored ?? 0) == 0) {
      state = l10n.healthMetricNoData;
    } else {
      state = l10n.healthMetricLatest(
        _day(context, latest),
        summary!.latestSources.join(', '),
      );
    }
    return ListTile(
      key: ValueKey('health-metric-${metric.channelType}'),
      contentPadding: EdgeInsets.zero,
      leading: Icon(healthMetricIcon(metric)),
      title: Text(healthMetricLabel(l10n, metric)),
      subtitle: Text(state),
    );
  }

  static String _day(BuildContext context, ZonedTimestamp at) =>
      formatEventDate(context, at);
}

/// Explains each type before Health Connect's own dialog, where the user
/// switches each one on or off.
class _ConnectSheet extends StatelessWidget {
  const _ConnectSheet();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Semantics(
              header: true,
              child: Text(
                l10n.healthConnectSheetTitle,
                style: theme.textTheme.titleLarge,
              ),
            ),
            const SizedBox(height: 8),
            Text(l10n.healthConnectSheetBody),
            const SizedBox(height: 8),
            const HealthPurposeList(),
            const SizedBox(height: 16),
            FilledButton(
              key: const ValueKey('health-connect-continue'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
              ),
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l10n.healthConnectContinue),
            ),
          ],
        ),
      ),
    );
  }
}

/// Returns `null` when cancelled, otherwise whether to delete the data.
class _DisconnectDialog extends StatefulWidget {
  const _DisconnectDialog();

  @override
  State<_DisconnectDialog> createState() => _DisconnectDialogState();
}

class _DisconnectDialogState extends State<_DisconnectDialog> {
  bool _delete = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.healthDisconnectTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.healthDisconnectBody),
          const SizedBox(height: 8),
          CheckboxListTile(
            key: const ValueKey('health-disconnect-delete'),
            contentPadding: EdgeInsets.zero,
            value: _delete,
            onChanged: (value) => setState(() => _delete = value ?? false),
            title: Text(l10n.healthDisconnectDelete),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.healthCancel),
        ),
        FilledButton(
          key: const ValueKey('health-disconnect-confirm'),
          onPressed: () => Navigator.of(context).pop(_delete),
          child: Text(l10n.healthDisconnect),
        ),
      ],
    );
  }
}
