import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../app/failure_messages.dart';
import '../../../app/providers.dart';
import '../../../core/errors/error_mapper.dart';
import '../../consent/domain/consent_catalog.dart';
import '../../health_connect/presentation/health_connect_labels.dart';
import '../domain/device_usage_service.dart';

/// Phone usage (decision 0019): what is measured and never collected,
/// allowing it with Android's usage access settings, the missing-permission
/// state, the last measurement, "Update now" and stopping.
class DeviceUsageScreen extends ConsumerStatefulWidget {
  const DeviceUsageScreen({super.key});

  @override
  ConsumerState<DeviceUsageScreen> createState() => _DeviceUsageScreenState();
}

class _DeviceUsageScreenState extends ConsumerState<DeviceUsageScreen> {
  late final AppLifecycleListener _lifecycle;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    // The user comes back from Android's usage access settings.
    _lifecycle = AppLifecycleListener(onResume: _refreshAccess);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _refreshAccess() async {
    ref.invalidate(deviceUsageAccessProvider);
    final access = await ref.read(deviceUsageAccessProvider.future);
    if (access.consented && access.hasUsageAccess) {
      unawaited(ref.read(deviceUsageServiceProvider).collectNow());
    }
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
    } catch (error) {
      if (mounted) _show(failureMessage(l10n, mapError(error)));
    } finally {
      if (mounted) {
        setState(() => _busy = false);
        ref.invalidate(deviceUsageAccessProvider);
      }
    }
  }

  Future<String?> _openSettings(AppLocalizations l10n) async =>
      await ref.read(deviceUsageServiceProvider).openSettings()
      ? null
      : l10n.deviceUsageSettingsMissing;

  Future<void> _stop() async {
    final l10n = AppLocalizations.of(context);
    final deleteData = await showDeviceUsageStopDialog(context);
    if (deleteData == null || !mounted) return;
    await _run(() async {
      await ref
          .read(deviceUsageServiceProvider)
          .withdraw(deleteData: deleteData);
      return deleteData
          ? l10n.deviceUsageStoppedDeleted
          : l10n.deviceUsageStopped;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final access = ref.watch(deviceUsageAccessProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.deviceUsageTitle)),
      body: SafeArea(
        child: switch (access) {
          AsyncData(:final value) => _content(context, l10n, value),
          AsyncError(:final error) => Padding(
            padding: const EdgeInsets.all(24),
            child: Text(failureMessage(l10n, mapError(error))),
          ),
          _ => const Center(child: CircularProgressIndicator()),
        },
      ),
    );
  }

  Widget _content(
    BuildContext context,
    AppLocalizations l10n,
    DeviceUsageAccess access,
  ) {
    final theme = Theme.of(context);
    final status = _StatusCard(
      access: access,
      busy: _busy,
      onAllow: () => _run(() async {
        final opened = await ref.read(deviceUsageServiceProvider).allow();
        return opened ? null : l10n.deviceUsageSettingsMissing;
      }),
      onOpenSettings: () => _run(() => _openSettings(l10n)),
      onUpdate: () => _run(() async {
        final report = await ref.read(deviceUsageServiceProvider).collectNow();
        return report.outcome == DeviceUsageCollectOutcome.failed
            ? l10n.deviceUsageUpdateFailed
            : l10n.deviceUsageUpdated;
      }),
      onStop: _stop,
    );
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        Text(l10n.deviceUsageIntro, style: theme.textTheme.bodyMedium),
        const SizedBox(height: 16),
        // Before allowing, the explanation comes first; afterwards the status.
        if (access.consented) ...[status, const SizedBox(height: 16)],
        const _Explanation(),
        if (!access.consented) ...[const SizedBox(height: 16), status],
        const SizedBox(height: 16),
        Text(l10n.deviceUsageNotMedical, style: theme.textTheme.bodySmall),
      ],
    );
  }
}

class _StatusCard extends ConsumerWidget {
  const _StatusCard({
    required this.access,
    required this.busy,
    required this.onAllow,
    required this.onOpenSettings,
    required this.onUpdate,
    required this.onStop,
  });

  final DeviceUsageAccess access;
  final bool busy;
  final VoidCallback onAllow;
  final VoidCallback onOpenSettings;
  final VoidCallback onUpdate;
  final VoidCallback onStop;

  Widget _button(
    String key,
    String label,
    IconData icon,
    VoidCallback onPressed, {
    bool primary = false,
  }) {
    final child = Text(label);
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: primary
          ? FilledButton.icon(
              key: ValueKey(key),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
              onPressed: busy ? null : onPressed,
              icon: Icon(icon),
              label: child,
            )
          : OutlinedButton.icon(
              key: ValueKey(key),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
              onPressed: busy ? null : onPressed,
              icon: Icon(icon),
              label: child,
            ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final state = ref.watch(deviceUsageStateProvider).value;
    final summary = ref.watch(deviceUsageSummaryProvider).value;
    final String title;
    final List<Widget> body;
    if (!access.consented) {
      title = l10n.deviceUsageStatusOff;
      body = [
        if (access.consentStatus == ConsentStatus.outdated) ...[
          const SizedBox(height: 8),
          Text(l10n.deviceUsageConsentOutdated),
        ],
        _button(
          'device-usage-allow',
          l10n.deviceUsageAllow,
          Icons.open_in_new,
          onAllow,
          primary: true,
        ),
      ];
    } else if (!access.hasUsageAccess) {
      title = l10n.deviceUsageStatusNoAccess;
      body = [
        const SizedBox(height: 8),
        Text(l10n.deviceUsageNoAccessBody),
        _button(
          'device-usage-open-settings',
          l10n.deviceUsageOpenSettings,
          Icons.open_in_new,
          onOpenSettings,
          primary: true,
        ),
        _button('device-usage-stop', l10n.deviceUsageStop, Icons.stop, onStop),
      ];
    } else {
      title = l10n.deviceUsageStatusOn;
      final lastSuccess = state?.lastSuccessAt;
      body = [
        const SizedBox(height: 4),
        Text(
          lastSuccess == null
              ? l10n.deviceUsageLastRunNever
              : l10n.deviceUsageLastRun(formatSyncTime(context, lastSuccess)),
          key: const ValueKey('device-usage-last-run'),
        ),
        if (summary != null &&
            summary.measuredBuckets + summary.missingBuckets > 0)
          Text(
            l10n.deviceUsageSummary(
              summary.measuredBuckets,
              summary.missingBuckets,
            ),
            key: const ValueKey('device-usage-summary'),
          ),
        if (state?.lastErrorCode != null) ...[
          const SizedBox(height: 8),
          Text(l10n.deviceUsageLastError),
        ],
        _button(
          'device-usage-update',
          l10n.deviceUsageUpdateNow,
          Icons.sync,
          onUpdate,
          primary: true,
        ),
        _button('device-usage-stop', l10n.deviceUsageStop, Icons.stop, onStop),
        _button(
          'device-usage-remove-access',
          l10n.deviceUsageRemoveAccess,
          Icons.open_in_new,
          onOpenSettings,
        ),
      ];
    }
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(
                title,
                key: const ValueKey('device-usage-status'),
                style: theme.textTheme.titleMedium,
              ),
            ),
            ...body,
          ],
        ),
      ),
    );
  }
}

class _Explanation extends StatelessWidget {
  const _Explanation();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    Widget header(String text) => Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 4),
      child: Semantics(
        header: true,
        child: Text(text, style: theme.textTheme.titleMedium),
      ),
    );
    Widget item(IconData icon, String text) => ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon),
      title: Text(text),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        header(l10n.deviceUsageMeasuredTitle),
        item(Icons.smartphone, l10n.deviceUsageMeasuredScreen),
        item(Icons.lock_open, l10n.deviceUsageMeasuredUnlocks),
        item(Icons.swap_horiz, l10n.deviceUsageMeasuredSwitches),
        item(Icons.category_outlined, l10n.deviceUsageMeasuredCategories),
        header(l10n.deviceUsageNeverTitle),
        item(Icons.block, l10n.deviceUsageNeverBody),
        header(l10n.deviceUsageHowTitle),
        Text(l10n.deviceUsageHowBody),
      ],
    );
  }
}

/// Asks before stopping. Returns `null` when cancelled, otherwise whether to
/// delete the measured data too. Also used by the consent switches.
Future<bool?> showDeviceUsageStopDialog(BuildContext context) =>
    showDialog<bool>(
      context: context,
      builder: (context) => const _StopDialog(),
    );

class _StopDialog extends StatefulWidget {
  const _StopDialog();

  @override
  State<_StopDialog> createState() => _StopDialogState();
}

class _StopDialogState extends State<_StopDialog> {
  bool _delete = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.deviceUsageStopTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.deviceUsageStopBody),
          const SizedBox(height: 8),
          CheckboxListTile(
            key: const ValueKey('device-usage-stop-delete'),
            contentPadding: EdgeInsets.zero,
            value: _delete,
            onChanged: (value) => setState(() => _delete = value ?? false),
            title: Text(l10n.deviceUsageStopDelete),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.deviceUsageCancel),
        ),
        FilledButton(
          key: const ValueKey('device-usage-stop-confirm'),
          onPressed: () => Navigator.of(context).pop(_delete),
          child: Text(l10n.deviceUsageStop),
        ),
      ],
    );
  }
}
