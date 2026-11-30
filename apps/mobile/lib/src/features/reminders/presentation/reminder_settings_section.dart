import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../app/failure_messages.dart';
import '../../../app/providers.dart';
import '../../../core/errors/error_mapper.dart';
import '../../consent/domain/consent_catalog.dart';
import '../../consent/domain/consent_status.dart';
import '../../consent/presentation/consent_controller.dart';
import '../../settings/domain/app_settings.dart';
import '../domain/reminder_service.dart';

/// 10:00, the first reminder time when reminders are turned on.
const int defaultReminderMinute = 10 * 60;

/// Turns check-in reminders on and off and edits their times. Turning them
/// on asks for the notifications consent and Android's permission first.
class ReminderSettingsSection extends ConsumerWidget {
  const ReminderSettingsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(settingsProvider).value ?? const AppSettings();
    final log = ref.watch(consentLogProvider).value ?? const [];
    final consentGranted = consentState(
      log,
      ConsentType.notifications,
    ).isGranted;
    final active = settings.remindersEnabled && consentGranted;
    final service = ref.watch(reminderServiceProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SwitchListTile(
          key: const ValueKey('reminders-switch'),
          secondary: const Icon(Icons.notifications_none),
          title: Text(l10n.remindersToggle),
          subtitle: Text(
            settings.remindersEnabled && !consentGranted
                ? l10n.remindersPaused
                : l10n.remindersToggleSubtitle(maxReminderTimes),
          ),
          isThreeLine: true,
          value: active,
          onChanged: (on) => on
              ? _turnOn(context, ref, settings, consentGranted)
              : _save(
                  context,
                  ref,
                  enabled: false,
                  times: settings.reminderTimes,
                ),
        ),
        if (active) ...[
          for (final minute in settings.reminderTimes)
            _ReminderTimeTile(
              minute: minute,
              canRemove: settings.reminderTimes.length > 1,
              onChange: () async {
                final picked = await _pickTime(context, minute);
                if (picked == null || !context.mounted) return;
                await _save(
                  context,
                  ref,
                  enabled: true,
                  times: [
                    for (final t in settings.reminderTimes)
                      if (t != minute) t,
                    picked,
                  ],
                );
              },
              onRemove: () => _save(
                context,
                ref,
                enabled: true,
                times: [
                  for (final t in settings.reminderTimes)
                    if (t != minute) t,
                ],
              ),
            ),
          if (settings.reminderTimes.length < maxReminderTimes)
            ListTile(
              key: const ValueKey('reminder-add'),
              leading: const Icon(Icons.add_alarm),
              title: Text(l10n.reminderAdd),
              onTap: () async {
                final last = settings.reminderTimes.lastOrNull;
                final initial = last == null
                    ? defaultReminderMinute
                    : (last + 3 * 60) % minutesPerDay;
                final picked = await _pickTime(context, initial);
                if (picked == null || !context.mounted) return;
                await _save(
                  context,
                  ref,
                  enabled: true,
                  times: [...settings.reminderTimes, picked],
                );
              },
            ),
        ],
        ValueListenableBuilder<ReminderIssue?>(
          valueListenable: service.issue,
          builder: (context, issue, _) => switch (issue) {
            null => const SizedBox.shrink(),
            ReminderIssue.unavailable => _IssueTile(l10n.remindersUnavailable),
            ReminderIssue.scheduleFailed => _IssueTile(
              l10n.remindersScheduleFailed,
            ),
          },
        ),
      ],
    );
  }

  Future<void> _turnOn(
    BuildContext context,
    WidgetRef ref,
    AppSettings settings,
    bool consentGranted,
  ) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    if (!consentGranted) {
      final accepted = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(l10n.remindersConsentTitle),
          content: Text(l10n.remindersConsentBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.actionCancel),
            ),
            FilledButton(
              key: const ValueKey('reminders-consent-accept'),
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l10n.remindersConsentAccept),
            ),
          ],
        ),
      );
      if (accepted != true || !context.mounted) return;
      try {
        await ref
            .read(consentControllerProvider)
            .setGranted(ConsentType.notifications, granted: true);
      } catch (error) {
        if (!context.mounted) return;
        messenger.showSnackBar(
          SnackBar(content: Text(failureMessage(l10n, mapError(error)))),
        );
        return;
      }
    }
    final allowed = await ref.read(reminderServiceProvider).requestPermission();
    if (!context.mounted) return;
    if (!allowed) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.remindersPermissionDenied)),
      );
      return;
    }
    await _save(
      context,
      ref,
      enabled: true,
      times: settings.reminderTimes.isEmpty
          ? const [defaultReminderMinute]
          : settings.reminderTimes,
    );
  }

  Future<void> _save(
    BuildContext context,
    WidgetRef ref, {
    required bool enabled,
    required List<int> times,
  }) async {
    try {
      await ref
          .read(settingsRepositoryProvider)
          .setReminders(enabled: enabled, times: times);
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            failureMessage(AppLocalizations.of(context), mapError(error)),
          ),
        ),
      );
    }
  }

  Future<int?> _pickTime(BuildContext context, int minute) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: minute ~/ 60, minute: minute % 60),
    );
    return picked == null ? null : picked.hour * 60 + picked.minute;
  }
}

String formatReminderTime(BuildContext context, int minute) =>
    MaterialLocalizations.of(context).formatTimeOfDay(
      TimeOfDay(hour: minute ~/ 60, minute: minute % 60),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );

class _ReminderTimeTile extends StatelessWidget {
  const _ReminderTimeTile({
    required this.minute,
    required this.canRemove,
    required this.onChange,
    required this.onRemove,
  });

  final int minute;
  final bool canRemove;
  final VoidCallback onChange;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final time = formatReminderTime(context, minute);
    return ListTile(
      key: ValueKey('reminder-time-$minute'),
      leading: const Icon(Icons.schedule),
      title: Text(l10n.reminderTime(time)),
      subtitle: Text(l10n.reminderChangeTime),
      onTap: onChange,
      trailing: canRemove
          ? IconButton(
              key: ValueKey('reminder-remove-$minute'),
              icon: const Icon(Icons.delete_outline),
              tooltip: l10n.reminderRemove(time),
              onPressed: onRemove,
            )
          : null,
    );
  }
}

class _IssueTile extends StatelessWidget {
  const _IssueTile(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(
      Icons.error_outline,
      color: Theme.of(context).colorScheme.error,
    ),
    title: Text(text),
  );
}
