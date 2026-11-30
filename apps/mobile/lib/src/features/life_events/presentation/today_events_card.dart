import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../app/providers.dart';
import '../../../app/routes.dart';
import '../domain/life_event.dart';
import 'life_event_labels.dart';

/// Today's lifestyle events, newest first; tapping one opens the editor.
class TodayEventsCard extends ConsumerWidget {
  const TodayEventsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final events = ref.watch(todayLifeEventsProvider).value ?? const [];
    final signedIn = ref.watch(isSignedInProvider);
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Semantics(
                header: true,
                child: Text(
                  l10n.todayEventsTitle,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ),
            if (events.isEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Text(l10n.todayEventsEmpty),
              )
            else
              for (final event in events)
                _EventTile(event: event, showSync: signedIn),
          ],
        ),
      ),
    );
  }
}

class _EventTile extends StatelessWidget {
  const _EventTile({required this.event, required this.showSync});

  final LifeEvent event;
  final bool showSync;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final details = event.details;
    final lines = [
      [
        formatEventWhen(context, details),
        if (details.amount != null) caffeineAmountLabel(l10n, details.amount),
      ].join(' · '),
      if (details.note != null) details.note!,
      if (showSync)
        event.isSynced ? l10n.checkInUploaded : l10n.checkInWaitingForUpload,
    ];
    return ListTile(
      key: ValueKey('life-event-${event.id}'),
      minTileHeight: 56,
      leading: Icon(lifeEventIcon(event.type)),
      title: Text(lifeEventTitle(l10n, event.type, details.choice)),
      subtitle: Text(lines.join('\n')),
      isThreeLine: lines.length > 2,
      trailing: const Icon(Icons.chevron_right),
      onTap: () => context.push(Routes.editLifeEvent(event.id)),
    );
  }
}
