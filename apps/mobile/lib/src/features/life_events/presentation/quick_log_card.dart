import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../app/failure_messages.dart';
import '../../../app/providers.dart';
import '../../../app/routes.dart';
import '../../../core/errors/error_mapper.dart';
import '../domain/life_event.dart';
import '../domain/life_event_rules.dart';
import 'life_event_labels.dart';

/// The quick-log card on Today (decision 0017): recent choices first, then
/// one button per type. A type opens its choices and a choice saves at once
/// with the time set to now, so common events take two taps. Sleep opens
/// the editor with last night prefilled, so saving is the second tap. The
/// focus button starts and stops a session.
class TodayQuickLogCard extends ConsumerWidget {
  const TodayQuickLogCard({super.key});

  static const _sheetTypes = [
    LifeEventType.meal,
    LifeEventType.caffeine,
    LifeEventType.exercise,
    LifeEventType.rest,
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final recent = ref.watch(recentChoicesProvider).value ?? const [];
    final running = ref.watch(runningFocusProvider).value;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(
                l10n.quickLogTitle,
                style: theme.textTheme.titleMedium,
              ),
            ),
            const SizedBox(height: 4),
            Text(l10n.quickLogHint, style: theme.textTheme.bodySmall),
            if (recent.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(l10n.quickLogRecent, style: theme.textTheme.labelLarge),
              const SizedBox(height: 4),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final (index, choice) in recent.indexed)
                    Semantics(
                      label: l10n.quickLogAgain(quickChoiceLabel(l10n, choice)),
                      container: true,
                      button: true,
                      excludeSemantics: true,
                      child: ActionChip(
                        key: ValueKey('recent-choice-$index'),
                        avatar: Icon(lifeEventIcon(choice.type), size: 18),
                        label: Text(quickChoiceLabel(l10n, choice)),
                        materialTapTargetSize: MaterialTapTargetSize.padded,
                        onPressed: () => logQuickChoice(context, ref, choice),
                      ),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 12),
            LayoutBuilder(
              builder: (context, constraints) {
                final width = (constraints.maxWidth - 8) / 2;
                return Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final type in _sheetTypes)
                      SizedBox(
                        width: width,
                        child: OutlinedButton.icon(
                          key: ValueKey('quick-log-${type.name}'),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size.fromHeight(56),
                          ),
                          onPressed: () => _chooseAndLog(context, ref, type),
                          icon: Icon(lifeEventIcon(type)),
                          label: Text(lifeEventTypeLabel(l10n, type)),
                        ),
                      ),
                    SizedBox(
                      width: width,
                      child: OutlinedButton.icon(
                        key: const ValueKey('quick-log-sleep'),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(56),
                        ),
                        onPressed: () {
                          ScaffoldMessenger.of(context).hideCurrentSnackBar();
                          unawaited(context.push(Routes.newSleep));
                        },
                        icon: Icon(lifeEventIcon(LifeEventType.sleep)),
                        label: Text(
                          lifeEventTypeLabel(l10n, LifeEventType.sleep),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 8),
            _FocusButton(running: running),
          ],
        ),
      ),
    );
  }

  Future<void> _chooseAndLog(
    BuildContext context,
    WidgetRef ref,
    LifeEventType type,
  ) async {
    // The last confirmation would cover the bottom of the sheet.
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    final choice = await showModalBottomSheet<QuickChoice>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => _ChoiceSheet(type: type),
    );
    if (choice == null || !context.mounted) return;
    await logQuickChoice(context, ref, choice);
  }
}

/// Saves [choice] now and confirms it with Undo.
Future<void> logQuickChoice(
  BuildContext context,
  WidgetRef ref,
  QuickChoice choice,
) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final keepMessage = MediaQuery.accessibleNavigationOf(context);
  final repository = ref.read(lifeEventRepositoryProvider);
  try {
    final event = await repository.log(choice);
    unawaited(HapticFeedback.mediumImpact());
    final title = lifeEventTitle(l10n, event.type, event.details.choice);
    final duration = event.details.duration;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            l10n.lifeEventLogged(
              duration == null
                  ? title
                  : '$title · ${formatMinutes(l10n, duration)}',
            ),
          ),
          persist: keepMessage,
          duration: const Duration(seconds: 6),
          action: SnackBarAction(
            label: l10n.lifeEventUndo,
            onPressed: () => unawaited(
              _undo(messenger, l10n, () => repository.delete(event.id)),
            ),
          ),
        ),
      );
  } catch (error) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(failureMessage(l10n, mapError(error)))),
      );
  }
}

Future<void> _undo(
  ScaffoldMessengerState messenger,
  AppLocalizations l10n,
  Future<Object?> Function() action,
) async {
  try {
    await action();
  } catch (error) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(failureMessage(l10n, mapError(error)))),
      );
  }
}

class _FocusButton extends ConsumerWidget {
  const _FocusButton({required this.running});

  final LifeEvent? running;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final session = running;
    final style = FilledButton.styleFrom(
      minimumSize: const Size.fromHeight(56),
    );
    if (session == null) {
      return FilledButton.tonalIcon(
        key: const ValueKey('focus-toggle'),
        style: style,
        onPressed: () => _start(context, ref),
        icon: Icon(lifeEventIcon(LifeEventType.focus)),
        label: Text(l10n.focusStart),
      );
    }
    final since = l10n.focusRunningSince(
      formatEventTime(context, session.details.startAt),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          liveRegion: true,
          child: Row(
            children: [
              const Icon(Icons.timelapse, size: 20),
              const SizedBox(width: 8),
              Expanded(child: Text(since)),
            ],
          ),
        ),
        const SizedBox(height: 8),
        FilledButton.icon(
          key: const ValueKey('focus-toggle'),
          style: style,
          onPressed: () => _stop(context, ref, session.id),
          icon: const Icon(Icons.stop_circle_outlined),
          label: Text(l10n.focusStop),
        ),
      ],
    );
  }

  Future<void> _start(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(lifeEventRepositoryProvider).startFocus();
      unawaited(HapticFeedback.mediumImpact());
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.focusStarted)));
    } catch (error) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(failureMessage(l10n, mapError(error)))),
        );
    }
  }

  Future<void> _stop(BuildContext context, WidgetRef ref, String id) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    try {
      final stopped = await ref.read(lifeEventRepositoryProvider).stopFocus(id);
      unawaited(HapticFeedback.mediumImpact());
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              l10n.focusStopped(formatMinutes(l10n, stopped.details.duration!)),
            ),
            action: SnackBarAction(
              label: l10n.checkInEdit,
              onPressed: () => router.push(Routes.editLifeEvent(id)),
            ),
          ),
        );
    } catch (error) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(failureMessage(l10n, mapError(error)))),
        );
    }
  }
}

/// The choices of one type. Tapping a choice closes the sheet with it; for
/// caffeine an amount can be picked first, but does not have to be.
class _ChoiceSheet extends StatefulWidget {
  const _ChoiceSheet({required this.type});

  final LifeEventType type;

  @override
  State<_ChoiceSheet> createState() => _ChoiceSheetState();
}

class _ChoiceSheetState extends State<_ChoiceSheet> {
  String? _amount;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final type = widget.type;
    final title = switch (type) {
      LifeEventType.meal => l10n.lifeEventSheetMeal,
      LifeEventType.caffeine => l10n.lifeEventSheetCaffeine,
      LifeEventType.exercise => l10n.lifeEventSheetExercise,
      _ => l10n.lifeEventSheetRest,
    };
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Semantics(
              header: true,
              child: Text(title, style: theme.textTheme.titleLarge),
            ),
            if (type.hasDuration) ...[
              const SizedBox(height: 4),
              Text(
                l10n.lifeEventSheetDurationHint,
                style: theme.textTheme.bodySmall,
              ),
            ],
            if (type == LifeEventType.caffeine) ...[
              const SizedBox(height: 12),
              Text(l10n.lifeEventAmount, style: theme.textTheme.labelLarge),
              Wrap(
                spacing: 8,
                children: [
                  for (final amount in caffeineAmounts)
                    ChoiceChip(
                      key: ValueKey('quick-amount-$amount'),
                      label: Text(caffeineAmountLabel(l10n, amount)),
                      selected: _amount == amount,
                      materialTapTargetSize: MaterialTapTargetSize.padded,
                      onSelected: (selected) =>
                          setState(() => _amount = selected ? amount : null),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 8),
            for (final choice in lifeEventChoices[type]!)
              ListTile(
                key: ValueKey('quick-choice-${type.name}-$choice'),
                minTileHeight: 56,
                leading: Icon(lifeEventIcon(type)),
                title: Text(lifeEventTitle(l10n, type, choice)),
                onTap: () => Navigator.of(
                  context,
                ).pop(QuickChoice(type: type, choice: choice, amount: _amount)),
              ),
          ],
        ),
      ),
    );
  }
}
