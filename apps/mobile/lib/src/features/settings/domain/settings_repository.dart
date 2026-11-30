import 'app_settings.dart';

abstract interface class SettingsRepository {
  Stream<AppSettings> watch();

  Future<AppSettings> load();

  Future<void> setTheme(ThemePreference theme);

  Future<void> setLanguage(LanguagePreference language);

  Future<void> completeOnboarding(DateTime at);

  /// Stores whether reminders are on and their times (normalized with
  /// `normalizeReminderTimes`).
  Future<void> setReminders({required bool enabled, required List<int> times});
}
