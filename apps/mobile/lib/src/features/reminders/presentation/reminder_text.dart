import 'package:flutter/widgets.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../app/theme.dart';
import '../../settings/domain/app_settings.dart';
import '../domain/reminder_notifications.dart';

/// Reminders are scheduled without a widget tree, so the text is looked up
/// for the language the app shows.
ReminderText reminderTextFor(LanguagePreference language) {
  final locale =
      localeFor(language) ??
      basicLocaleListResolution(
        WidgetsBinding.instance.platformDispatcher.locales,
        AppLocalizations.supportedLocales,
      );
  final l10n = lookupAppLocalizations(locale);
  return ReminderText(
    title: l10n.reminderNotificationTitle,
    body: l10n.reminderNotificationBody,
    channelName: l10n.reminderChannelName,
    channelDescription: l10n.reminderChannelDescription,
  );
}
