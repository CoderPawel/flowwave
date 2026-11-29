import 'package:flutter/foundation.dart';

import '../../../core/time/zoned_clock.dart';
import '../../settings/domain/app_settings.dart';
import 'reminder_notifications.dart';

enum ReminderIssue {
  /// Notifications could not be set up on this device.
  unavailable,

  /// The last change could not be applied; it is retried on the next change
  /// or when the app returns to the foreground.
  scheduleFailed,
}

/// Keeps the scheduled reminders equal to the settings: reminders exist only
/// while they are turned on, have times and the notifications consent is
/// granted (rule 6, decision 0016). Withdrawing the consent cancels them.
class ReminderService {
  ReminderService({
    required this._notifications,
    required this._clock,
    required this._textFor,
    required this._payload,
  });

  final ReminderNotifications _notifications;
  final ZonedClock _clock;
  final ReminderText Function(LanguagePreference language) _textFor;
  final String _payload;

  final ValueNotifier<ReminderIssue?> issue = ValueNotifier(null);

  ({AppSettings settings, bool consentGranted})? _inputs;

  /// What is scheduled now; `null` when unknown, so the next apply always
  /// writes, which also removes reminders left from a previous run.
  _ReminderPlan? _applied;
  Future<void> _queue = Future.value();

  Future<void> initialize(void Function(String? payload) onOpen) async {
    try {
      await _notifications.initialize(onOpen);
    } on Object {
      issue.value = ReminderIssue.unavailable;
    }
  }

  Future<String?> launchPayload() async {
    if (issue.value == ReminderIssue.unavailable) return null;
    try {
      return await _notifications.launchPayload();
    } on Object {
      return null;
    }
  }

  Future<bool> requestPermission() async {
    if (issue.value == ReminderIssue.unavailable) return false;
    try {
      return await _notifications.requestPermission();
    } on Object {
      return false;
    }
  }

  Future<void> apply({
    required AppSettings settings,
    required bool consentGranted,
  }) {
    _inputs = (settings: settings, consentGranted: consentGranted);
    return _enqueue();
  }

  /// Applies the last inputs again, for example after the device's time zone
  /// changed.
  Future<void> refresh() => _inputs == null ? Future.value() : _enqueue();

  Future<void> _enqueue() => _queue = _queue.then((_) => _applyLatest());

  Future<void> _applyLatest() async {
    final inputs = _inputs!;
    if (issue.value == ReminderIssue.unavailable) return;
    try {
      final settings = inputs.settings;
      final times = settings.remindersEnabled && inputs.consentGranted
          ? settings.reminderTimes
          : const <int>[];
      final plan = times.isEmpty
          ? const _ReminderPlan.none()
          : _ReminderPlan(
              times: times,
              timeZone: await _clock.timeZone(),
              text: _textFor(settings.language),
            );
      if (plan == _applied) return;
      if (plan.times.isEmpty) {
        await _notifications.cancelAll();
      } else {
        await _notifications.scheduleDaily(
          times: plan.times,
          timeZone: plan.timeZone!,
          text: plan.text!,
          payload: _payload,
        );
      }
      _applied = plan;
      issue.value = null;
    } on Object {
      _applied = null;
      issue.value = ReminderIssue.scheduleFailed;
    }
  }

  void dispose() => issue.dispose();
}

@immutable
class _ReminderPlan {
  const _ReminderPlan({
    required this.times,
    required this.timeZone,
    required this.text,
  });

  const _ReminderPlan.none() : times = const [], timeZone = null, text = null;

  final List<int> times;
  final String? timeZone;
  final ReminderText? text;

  @override
  bool operator ==(Object other) =>
      other is _ReminderPlan &&
      listEquals(other.times, times) &&
      other.timeZone == timeZone &&
      other.text == text;

  @override
  int get hashCode => Object.hash(Object.hashAll(times), timeZone, text);
}
