import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../core/time/zone_rules.dart';
import '../../../core/time/zoned_timestamp.dart';
import '../domain/life_event.dart';

String lifeEventTypeLabel(AppLocalizations l10n, LifeEventType type) =>
    switch (type) {
      LifeEventType.meal => l10n.lifeEventTypeMeal,
      LifeEventType.caffeine => l10n.lifeEventTypeCaffeine,
      LifeEventType.exercise => l10n.lifeEventTypeExercise,
      LifeEventType.rest => l10n.lifeEventTypeRest,
      LifeEventType.focus => l10n.lifeEventTypeFocus,
      LifeEventType.sleep => l10n.lifeEventTypeSleep,
    };

IconData lifeEventIcon(LifeEventType type) => switch (type) {
  LifeEventType.meal => Icons.restaurant,
  LifeEventType.caffeine => Icons.local_cafe_outlined,
  LifeEventType.exercise => Icons.directions_run,
  LifeEventType.rest => Icons.self_improvement,
  LifeEventType.focus => Icons.center_focus_strong_outlined,
  LifeEventType.sleep => Icons.bedtime_outlined,
};

/// The name of an event, such as "Light meal" or "Walk". Stored values are
/// shown with the prompt's words: `small` meals as light, `hard` exercise as
/// intense (decision 0017).
String lifeEventTitle(
  AppLocalizations l10n,
  LifeEventType type,
  String? choice,
) => switch ((type, choice)) {
  (LifeEventType.meal, 'small') => l10n.lifeEventMealSmall,
  (LifeEventType.meal, 'medium') => l10n.lifeEventMealMedium,
  (LifeEventType.meal, 'large') => l10n.lifeEventMealLarge,
  (LifeEventType.caffeine, 'coffee') => l10n.lifeEventCoffee,
  (LifeEventType.caffeine, 'tea') => l10n.lifeEventTea,
  (LifeEventType.caffeine, 'energy_drink') => l10n.lifeEventEnergyDrink,
  (LifeEventType.caffeine, 'other') => l10n.lifeEventOtherCaffeine,
  (LifeEventType.exercise, 'light') => l10n.lifeEventExerciseLight,
  (LifeEventType.exercise, 'moderate') => l10n.lifeEventExerciseModerate,
  (LifeEventType.exercise, 'hard') => l10n.lifeEventExerciseHard,
  (LifeEventType.rest, 'short_break') => l10n.lifeEventShortBreak,
  (LifeEventType.rest, 'walk') => l10n.lifeEventWalk,
  (LifeEventType.rest, 'nap') => l10n.lifeEventNap,
  (LifeEventType.rest, 'screen_free') => l10n.lifeEventScreenFree,
  _ => lifeEventTypeLabel(l10n, type),
};

String caffeineAmountLabel(AppLocalizations l10n, String? amount) =>
    switch (amount) {
      'small' => l10n.lifeEventAmountSmall,
      'medium' => l10n.lifeEventAmountMedium,
      'large' => l10n.lifeEventAmountLarge,
      _ => l10n.lifeEventAmountNotGiven,
    };

String formatMinutes(AppLocalizations l10n, Duration duration) =>
    l10n.lifeEventMinutes((duration.inSeconds / 60).round());

/// A recent choice, such as "Walk · 20 min" or "Coffee · Large".
String quickChoiceLabel(AppLocalizations l10n, QuickChoice choice) => [
  lifeEventTitle(l10n, choice.type, choice.choice),
  if (choice.amount != null) caffeineAmountLabel(l10n, choice.amount),
  if (choice.duration != null) formatMinutes(l10n, choice.duration!),
].join(' · ');

String _locale(BuildContext context) =>
    Localizations.localeOf(context).toLanguageTag();

/// The wall-clock time where the event happened (rule 9), not where the
/// phone is now.
String formatEventTime(BuildContext context, ZonedTimestamp at) =>
    DateFormat.Hm(_locale(context)).format(wallClockOf(at));

String formatEventDate(BuildContext context, ZonedTimestamp at) =>
    DateFormat.yMMMd(_locale(context)).format(wallClockOf(at));

/// When the event happened and how long it took, such as "08:40–09:00 ·
/// 20 min".
String formatEventWhen(BuildContext context, LifeEventDetails details) {
  final l10n = AppLocalizations.of(context);
  final start = formatEventTime(context, details.startAt);
  if (details.type.isInstant) return start;
  final end = details.endAt;
  if (end == null) return '$start – ${l10n.lifeEventRunning}';
  return '$start–${formatEventTime(context, end)} · '
      '${formatMinutes(l10n, details.duration!)}';
}
