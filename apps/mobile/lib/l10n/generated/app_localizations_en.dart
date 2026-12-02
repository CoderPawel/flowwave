// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'FlowWave';

  @override
  String get disclaimer =>
      'FlowWave shows personal rhythm estimates based on the data you choose to share. They are not medical assessments or diagnoses.';

  @override
  String get actionContinue => 'Continue';

  @override
  String get actionNext => 'Next';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get actionRetry => 'Try again';

  @override
  String get actionDelete => 'Delete';

  @override
  String get splashLoading => 'Preparing FlowWave…';

  @override
  String get startupFailedTitle => 'FlowWave could not start';

  @override
  String get startupFailedBody =>
      'Something went wrong while opening the data stored on this phone.';

  @override
  String get startupKeyLostTitle => 'Data on this phone cannot be read';

  @override
  String get startupKeyLostBody =>
      'The key that protects FlowWave\'s data on this phone is missing, so the data cannot be decrypted. Anything synced to your account comes back when you sign in again. Anything never synced is lost.';

  @override
  String get startupEncryptionUnavailableBody =>
      'This phone cannot encrypt FlowWave\'s data. FlowWave never stores data unencrypted, so it cannot start.';

  @override
  String get startupResetAction => 'Reset data on this phone';

  @override
  String get startupResetConfirmBody =>
      'This deletes the unreadable data on this phone and starts FlowWave from the beginning.';

  @override
  String get privacyIntroTitle => 'Your data stays yours';

  @override
  String get privacyIntroLead =>
      'FlowWave helps you notice your energy and focus rhythm. Here is how it treats your data.';

  @override
  String get privacyIntroLocal =>
      'Everything is stored encrypted on this phone first. FlowWave works without an account and without internet.';

  @override
  String get privacyIntroConsent =>
      'Nothing is read from other apps or devices unless you switch it on. You can change your mind at any time.';

  @override
  String get privacyIntroNoContent =>
      'FlowWave never collects what you type, read or write: no messages, website addresses, window titles, file names or keystrokes.';

  @override
  String get privacyIntroNotMedical =>
      'FlowWave is not a medical app. Its estimates are not diagnoses and do not replace advice from a professional.';

  @override
  String get privacyIntroAccount =>
      'An account is optional. With one, your data is backed up, and you can delete the account and its data at any time.';

  @override
  String get consentTitle => 'Choose what FlowWave may use';

  @override
  String get consentLead =>
      'Everything is off until you switch it on. Nothing is collected yet: each feature uses its data only once it is available in the app.';

  @override
  String get consentHealthTitle => 'Health data from Health Connect';

  @override
  String get consentHealthBody =>
      'Sleep, steps, heart rate and exercise from Health Connect, to estimate your rhythm. Read only after you also allow each type in Health Connect.';

  @override
  String get consentDeviceUsageTitle => 'Phone usage patterns';

  @override
  String get consentDeviceUsageBody =>
      'Screen time, unlocks, app switches and time per app category in half-hour blocks. Never app names, content, addresses or typed text.';

  @override
  String get consentNotificationsTitle => 'Reminders';

  @override
  String get consentNotificationsBody =>
      'Gentle check-in reminders at times you choose.';

  @override
  String get consentAnalyticsTitle => 'Anonymous usage statistics';

  @override
  String get consentAnalyticsBody =>
      'Helps improve FlowWave. Never includes health values.';

  @override
  String get consentScopesLabel => 'Data types';

  @override
  String get consentScopeSleepDuration => 'Sleep and sleep stages';

  @override
  String get consentScopeSteps => 'Steps';

  @override
  String get consentScopeHeartRate => 'Heart rate';

  @override
  String get consentScopeRestingHeartRate => 'Resting heart rate';

  @override
  String get consentOutdated =>
      'The description changed since you agreed. Switch it on again to agree to the new version.';

  @override
  String get consentChangeLater =>
      'You can change these choices at any time in Settings, under Data and privacy.';

  @override
  String get consentStatusOn => 'On';

  @override
  String get consentStatusOff => 'Off';

  @override
  String get onboardingCheckInTitle => 'Short check-ins';

  @override
  String get onboardingCheckInBody =>
      'Tell FlowWave how your energy and focus feel, in a few taps.';

  @override
  String get onboardingRhythmTitle => 'Your rhythm, explained';

  @override
  String get onboardingRhythmBody =>
      'FlowWave looks for patterns in your check-ins and shows which inputs each estimate is based on.';

  @override
  String get onboardingOfflineTitle => 'Works offline';

  @override
  String get onboardingOfflineBody =>
      'Use FlowWave without an account. Create one if you want a backup and access on other devices.';

  @override
  String onboardingPageLabel(int current, int total) {
    return 'Page $current of $total';
  }

  @override
  String get onboardingCreateAccount => 'Create account';

  @override
  String get onboardingSignIn => 'I already have an account';

  @override
  String get onboardingWithoutAccount => 'Continue without account';

  @override
  String get accountsUnavailable =>
      'Accounts are not available in this version. Your data stays on this phone.';

  @override
  String get loginTitle => 'Sign in';

  @override
  String get registerTitle => 'Create account';

  @override
  String get fieldEmail => 'Email';

  @override
  String get fieldPassword => 'Password';

  @override
  String get fieldPasswordRepeat => 'Repeat password';

  @override
  String get passwordHint =>
      'At least 12 characters. A short sentence works well.';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get validationEmail => 'Enter a valid email address.';

  @override
  String get validationPasswordRequired => 'Enter your password.';

  @override
  String get validationPasswordLength => 'Use 12 to 128 characters.';

  @override
  String get validationPasswordMismatch => 'The passwords do not match.';

  @override
  String get loginAction => 'Sign in';

  @override
  String get registerAction => 'Create account';

  @override
  String get loginToRegister => 'No account yet? Create one';

  @override
  String get registerToLogin => 'Already have an account? Sign in';

  @override
  String registerTimeZoneNote(String zone) {
    return 'Your time zone ($zone) is saved with your account, so times are shown where they happened.';
  }

  @override
  String get registerEmailNote =>
      'Your email is used only to sign in. FlowWave sends no marketing.';

  @override
  String get errorNetwork =>
      'No connection to the FlowWave server. Your data is safe on this phone; try again later.';

  @override
  String get errorNotConfigured =>
      'This version of FlowWave has no server configured.';

  @override
  String get errorNotSignedIn =>
      'You are signed out. Sign in to continue syncing.';

  @override
  String get errorInvalidCredentials => 'Email or password is incorrect.';

  @override
  String get errorSessionEnded => 'Your session ended. Please sign in again.';

  @override
  String get errorWrongPassword => 'The password is incorrect.';

  @override
  String get errorForbidden => 'This action is not allowed.';

  @override
  String get errorConsentRequired => 'This needs your consent first.';

  @override
  String get errorValidation =>
      'Some details are not valid. Check them and try again.';

  @override
  String get errorEmailTaken => 'An account with this email already exists.';

  @override
  String get errorConflict => 'This change conflicts with data on the server.';

  @override
  String get errorNotFound => 'This could not be found.';

  @override
  String get errorRateLimited =>
      'Too many attempts. Wait a moment and try again.';

  @override
  String get errorServer => 'The server had a problem. Try again later.';

  @override
  String get errorStorage => 'Data on this phone could not be saved.';

  @override
  String get errorUnknown => 'Something went wrong. Try again.';

  @override
  String get navToday => 'Today';

  @override
  String get navCheckIn => 'Check-in';

  @override
  String get navTimeline => 'Timeline';

  @override
  String get navInsights => 'Insights';

  @override
  String get openSettings => 'Settings';

  @override
  String get comingLater => 'Coming in a later version';

  @override
  String get todayPlaceholder =>
      'Your day at a glance will appear here: your check-ins and an estimate of your energy and focus rhythm, with the reasons behind it.';

  @override
  String get timelinePlaceholder =>
      'Your check-ins and synced data will appear here in order, at the local time where they happened.';

  @override
  String get insightsPlaceholder =>
      'Patterns in your rhythm will appear here once there is enough data, always with the factors they are based on.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get languageSystem => 'System';

  @override
  String get languageEnglish => 'English';

  @override
  String get languagePolish => 'Polski';

  @override
  String get settingsAccount => 'Account';

  @override
  String get accountSignedIn =>
      'Signed in. Your data syncs when you are online.';

  @override
  String get accountSignedOut =>
      'Not signed in. Your data is stored only on this phone.';

  @override
  String get accountSignIn => 'Sign in';

  @override
  String get accountCreate => 'Create account';

  @override
  String get accountSignOut => 'Sign out';

  @override
  String get accountSignOutAll => 'Sign out on all devices';

  @override
  String get signOutDialogTitle => 'Sign out?';

  @override
  String get signOutDialogBody =>
      'Signing out removes your account data from this phone. Your preferences stay.';

  @override
  String signOutPendingWarning(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes have not been uploaded yet and will be lost.',
      one: '1 change has not been uploaded yet and will be lost.',
    );
    return '$_temp0';
  }

  @override
  String get settingsDataPrivacy => 'Data and privacy';

  @override
  String get settingsDataPrivacySubtitle => 'Consents, sync and deleting data';

  @override
  String get settingsAbout => 'About';

  @override
  String get dataPrivacyTitle => 'Data and privacy';

  @override
  String get dataPrivacyConsents => 'Consents';

  @override
  String get dataPrivacyOnPhone => 'On this phone';

  @override
  String get dataPrivacyOnPhoneBody =>
      'FlowWave\'s data is stored encrypted on this phone and is excluded from cloud backups.';

  @override
  String dataPrivacyConsentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count consent decisions stored',
      one: '1 consent decision stored',
      zero: 'No consent decisions stored',
    );
    return '$_temp0';
  }

  @override
  String get dataPrivacySync => 'Sync';

  @override
  String get syncOff => 'Sync is off. Sign in to back up your data.';

  @override
  String syncPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes are waiting to upload.',
      one: '1 change is waiting to upload.',
      zero: 'Everything is uploaded.',
    );
    return '$_temp0';
  }

  @override
  String syncRejected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count changes were refused or stopped. They are not retried automatically.',
      one: '1 change was refused or stopped. It is not retried automatically.',
    );
    return '$_temp0';
  }

  @override
  String get syncNow => 'Sync now';

  @override
  String get syncDone => 'Sync finished.';

  @override
  String get syncWillRetry =>
      'Could not sync right now. FlowWave will try again later.';

  @override
  String get deleteLocalTitle => 'Delete data on this phone';

  @override
  String get deleteLocalBodySignedIn =>
      'Removes everything FlowWave stored on this phone and signs you out. Your account and its synced data stay on the server.';

  @override
  String get deleteLocalBodySignedOut =>
      'Removes everything FlowWave stored on this phone. This cannot be undone.';

  @override
  String get deleteAccountTitle => 'Delete account';

  @override
  String get deleteAccountBody =>
      'Deletes your account and all its data on the server at once, then removes it from this phone. This cannot be undone.';

  @override
  String get deleteAccountPasswordPrompt => 'Enter your password to confirm.';

  @override
  String get deleteAccountDone => 'Your account was deleted.';

  @override
  String get checkInStart => 'Check in now';

  @override
  String get checkInNew => 'New check-in';

  @override
  String get checkInFormTitle => 'Check-in';

  @override
  String get checkInEditTitle => 'Edit check-in';

  @override
  String get checkInIntro => 'How do you feel right now? Choose three numbers.';

  @override
  String get checkInEnergy => 'Energy';

  @override
  String get checkInEnergyLow => 'drained';

  @override
  String get checkInEnergyHigh => 'full of energy';

  @override
  String get checkInFocus => 'Focus';

  @override
  String get checkInFocusLow => 'scattered';

  @override
  String get checkInFocusHigh => 'fully focused';

  @override
  String get checkInOverload => 'Overload';

  @override
  String get checkInOverloadLow => 'calm';

  @override
  String get checkInOverloadHigh => 'overwhelmed';

  @override
  String get checkInMood => 'Mood';

  @override
  String get checkInMoodLow => 'very low';

  @override
  String get checkInMoodHigh => 'very good';

  @override
  String get checkInSleepiness => 'Sleepiness';

  @override
  String get checkInSleepinessLow => 'wide awake';

  @override
  String get checkInSleepinessHigh => 'very sleepy';

  @override
  String get checkInStress => 'Stress';

  @override
  String get checkInStressLow => 'none';

  @override
  String get checkInStressHigh => 'very high';

  @override
  String checkInScaleValue(String scale, int value, int max) {
    return '$scale: $value of $max';
  }

  @override
  String checkInScaleValueAnchor(
    String scale,
    int value,
    int max,
    String anchor,
  ) {
    return '$scale: $value of $max, $anchor';
  }

  @override
  String get checkInOptionalClearHint =>
      'Tap the selected number again to clear it.';

  @override
  String get checkInMore => 'More (optional)';

  @override
  String get checkInMoreHint => 'Mood, sleepiness, stress and a note';

  @override
  String get checkInNote => 'Note';

  @override
  String get checkInNoteHelper =>
      'Only for you. Please do not enter names or medication.';

  @override
  String checkInNoteCounter(int count, int max) {
    return '$count/$max';
  }

  @override
  String get checkInSave => 'Save';

  @override
  String get checkInSaveHint => 'To save, choose energy, focus and overload.';

  @override
  String get checkInSaved => 'Check-in saved.';

  @override
  String get checkInUpdated => 'Changes saved.';

  @override
  String get checkInUnchanged => 'Nothing changed.';

  @override
  String get checkInEdit => 'Edit';

  @override
  String checkInEditableUntil(String time) {
    return 'You can change it until $time.';
  }

  @override
  String checkInEditingRecent(String time) {
    return 'Your check-in from $time is still open. Saving updates it instead of adding another.';
  }

  @override
  String get checkInWindowClosed =>
      'This check-in can no longer be changed: changes are possible for 15 minutes.';

  @override
  String get checkInNotFound => 'This check-in no longer exists.';

  @override
  String get checkInRecent => 'Recent check-ins';

  @override
  String get checkInHistoryEmpty =>
      'No check-ins yet. The first one takes a few seconds.';

  @override
  String checkInSummary(int energy, int focus, int overload) {
    return 'Energy $energy · Focus $focus · Overload $overload';
  }

  @override
  String get checkInWaitingForUpload => 'Waiting for upload';

  @override
  String get checkInUploaded => 'Uploaded';

  @override
  String todayLastCheckIn(String time) {
    return 'Last check-in: $time';
  }

  @override
  String get todayNoCheckIn => 'No check-in yet today.';

  @override
  String get settingsReminders => 'Check-in reminders';

  @override
  String get remindersToggle => 'Remind me to check in';

  @override
  String remindersToggleSubtitle(int max) {
    return 'Up to $max times a day. Android may show a reminder a few minutes late to save battery.';
  }

  @override
  String get remindersPaused =>
      'Paused: the notifications consent is withdrawn.';

  @override
  String reminderTime(String time) {
    return 'Reminder at $time';
  }

  @override
  String get reminderChangeTime => 'Tap to change the time';

  @override
  String reminderRemove(String time) {
    return 'Remove the reminder at $time';
  }

  @override
  String get reminderAdd => 'Add a reminder time';

  @override
  String get remindersConsentTitle => 'Turn on reminders?';

  @override
  String get remindersConsentBody =>
      'FlowWave will show a notification with fixed text at the times you choose. It never contains your data. You can withdraw this consent in Data and privacy.';

  @override
  String get remindersConsentAccept => 'Allow reminders';

  @override
  String get remindersPermissionDenied =>
      'Notifications for FlowWave are blocked in Android settings.';

  @override
  String get remindersUnavailable =>
      'Reminders are not available on this device.';

  @override
  String get remindersScheduleFailed =>
      'Reminders could not be set. FlowWave will try again.';

  @override
  String get reminderNotificationTitle => 'Time for a check-in';

  @override
  String get reminderNotificationBody =>
      'How are you right now? It takes a few seconds.';

  @override
  String get reminderChannelName => 'Check-in reminders';

  @override
  String get reminderChannelDescription =>
      'Reminders at the times you chose in FlowWave.';

  @override
  String get quickLogTitle => 'Quick log';

  @override
  String get quickLogHint =>
      'Two taps: choose what, then which. The time is now.';

  @override
  String get quickLogRecent => 'Recent';

  @override
  String quickLogAgain(String event) {
    return 'Log again: $event';
  }

  @override
  String get lifeEventTypeMeal => 'Meal';

  @override
  String get lifeEventTypeCaffeine => 'Caffeine';

  @override
  String get lifeEventTypeExercise => 'Exercise';

  @override
  String get lifeEventTypeRest => 'Rest';

  @override
  String get lifeEventTypeFocus => 'Focus session';

  @override
  String get lifeEventMealSmall => 'Light meal';

  @override
  String get lifeEventMealMedium => 'Normal meal';

  @override
  String get lifeEventMealLarge => 'Heavy meal';

  @override
  String get lifeEventCoffee => 'Coffee';

  @override
  String get lifeEventTea => 'Tea';

  @override
  String get lifeEventEnergyDrink => 'Energy drink';

  @override
  String get lifeEventOtherCaffeine => 'Other caffeine';

  @override
  String get lifeEventExerciseLight => 'Light exercise';

  @override
  String get lifeEventExerciseModerate => 'Moderate exercise';

  @override
  String get lifeEventExerciseHard => 'Intense exercise';

  @override
  String get lifeEventShortBreak => 'Short break';

  @override
  String get lifeEventWalk => 'Walk';

  @override
  String get lifeEventNap => 'Nap';

  @override
  String get lifeEventScreenFree => 'Screen-free rest';

  @override
  String get lifeEventAmount => 'Amount (optional)';

  @override
  String get lifeEventAmountSmall => 'Small';

  @override
  String get lifeEventAmountMedium => 'Medium';

  @override
  String get lifeEventAmountLarge => 'Large';

  @override
  String get lifeEventAmountNotGiven => 'Not given';

  @override
  String lifeEventMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get lifeEventSheetMeal => 'How big was the meal?';

  @override
  String get lifeEventSheetCaffeine => 'What did you drink?';

  @override
  String get lifeEventSheetExercise => 'How intense was it?';

  @override
  String get lifeEventSheetRest => 'What kind of rest?';

  @override
  String get lifeEventSheetDurationHint =>
      'Saved as just finished. You can change the time and duration later.';

  @override
  String lifeEventLogged(String event) {
    return 'Saved: $event';
  }

  @override
  String lifeEventDeleted(String event) {
    return 'Deleted: $event';
  }

  @override
  String get lifeEventUndo => 'Undo';

  @override
  String get focusStart => 'Start focus session';

  @override
  String get focusStop => 'Stop focus session';

  @override
  String focusRunningSince(String time) {
    return 'Focus session since $time';
  }

  @override
  String get focusStarted => 'Focus session started.';

  @override
  String focusStopped(String duration) {
    return 'Focus session saved: $duration.';
  }

  @override
  String get todayEventsTitle => 'Today\'s events';

  @override
  String get todayEventsEmpty => 'Nothing logged yet today.';

  @override
  String get lifeEventRunning => 'running';

  @override
  String get lifeEventEditTitle => 'Edit event';

  @override
  String get lifeEventTime => 'Time';

  @override
  String get lifeEventFinishedAt => 'Finished at';

  @override
  String get lifeEventStartedAt => 'Started at';

  @override
  String get lifeEventEndedAt => 'Ended at';

  @override
  String lifeEventChangeDate(String date) {
    return 'Change date, now $date';
  }

  @override
  String lifeEventChangeTime(String time) {
    return 'Change time, now $time';
  }

  @override
  String get lifeEventDuration => 'Duration';

  @override
  String get lifeEventShorter => '5 minutes shorter';

  @override
  String get lifeEventLonger => '5 minutes longer';

  @override
  String get lifeEventSave => 'Save';

  @override
  String get lifeEventDelete => 'Delete';

  @override
  String get lifeEventUpdated => 'Changes saved.';

  @override
  String get lifeEventUnchanged => 'Nothing changed.';

  @override
  String get lifeEventNotFound => 'This event no longer exists.';

  @override
  String get lifeEventInFuture => 'The time can\'t be in the future.';

  @override
  String get lifeEventInvalidEnd =>
      'The end must be after the start and within the allowed length.';

  @override
  String get lifeEventTypeSleep => 'Sleep';

  @override
  String get sleepNewTitle => 'Last night\'s sleep';

  @override
  String get sleepWentToBed => 'Went to bed';

  @override
  String get sleepWokeUp => 'Woke up';

  @override
  String get sleepInvalidLength => 'Sleep must last 30 minutes to 18 hours.';

  @override
  String get consentScopeExerciseSessions => 'Exercise sessions';

  @override
  String get settingsHealthConnectSubtitle =>
      'Read steps, heart rate, sleep and exercise from your band';

  @override
  String get healthConnectTitle => 'Health Connect';

  @override
  String get healthIntro =>
      'FlowWave can read data your band or phone writes to Health Connect, such as Mi Fitness. It only reads, never writes, and only the types you allow.';

  @override
  String get healthNotInstalled => 'Health Connect is not installed';

  @override
  String get healthNotInstalledBody =>
      'Install Health Connect from Google Play to import data from your band.';

  @override
  String get healthInstall => 'Install Health Connect';

  @override
  String get healthUpdateRequired => 'Health Connect needs an update';

  @override
  String get healthUpdateRequiredBody =>
      'The installed version of Health Connect is too old for FlowWave.';

  @override
  String get healthUpdate => 'Update Health Connect';

  @override
  String get healthStoreMissing =>
      'Couldn\'t open Health Connect on this phone.';

  @override
  String get healthStatusConnected => 'Connected';

  @override
  String get healthStatusNotConnected => 'Not connected';

  @override
  String healthLastSync(String time) {
    return 'Last successful sync: $time';
  }

  @override
  String get healthLastSyncNever => 'Not synced yet';

  @override
  String get healthConsentOutdated =>
      'The consent text changed. Connect again to confirm what FlowWave may read.';

  @override
  String get healthConnect => 'Connect';

  @override
  String get healthChooseTypes => 'Choose data types';

  @override
  String get healthSyncNow => 'Sync now';

  @override
  String get healthManagePermissions => 'Manage permissions in Health Connect';

  @override
  String get healthImportHistory => 'Import older history (up to 90 days)';

  @override
  String get healthHistoryImported => 'Older history imported.';

  @override
  String get healthHistoryNotAllowed =>
      'Older history was not allowed in Health Connect.';

  @override
  String get healthDisconnect => 'Disconnect';

  @override
  String get healthDisconnectTitle => 'Disconnect Health Connect?';

  @override
  String get healthDisconnectBody =>
      'FlowWave stops reading, withdraws your consent and asks Health Connect to remove its permissions.';

  @override
  String get healthDisconnectDelete =>
      'Also delete the imported data on this phone and on the server';

  @override
  String get healthCancel => 'Cancel';

  @override
  String get healthDisconnected => 'Disconnected. Imported data was kept.';

  @override
  String get healthDisconnectedDeleted =>
      'Disconnected and imported data deleted.';

  @override
  String get healthConnected => 'Connected. The first import has run.';

  @override
  String get healthNothingAllowed =>
      'No data types were allowed, so nothing is read.';

  @override
  String healthSyncDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes imported.',
      one: '1 change imported.',
      zero: 'Up to date.',
    );
    return '$_temp0';
  }

  @override
  String healthRevokedNotice(String types) {
    return 'Switched off in Health Connect, no longer read: $types';
  }

  @override
  String get healthErrorPermission =>
      'Health Connect refused access. Check the permissions.';

  @override
  String get healthErrorRateLimited =>
      'Health Connect asked FlowWave to wait. Try again later.';

  @override
  String get healthErrorUnavailable =>
      'Health Connect is not available right now.';

  @override
  String healthErrorOther(String code) {
    return 'Import failed ($code).';
  }

  @override
  String get healthMetricsTitle => 'Data types';

  @override
  String get healthMetricUnavailable => 'Health Connect is not available';

  @override
  String get healthMetricSwitchedOff => 'Switched off in Health Connect';

  @override
  String get healthMetricNotAllowed => 'Not allowed in FlowWave';

  @override
  String get healthMetricNoData => 'Reading · no data in the imported period';

  @override
  String healthMetricLatest(String day, String sources) {
    return 'Reading · latest data $day from $sources';
  }

  @override
  String get healthMetricNotUsed => 'Not used by FlowWave yet';

  @override
  String get healthMetricActiveCalories => 'Active calories';

  @override
  String get healthMetricTotalCalories => 'Total calories';

  @override
  String get healthMetricDistance => 'Distance';

  @override
  String get healthMetricHrv => 'Heart rate variability';

  @override
  String get healthMetricOxygenSaturation => 'Oxygen saturation';

  @override
  String get healthNotMedical =>
      'FlowWave is not a medical device. Values from Health Connect are not used for diagnosis.';

  @override
  String get healthConnectSheetTitle => 'What FlowWave reads';

  @override
  String get healthConnectSheetBody =>
      'Next, Health Connect asks you about each type. You can switch any of them off; FlowWave reads only what you allow.';

  @override
  String get healthConnectContinue => 'Continue to Health Connect';

  @override
  String get healthPurposeSteps =>
      'Hourly totals, to see when you were active.';

  @override
  String get healthPurposeHeartRate =>
      'Minimum, average and maximum per 5 minutes, as one input to your energy rhythm.';

  @override
  String get healthPurposeRestingHeartRate =>
      'One value per day, to compare days with your own usual level.';

  @override
  String get healthPurposeSleep =>
      'When you slept and, if your band records them, the sleep stages.';

  @override
  String get healthPurposeExercise =>
      'The type, start and end of workouts. Titles, notes and routes are never read.';

  @override
  String get healthRationaleTitle => 'Health Connect and your privacy';

  @override
  String get healthRationaleIntro =>
      'FlowWave estimates your personal energy and focus rhythm. With your permission it reads these types from Health Connect:';

  @override
  String get healthRationaleReadOnly =>
      'FlowWave only reads. It never writes or changes anything in Health Connect.';

  @override
  String get healthRationaleOnPhone =>
      'Imported data is stored encrypted on this phone. It leaves the phone only when you sign in, to sync with your FlowWave account.';

  @override
  String get healthRationaleNotRead =>
      'Calories, distance, heart rate variability and oxygen saturation are not read.';

  @override
  String get healthRationaleWithdraw =>
      'You can switch off any type in Health Connect or disconnect in FlowWave at any time, and delete the imported data.';

  @override
  String get healthDiagnosticsTitle => 'Health Connect diagnostics';

  @override
  String get healthDiagnosticsIntro =>
      'For troubleshooting. Shows the import state without any health values.';

  @override
  String get healthDiagnosticsStatus => 'Status';

  @override
  String get healthDiagnosticsAvailability => 'Health Connect';

  @override
  String get healthDiagnosticsAvailable => 'Available';

  @override
  String get healthDiagnosticsBackground => 'Background reading supported';

  @override
  String get healthDiagnosticsHistory => 'History reading supported';

  @override
  String get healthDiagnosticsHistoryGranted => 'History permission granted';

  @override
  String get healthDiagnosticsConsent => 'Consent in FlowWave';

  @override
  String get healthDiagnosticsPermission => 'Permission in Health Connect';

  @override
  String get healthDiagnosticsConsentScope => 'Allowed in FlowWave';

  @override
  String get healthDiagnosticsToken => 'Changes token stored';

  @override
  String get healthDiagnosticsLastAttempt => 'Last attempt';

  @override
  String get healthDiagnosticsLastSuccess => 'Last success';

  @override
  String get healthDiagnosticsLastError => 'Last error';

  @override
  String get healthDiagnosticsNoError => 'None';

  @override
  String get healthDiagnosticsStored => 'Stored records';

  @override
  String get healthDiagnosticsWaiting => 'Waiting for upload';

  @override
  String get healthDiagnosticsRejected => 'Refused by the server';

  @override
  String get healthDiagnosticsSkipped =>
      'Skipped as out of range (last import)';

  @override
  String get healthReadAgain => 'Read everything again';

  @override
  String get healthReadAgainHint =>
      'Reads the imported period again. Unchanged records are recognised and not uploaded again.';

  @override
  String get healthYes => 'Yes';

  @override
  String get healthNo => 'No';

  @override
  String get healthUnknown => 'Unknown';

  @override
  String get healthNever => 'Never';

  @override
  String get settingsDeviceUsageSubtitle =>
      'Screen time, unlocks and app categories';

  @override
  String get deviceUsageTitle => 'Phone usage';

  @override
  String get deviceUsageIntro =>
      'FlowWave can measure how you use your phone, as one input to your energy and focus rhythm: scattered attention and late screen time affect many people with ADHD.';

  @override
  String get deviceUsageMeasuredTitle => 'What is measured';

  @override
  String get deviceUsageMeasuredScreen => 'Screen-active time per half hour';

  @override
  String get deviceUsageMeasuredUnlocks => 'How often you unlock the phone';

  @override
  String get deviceUsageMeasuredSwitches => 'How often you switch between apps';

  @override
  String get deviceUsageMeasuredCategories =>
      'Time per app category, such as communication, video or work. Apps are sorted into categories on this phone; app names are never stored or sent.';

  @override
  String get deviceUsageNeverTitle => 'Never collected';

  @override
  String get deviceUsageNeverBody =>
      'Web addresses, page and window titles, notification contents, messages, files, typed text, screenshots, the clipboard and accessibility data.';

  @override
  String get deviceUsageHowTitle => 'How it works';

  @override
  String get deviceUsageHowBody =>
      'Android asks you to allow usage access for FlowWave in its settings. FlowWave then reads usage events every few hours, only when the battery is not low, and adds them up on this phone. Times without usage access are marked as not measured, never as zero. You can stop at any time.';

  @override
  String get deviceUsageAllow => 'Allow and open settings';

  @override
  String get deviceUsageStatusOff => 'Not measured';

  @override
  String get deviceUsageStatusOn => 'Measuring';

  @override
  String get deviceUsageStatusNoAccess => 'Usage access is off';

  @override
  String get deviceUsageNoAccessBody =>
      'You allowed phone usage in FlowWave, but Android\'s usage access for FlowWave is off. Until you switch it on, these times are recorded as not measured.';

  @override
  String get deviceUsageOpenSettings => 'Open usage access settings';

  @override
  String get deviceUsageSettingsMissing =>
      'This phone has no usage access settings.';

  @override
  String get deviceUsageConsentOutdated =>
      'The consent text changed. Allow again to continue measuring.';

  @override
  String deviceUsageLastRun(String time) {
    return 'Last measured: $time';
  }

  @override
  String get deviceUsageLastRunNever => 'Not measured yet';

  @override
  String deviceUsageSummary(int measured, int missing) {
    return 'Half hours measured: $measured. Not measured: $missing.';
  }

  @override
  String get deviceUsageLastError =>
      'The last reading failed. FlowWave tries again later.';

  @override
  String get deviceUsageUpdateNow => 'Update now';

  @override
  String get deviceUsageUpdated => 'Updated.';

  @override
  String get deviceUsageUpdateFailed =>
      'Could not read usage data. Try again later.';

  @override
  String get deviceUsageStop => 'Stop measuring';

  @override
  String get deviceUsageStopTitle => 'Stop measuring phone usage?';

  @override
  String get deviceUsageStopBody =>
      'FlowWave stops measuring and withdraws your consent. Usage access stays on in Android until you switch it off there.';

  @override
  String get deviceUsageStopDelete =>
      'Also delete the measured data on this phone and on the server';

  @override
  String get deviceUsageStopped => 'Measuring stopped.';

  @override
  String get deviceUsageStoppedDeleted =>
      'Measuring stopped and the data deleted.';

  @override
  String get deviceUsageRemoveAccess => 'Switch off usage access in Android';

  @override
  String get deviceUsageCancel => 'Cancel';

  @override
  String get deviceUsageNotMedical =>
      'FlowWave is not a medical device. Phone usage is one rhythm input, not a diagnosis.';

  @override
  String get syncWaitingForNetwork =>
      'Waiting for a network connection. FlowWave syncs as soon as you are online again.';

  @override
  String get syncCategoriesHint => 'Upload state per kind of data';

  @override
  String get syncCategoryConsents => 'Consent decisions';

  @override
  String get syncCategoryCheckIns => 'Check-ins';

  @override
  String get syncCategoryLifeEvents => 'Lifestyle events';

  @override
  String get syncCategoryHealthData => 'Health Connect data';

  @override
  String get syncCategoryDeviceUsage => 'Phone usage';

  @override
  String get syncConditionUpToDate => 'Up to date';

  @override
  String syncConditionUpToDateSince(String time) {
    return 'Up to date. Last upload: $time';
  }

  @override
  String syncConditionWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes are being uploaded.',
      one: '1 change is being uploaded.',
    );
    return '$_temp0';
  }

  @override
  String syncConditionWaitingForNetwork(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes are waiting for a network connection.',
      one: '1 change is waiting for a network connection.',
    );
    return '$_temp0';
  }

  @override
  String syncConditionRetrying(String time) {
    return 'Upload failed. FlowWave tries again at $time.';
  }

  @override
  String get syncConditionNeedsSignIn => 'Waiting until you sign in again.';

  @override
  String syncConditionRefused(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'The server refused $count changes.',
      one: 'The server refused 1 change.',
    );
    return '$_temp0';
  }

  @override
  String syncConditionFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count changes could not be uploaded after several tries. Automatic retries stopped.',
      one: '1 change could not be uploaded after several tries. Automatic retries stopped.',
    );
    return '$_temp0';
  }

  @override
  String get syncTryAgain => 'Try again';
}
