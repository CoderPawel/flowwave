import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../core/time/zoned_timestamp.dart';
import '../domain/check_in.dart';
import '../domain/check_in_rules.dart';

/// The name and the anchors of the lowest and highest value of a scale.
/// Anchors describe the user's own feeling, not an assessment (rules 1, 2).
({String name, String low, String high}) scaleLabels(
  AppLocalizations l10n,
  CheckInScale scale,
) => switch (scale) {
  CheckInScale.energy => (
    name: l10n.checkInEnergy,
    low: l10n.checkInEnergyLow,
    high: l10n.checkInEnergyHigh,
  ),
  CheckInScale.focus => (
    name: l10n.checkInFocus,
    low: l10n.checkInFocusLow,
    high: l10n.checkInFocusHigh,
  ),
  CheckInScale.overload => (
    name: l10n.checkInOverload,
    low: l10n.checkInOverloadLow,
    high: l10n.checkInOverloadHigh,
  ),
  CheckInScale.mood => (
    name: l10n.checkInMood,
    low: l10n.checkInMoodLow,
    high: l10n.checkInMoodHigh,
  ),
  CheckInScale.sleepiness => (
    name: l10n.checkInSleepiness,
    low: l10n.checkInSleepinessLow,
    high: l10n.checkInSleepinessHigh,
  ),
  CheckInScale.stress => (
    name: l10n.checkInStress,
    low: l10n.checkInStressLow,
    high: l10n.checkInStressHigh,
  ),
};

/// Screen reader label of one scale button, such as "Energia: 7 z 10".
String scaleValueLabel(AppLocalizations l10n, CheckInScale scale, int value) {
  final labels = scaleLabels(l10n, scale);
  if (value == scale.min) {
    return l10n.checkInScaleValueAnchor(
      labels.name,
      value,
      scale.max,
      labels.low,
    );
  }
  if (value == scale.max) {
    return l10n.checkInScaleValueAnchor(
      labels.name,
      value,
      scale.max,
      labels.high,
    );
  }
  return l10n.checkInScaleValue(labels.name, value, scale.max);
}

/// The wall-clock time where the moment happened (rule 9), not where the
/// phone is now.
DateTime _wallClock(DateTime instant, int utcOffsetMinutes) =>
    instant.toUtc().add(Duration(minutes: utcOffsetMinutes));

String _locale(BuildContext context) =>
    Localizations.localeOf(context).toLanguageTag();

String formatCheckInTime(BuildContext context, ZonedTimestamp at) =>
    DateFormat.Hm(_locale(context))
        .format(_wallClock(at.instant, at.utcOffsetMinutes));

String formatCheckInDateTime(BuildContext context, ZonedTimestamp at) =>
    DateFormat.MMMd(_locale(context))
        .add_Hm()
        .format(_wallClock(at.instant, at.utcOffsetMinutes));

/// When editing ends, in the zone of the check-in.
String formatEditableUntil(BuildContext context, CheckIn checkIn) =>
    DateFormat.Hm(_locale(context)).format(
      _wallClock(checkIn.editableUntil, checkIn.recordedAt.utcOffsetMinutes),
    );
