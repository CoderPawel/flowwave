/// Every location in the app.
abstract final class Routes {
  static const String splash = '/splash';

  static const String welcome = '/welcome';
  static const String privacyIntro = '/welcome/privacy';
  static const String consents = '/welcome/consents';
  static const String onboarding = '/welcome/onboarding';
  static const String welcomeLogin = '/welcome/login';
  static const String welcomeRegister = '/welcome/register';

  static const String today = '/today';
  static const String checkIn = '/check-in';
  static const String newCheckIn = '/check-in/new';
  static const String editCheckInPattern = '/check-in/:id/edit';
  static String editCheckIn(String id) =>
      '/check-in/${Uri.encodeComponent(id)}/edit';
  static const String newSleep = '/events/sleep/new';
  static const String editLifeEventPattern = '/events/:id/edit';
  static String editLifeEvent(String id) =>
      '/events/${Uri.encodeComponent(id)}/edit';
  static const String timeline = '/timeline';
  static const String insights = '/insights';

  static const String settings = '/settings';
  static const String dataPrivacy = '/settings/data-privacy';
  static const String healthConnect = '/settings/health-connect';
  static const String healthConnectDiagnostics =
      '/settings/health-connect/diagnostics';
  static const String healthConnectRationale = '/health-connect/rationale';
  static const String deviceUsage = '/settings/device-usage';
  static const String settingsLogin = '/settings/login';
  static const String settingsRegister = '/settings/register';
}
