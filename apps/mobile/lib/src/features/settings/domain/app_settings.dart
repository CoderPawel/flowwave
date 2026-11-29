import 'package:freezed_annotation/freezed_annotation.dart';

part 'app_settings.freezed.dart';

enum ThemePreference { system, light, dark }

/// `system` follows the phone's language when it is Polish or English.
enum LanguagePreference { system, en, pl }

const int maxReminderTimes = 4;
const int minutesPerDay = 24 * 60;

/// Sorted, without duplicates; throws [ArgumentError] for more than
/// [maxReminderTimes] times or a minute outside the day.
List<int> normalizeReminderTimes(Iterable<int> times) {
  final unique = times.toSet().toList()..sort();
  if (unique.length > maxReminderTimes) {
    throw ArgumentError.value(times, 'times', 'At most $maxReminderTimes.');
  }
  if (unique.any((t) => t < 0 || t >= minutesPerDay)) {
    throw ArgumentError.value(times, 'times', 'Minutes of a day expected.');
  }
  return List.unmodifiable(unique);
}

/// Preferences and first-start progress stored on the phone.
@freezed
abstract class AppSettings with _$AppSettings {
  const AppSettings._();

  const factory AppSettings({
    @Default(ThemePreference.system) ThemePreference theme,
    @Default(LanguagePreference.system) LanguagePreference language,
    DateTime? onboardingCompletedAt,

    /// Check-in reminders (decision 0016); they also need the notifications
    /// consent and the Android permission.
    @Default(false) bool remindersEnabled,

    /// Local reminder times as minutes after midnight, sorted, at most
    /// [maxReminderTimes].
    @Default(<int>[]) List<int> reminderTimes,
  }) = _AppSettings;

  bool get onboardingCompleted => onboardingCompletedAt != null;
}
