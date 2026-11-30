import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../app/providers.dart';
import '../../../app/routes.dart';
import '../domain/check_in.dart';
import 'check_in_labels.dart';

/// The check-in tab: a new check-in and the recent ones.
class CheckInScreen extends ConsumerWidget {
  const CheckInScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final recent = ref.watch(recentCheckInsProvider).value ?? const [];
    final signedIn = ref.watch(isSignedInProvider);
    final now = ref.watch(zonedClockProvider).nowUtc();
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.navCheckIn),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: l10n.openSettings,
            onPressed: () => context.push(Routes.settings),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            StartCheckInButton(label: l10n.checkInNew),
            const SizedBox(height: 24),
            Semantics(
              header: true,
              child: Text(
                l10n.checkInRecent,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            const SizedBox(height: 8),
            if (recent.isEmpty)
              Text(l10n.checkInHistoryEmpty)
            else
              for (final checkIn in recent)
                _CheckInTile(
                  checkIn: checkIn,
                  editable: checkIn.isEditableAt(now),
                  showSync: signedIn,
                ),
          ],
        ),
      ),
    );
  }
}

/// The one-tap entry to the check-in form, 56 dp high.
class StartCheckInButton extends StatelessWidget {
  const StartCheckInButton({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      key: const ValueKey('start-check-in'),
      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
      onPressed: () => context.push(Routes.newCheckIn),
      icon: const Icon(Icons.edit_note),
      label: Text(label),
    );
  }
}

class _CheckInTile extends StatelessWidget {
  const _CheckInTile({
    required this.checkIn,
    required this.editable,
    required this.showSync,
  });

  final CheckIn checkIn;
  final bool editable;
  final bool showSync;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final v = checkIn.values;
    final details = [
      l10n.checkInSummary(v.energy, v.focus, v.overload),
      if (v.mood != null) '${l10n.checkInMood} ${v.mood}',
      if (v.sleepiness != null) '${l10n.checkInSleepiness} ${v.sleepiness}',
      if (v.stress != null) '${l10n.checkInStress} ${v.stress}',
      if (v.note != null) v.note!,
      if (showSync)
        checkIn.isSynced ? l10n.checkInUploaded : l10n.checkInWaitingForUpload,
    ];
    return Card(
      child: ListTile(
        title: Text(formatCheckInDateTime(context, checkIn.recordedAt)),
        subtitle: Text(details.join('\n')),
        isThreeLine: details.length > 1,
        trailing: editable
            ? TextButton(
                onPressed: () => context.push(Routes.editCheckIn(checkIn.id)),
                child: Text(l10n.checkInEdit),
              )
            : null,
      ),
    );
  }
}

/// The check-in card on Today: start a check-in in one tap, see the last
/// one, and edit it while that is still possible.
class TodayCheckInCard extends ConsumerWidget {
  const TodayCheckInCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final recent = ref.watch(recentCheckInsProvider).value ?? const [];
    final latest = recent.isEmpty ? null : recent.first;
    final now = ref.watch(zonedClockProvider).nowUtc();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            StartCheckInButton(label: l10n.checkInStart),
            const SizedBox(height: 12),
            if (latest == null)
              Text(l10n.todayNoCheckIn)
            else ...[
              Text(
                l10n.todayLastCheckIn(
                  formatCheckInDateTime(context, latest.recordedAt),
                ),
              ),
              Text(
                l10n.checkInSummary(
                  latest.values.energy,
                  latest.values.focus,
                  latest.values.overload,
                ),
              ),
              if (latest.isEditableAt(now))
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton.icon(
                    onPressed: () =>
                        context.push(Routes.editCheckIn(latest.id)),
                    icon: const Icon(Icons.edit),
                    label: Text(
                      '${l10n.checkInEdit} · '
                      '${l10n.checkInEditableUntil(formatEditableUntil(context, latest))}',
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
