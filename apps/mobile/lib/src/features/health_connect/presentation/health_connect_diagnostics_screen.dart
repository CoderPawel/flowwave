import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../app/failure_messages.dart';
import '../../../app/providers.dart';
import '../../../core/errors/error_mapper.dart';
import '../domain/health_connect_platform.dart';
import '../domain/health_metric.dart';
import '../domain/health_record.dart';
import 'health_connect_labels.dart';

/// Health Connect diagnostics (decision 0018): status, features,
/// permissions and, per type, the import state and counts. Never values,
/// changes tokens or record IDs.
class HealthConnectDiagnosticsScreen extends ConsumerStatefulWidget {
  const HealthConnectDiagnosticsScreen({super.key});

  @override
  ConsumerState<HealthConnectDiagnosticsScreen> createState() =>
      _HealthConnectDiagnosticsScreenState();
}

class _HealthConnectDiagnosticsScreenState
    extends ConsumerState<HealthConnectDiagnosticsScreen> {
  bool _busy = false;

  Future<void> _readAgain() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    String message;
    try {
      final report = await ref
          .read(healthImportServiceProvider)
          .importNow(readEverythingAgain: true);
      message = report.errors.isEmpty
          ? l10n.healthSyncDone(report.changed)
          : healthErrorMessage(l10n, report.errors.values.first);
    } on HealthConnectException catch (error) {
      message = healthErrorMessage(l10n, error.code);
    } catch (error) {
      message = failureMessage(l10n, mapError(error));
    }
    if (!mounted) return;
    setState(() => _busy = false);
    ref.invalidate(healthConnectStatusProvider);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final status = ref.watch(healthConnectStatusProvider).value;
    final states = {
      for (final state
          in ref.watch(healthSyncStatesProvider).value ??
              const <HealthSyncState>[])
        state.metric: state,
    };
    final summaries = {
      for (final summary
          in ref.watch(healthSummariesProvider).value ??
              const <HealthKindSummary>[])
        summary.kind: summary,
    };
    String yesNo(bool? value) => switch (value) {
      true => l10n.healthYes,
      false => l10n.healthNo,
      null => l10n.healthUnknown,
    };
    String time(DateTime? at) =>
        at == null ? l10n.healthNever : formatSyncTime(context, at);

    Widget row(String label, String value, {String? key}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 3, child: Text(label)),
          Expanded(
            flex: 2,
            child: Text(
              value,
              key: key == null ? null : ValueKey(key),
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );

    Widget section(String title, List<Widget> children) => Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(title, style: theme.textTheme.titleMedium),
            ),
            const SizedBox(height: 8),
            ...children,
          ],
        ),
      ),
    );

    final access = status?.access;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.healthDiagnosticsTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            Text(l10n.healthDiagnosticsIntro),
            const SizedBox(height: 12),
            section(l10n.healthDiagnosticsStatus, [
              row(
                l10n.healthDiagnosticsAvailability,
                switch (status?.availability) {
                  HealthConnectAvailability.available =>
                    l10n.healthDiagnosticsAvailable,
                  HealthConnectAvailability.notInstalled =>
                    l10n.healthNotInstalled,
                  HealthConnectAvailability.updateRequired =>
                    l10n.healthUpdateRequired,
                  null => l10n.healthUnknown,
                },
                key: 'diagnostics-availability',
              ),
              row(
                l10n.healthDiagnosticsBackground,
                yesNo(status?.features?.backgroundRead),
              ),
              row(
                l10n.healthDiagnosticsHistory,
                yesNo(status?.features?.historyRead),
              ),
              row(
                l10n.healthDiagnosticsHistoryGranted,
                yesNo(access?.historyGranted),
              ),
              row(
                l10n.healthDiagnosticsConsent,
                access?.consentStatus.name ?? l10n.healthUnknown,
              ),
            ]),
            for (final metric in HealthMetric.values)
              section(healthMetricLabel(l10n, metric), [
                row(
                  l10n.healthDiagnosticsPermission,
                  yesNo(access?.permitted(metric)),
                ),
                row(
                  l10n.healthDiagnosticsConsentScope,
                  yesNo(access?.consented(metric)),
                ),
                ..._stateRows(
                  l10n,
                  row,
                  yesNo,
                  time,
                  metric,
                  states[metric.channelType],
                  summaries[metric.recordKind],
                ),
              ]),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              key: const ValueKey('health-read-again'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
              onPressed: _busy || !(status?.isConnected ?? false)
                  ? null
                  : _readAgain,
              icon: const Icon(Icons.restart_alt),
              label: Text(l10n.healthReadAgain),
            ),
            const SizedBox(height: 4),
            Text(l10n.healthReadAgainHint, style: theme.textTheme.bodySmall),
          ],
        ),
      ),
    );
  }

  List<Widget> _stateRows(
    AppLocalizations l10n,
    Widget Function(String, String, {String? key}) row,
    String Function(bool?) yesNo,
    String Function(DateTime?) time,
    HealthMetric metric,
    HealthSyncState? state,
    HealthKindSummary? summary,
  ) => [
    row(
      l10n.healthDiagnosticsToken,
      yesNo(state?.hasChangesToken ?? false),
      key: 'diagnostics-token-${metric.channelType}',
    ),
    row(l10n.healthDiagnosticsLastAttempt, time(state?.lastAttemptAt)),
    row(l10n.healthDiagnosticsLastSuccess, time(state?.lastSuccessAt)),
    row(
      l10n.healthDiagnosticsLastError,
      state?.lastErrorCode ?? l10n.healthDiagnosticsNoError,
    ),
    row(l10n.healthDiagnosticsStored, '${summary?.stored ?? 0}'),
    row(l10n.healthDiagnosticsWaiting, '${summary?.waiting ?? 0}'),
    row(l10n.healthDiagnosticsRejected, '${summary?.rejected ?? 0}'),
    row(l10n.healthDiagnosticsSkipped, '${state?.skippedCount ?? 0}'),
  ];
}
