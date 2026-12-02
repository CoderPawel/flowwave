import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_pl.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('pl'),
  ];

  /// App name, not translated.
  ///
  /// In en, this message translates to:
  /// **'FlowWave'**
  String get appTitle;

  /// Shown wherever estimates appear (AGENTS.md rules 1 and 2).
  ///
  /// In en, this message translates to:
  /// **'FlowWave shows personal rhythm estimates based on the data you choose to share. They are not medical assessments or diagnoses.'**
  String get disclaimer;

  /// Button that moves to the next step.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get actionContinue;

  /// Button that shows the next onboarding page.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get actionNext;

  /// Dismisses a dialog without changes.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get actionCancel;

  /// Repeats a failed action.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get actionRetry;

  /// Confirms a deletion.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get actionDelete;

  /// Shown while the app opens its local data.
  ///
  /// In en, this message translates to:
  /// **'Preparing FlowWave…'**
  String get splashLoading;

  /// Title when opening local data failed.
  ///
  /// In en, this message translates to:
  /// **'FlowWave could not start'**
  String get startupFailedTitle;

  /// Body when opening local data failed for an unknown reason.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong while opening the data stored on this phone.'**
  String get startupFailedBody;

  /// Title when the database key is missing.
  ///
  /// In en, this message translates to:
  /// **'Data on this phone cannot be read'**
  String get startupKeyLostTitle;

  /// Explains a lost database key and its consequences.
  ///
  /// In en, this message translates to:
  /// **'The key that protects FlowWave\'s data on this phone is missing, so the data cannot be decrypted. Anything synced to your account comes back when you sign in again. Anything never synced is lost.'**
  String get startupKeyLostBody;

  /// Shown when the SQLite build has no encryption.
  ///
  /// In en, this message translates to:
  /// **'This phone cannot encrypt FlowWave\'s data. FlowWave never stores data unencrypted, so it cannot start.'**
  String get startupEncryptionUnavailableBody;

  /// Deletes the unreadable local database.
  ///
  /// In en, this message translates to:
  /// **'Reset data on this phone'**
  String get startupResetAction;

  /// Confirmation text before resetting local data.
  ///
  /// In en, this message translates to:
  /// **'This deletes the unreadable data on this phone and starts FlowWave from the beginning.'**
  String get startupResetConfirmBody;

  /// Title of the privacy introduction.
  ///
  /// In en, this message translates to:
  /// **'Your data stays yours'**
  String get privacyIntroTitle;

  /// Lead paragraph of the privacy introduction.
  ///
  /// In en, this message translates to:
  /// **'FlowWave helps you notice your energy and focus rhythm. Here is how it treats your data.'**
  String get privacyIntroLead;

  /// Privacy point: local, encrypted, offline.
  ///
  /// In en, this message translates to:
  /// **'Everything is stored encrypted on this phone first. FlowWave works without an account and without internet.'**
  String get privacyIntroLocal;

  /// Privacy point: consent per source.
  ///
  /// In en, this message translates to:
  /// **'Nothing is read from other apps or devices unless you switch it on. You can change your mind at any time.'**
  String get privacyIntroConsent;

  /// Privacy point: forbidden data (AGENTS.md rule 5).
  ///
  /// In en, this message translates to:
  /// **'FlowWave never collects what you type, read or write: no messages, website addresses, window titles, file names or keystrokes.'**
  String get privacyIntroNoContent;

  /// Privacy point: not a medical app (AGENTS.md rule 1).
  ///
  /// In en, this message translates to:
  /// **'FlowWave is not a medical app. Its estimates are not diagnoses and do not replace advice from a professional.'**
  String get privacyIntroNotMedical;

  /// Privacy point: optional account.
  ///
  /// In en, this message translates to:
  /// **'An account is optional. With one, your data is backed up, and you can delete the account and its data at any time.'**
  String get privacyIntroAccount;

  /// Title of the consent selection.
  ///
  /// In en, this message translates to:
  /// **'Choose what FlowWave may use'**
  String get consentTitle;

  /// Lead paragraph of the consent selection.
  ///
  /// In en, this message translates to:
  /// **'Everything is off until you switch it on. Nothing is collected yet: each feature uses its data only once it is available in the app.'**
  String get consentLead;

  /// Consent for health data from Health Connect.
  ///
  /// In en, this message translates to:
  /// **'Health data from Health Connect'**
  String get consentHealthTitle;

  /// What health data consent covers.
  ///
  /// In en, this message translates to:
  /// **'Sleep, steps, heart rate and exercise from Health Connect, to estimate your rhythm. Read only after you also allow each type in Health Connect.'**
  String get consentHealthBody;

  /// Consent for device usage data.
  ///
  /// In en, this message translates to:
  /// **'Phone usage patterns'**
  String get consentDeviceUsageTitle;

  /// What device usage consent covers.
  ///
  /// In en, this message translates to:
  /// **'Screen time, unlocks, app switches and time per app category in half-hour blocks. Never app names, content, addresses or typed text.'**
  String get consentDeviceUsageBody;

  /// Consent for notifications.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get consentNotificationsTitle;

  /// What notification consent covers.
  ///
  /// In en, this message translates to:
  /// **'Gentle check-in reminders at times you choose.'**
  String get consentNotificationsBody;

  /// Consent for product analytics.
  ///
  /// In en, this message translates to:
  /// **'Anonymous usage statistics'**
  String get consentAnalyticsTitle;

  /// What analytics consent covers.
  ///
  /// In en, this message translates to:
  /// **'Helps improve FlowWave. Never includes health values.'**
  String get consentAnalyticsBody;

  /// Heading above the health data scope choices.
  ///
  /// In en, this message translates to:
  /// **'Data types'**
  String get consentScopesLabel;

  /// Health data scope.
  ///
  /// In en, this message translates to:
  /// **'Sleep and sleep stages'**
  String get consentScopeSleepDuration;

  /// Health data scope.
  ///
  /// In en, this message translates to:
  /// **'Steps'**
  String get consentScopeSteps;

  /// Health data scope.
  ///
  /// In en, this message translates to:
  /// **'Heart rate'**
  String get consentScopeHeartRate;

  /// Health data scope.
  ///
  /// In en, this message translates to:
  /// **'Resting heart rate'**
  String get consentScopeRestingHeartRate;

  /// Shown when a consent was given under an older text.
  ///
  /// In en, this message translates to:
  /// **'The description changed since you agreed. Switch it on again to agree to the new version.'**
  String get consentOutdated;

  /// Hint below the consent selection.
  ///
  /// In en, this message translates to:
  /// **'You can change these choices at any time in Settings, under Data and privacy.'**
  String get consentChangeLater;

  /// Screen reader value of a granted consent switch.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get consentStatusOn;

  /// Screen reader value of a consent switch that is off.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get consentStatusOff;

  /// Onboarding page title.
  ///
  /// In en, this message translates to:
  /// **'Short check-ins'**
  String get onboardingCheckInTitle;

  /// Onboarding page body.
  ///
  /// In en, this message translates to:
  /// **'Tell FlowWave how your energy and focus feel, in a few taps.'**
  String get onboardingCheckInBody;

  /// Onboarding page title.
  ///
  /// In en, this message translates to:
  /// **'Your rhythm, explained'**
  String get onboardingRhythmTitle;

  /// Onboarding page body (AGENTS.md rule 10).
  ///
  /// In en, this message translates to:
  /// **'FlowWave looks for patterns in your check-ins and shows which inputs each estimate is based on.'**
  String get onboardingRhythmBody;

  /// Onboarding page title.
  ///
  /// In en, this message translates to:
  /// **'Works offline'**
  String get onboardingOfflineTitle;

  /// Onboarding page body.
  ///
  /// In en, this message translates to:
  /// **'Use FlowWave without an account. Create one if you want a backup and access on other devices.'**
  String get onboardingOfflineBody;

  /// Screen reader label of the onboarding page indicator.
  ///
  /// In en, this message translates to:
  /// **'Page {current} of {total}'**
  String onboardingPageLabel(int current, int total);

  /// Starts registration from onboarding.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get onboardingCreateAccount;

  /// Starts sign-in from onboarding.
  ///
  /// In en, this message translates to:
  /// **'I already have an account'**
  String get onboardingSignIn;

  /// Finishes onboarding without an account.
  ///
  /// In en, this message translates to:
  /// **'Continue without account'**
  String get onboardingWithoutAccount;

  /// Shown when the build has no API configured.
  ///
  /// In en, this message translates to:
  /// **'Accounts are not available in this version. Your data stays on this phone.'**
  String get accountsUnavailable;

  /// Title of the sign-in screen.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get loginTitle;

  /// Title of the registration screen.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get registerTitle;

  /// Email field label.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get fieldEmail;

  /// Password field label.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get fieldPassword;

  /// Password confirmation field label.
  ///
  /// In en, this message translates to:
  /// **'Repeat password'**
  String get fieldPasswordRepeat;

  /// Helper text below the new password field.
  ///
  /// In en, this message translates to:
  /// **'At least 12 characters. A short sentence works well.'**
  String get passwordHint;

  /// Tooltip and screen reader label of the reveal button.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// Tooltip and screen reader label of the hide button.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// Form error for an invalid email.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get validationEmail;

  /// Form error for an empty password.
  ///
  /// In en, this message translates to:
  /// **'Enter your password.'**
  String get validationPasswordRequired;

  /// Form error for a new password of the wrong length.
  ///
  /// In en, this message translates to:
  /// **'Use 12 to 128 characters.'**
  String get validationPasswordLength;

  /// Form error when the repeated password differs.
  ///
  /// In en, this message translates to:
  /// **'The passwords do not match.'**
  String get validationPasswordMismatch;

  /// Submit button of the sign-in form.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get loginAction;

  /// Submit button of the registration form.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get registerAction;

  /// Link from sign-in to registration.
  ///
  /// In en, this message translates to:
  /// **'No account yet? Create one'**
  String get loginToRegister;

  /// Link from registration to sign-in.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Sign in'**
  String get registerToLogin;

  /// Explains why the time zone is sent at registration.
  ///
  /// In en, this message translates to:
  /// **'Your time zone ({zone}) is saved with your account, so times are shown where they happened.'**
  String registerTimeZoneNote(String zone);

  /// Explains what the email is used for.
  ///
  /// In en, this message translates to:
  /// **'Your email is used only to sign in. FlowWave sends no marketing.'**
  String get registerEmailNote;

  /// Failure: offline or timeout.
  ///
  /// In en, this message translates to:
  /// **'No connection to the FlowWave server. Your data is safe on this phone; try again later.'**
  String get errorNetwork;

  /// Failure: no API base URL.
  ///
  /// In en, this message translates to:
  /// **'This version of FlowWave has no server configured.'**
  String get errorNotConfigured;

  /// Failure: no session.
  ///
  /// In en, this message translates to:
  /// **'You are signed out. Sign in to continue syncing.'**
  String get errorNotSignedIn;

  /// Failure: wrong sign-in data.
  ///
  /// In en, this message translates to:
  /// **'Email or password is incorrect.'**
  String get errorInvalidCredentials;

  /// Failure: session revoked or expired.
  ///
  /// In en, this message translates to:
  /// **'Your session ended. Please sign in again.'**
  String get errorSessionEnded;

  /// Failure: re-authentication failed.
  ///
  /// In en, this message translates to:
  /// **'The password is incorrect.'**
  String get errorWrongPassword;

  /// Failure: forbidden.
  ///
  /// In en, this message translates to:
  /// **'This action is not allowed.'**
  String get errorForbidden;

  /// Failure: consent missing.
  ///
  /// In en, this message translates to:
  /// **'This needs your consent first.'**
  String get errorConsentRequired;

  /// Failure: invalid input.
  ///
  /// In en, this message translates to:
  /// **'Some details are not valid. Check them and try again.'**
  String get errorValidation;

  /// Failure: email already registered.
  ///
  /// In en, this message translates to:
  /// **'An account with this email already exists.'**
  String get errorEmailTaken;

  /// Failure: conflict.
  ///
  /// In en, this message translates to:
  /// **'This change conflicts with data on the server.'**
  String get errorConflict;

  /// Failure: not found.
  ///
  /// In en, this message translates to:
  /// **'This could not be found.'**
  String get errorNotFound;

  /// Failure: rate limited.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Wait a moment and try again.'**
  String get errorRateLimited;

  /// Failure: server error.
  ///
  /// In en, this message translates to:
  /// **'The server had a problem. Try again later.'**
  String get errorServer;

  /// Failure: local database.
  ///
  /// In en, this message translates to:
  /// **'Data on this phone could not be saved.'**
  String get errorStorage;

  /// Failure: unknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get errorUnknown;

  /// Bottom navigation tab.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get navToday;

  /// Bottom navigation tab.
  ///
  /// In en, this message translates to:
  /// **'Check-in'**
  String get navCheckIn;

  /// Bottom navigation tab.
  ///
  /// In en, this message translates to:
  /// **'Timeline'**
  String get navTimeline;

  /// Bottom navigation tab.
  ///
  /// In en, this message translates to:
  /// **'Insights'**
  String get navInsights;

  /// Tooltip and screen reader label of the settings button.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get openSettings;

  /// Label on placeholder screens.
  ///
  /// In en, this message translates to:
  /// **'Coming in a later version'**
  String get comingLater;

  /// Today placeholder text.
  ///
  /// In en, this message translates to:
  /// **'Your day at a glance will appear here: your check-ins and an estimate of your energy and focus rhythm, with the reasons behind it.'**
  String get todayPlaceholder;

  /// Timeline placeholder text.
  ///
  /// In en, this message translates to:
  /// **'Your check-ins and synced data will appear here in order, at the local time where they happened.'**
  String get timelinePlaceholder;

  /// Insights placeholder text.
  ///
  /// In en, this message translates to:
  /// **'Patterns in your rhythm will appear here once there is enough data, always with the factors they are based on.'**
  String get insightsPlaceholder;

  /// Title of the settings screen.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// Settings section.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// Theme setting label.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsTheme;

  /// Theme follows the phone.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// Light theme.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// Dark theme.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// Language setting label.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// Language follows the phone.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get languageSystem;

  /// English, written in English.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// Polish, written in Polish.
  ///
  /// In en, this message translates to:
  /// **'Polski'**
  String get languagePolish;

  /// Settings section.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get settingsAccount;

  /// Account state.
  ///
  /// In en, this message translates to:
  /// **'Signed in. Your data syncs when you are online.'**
  String get accountSignedIn;

  /// Account state.
  ///
  /// In en, this message translates to:
  /// **'Not signed in. Your data is stored only on this phone.'**
  String get accountSignedOut;

  /// Opens sign-in from settings.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get accountSignIn;

  /// Opens registration from settings.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get accountCreate;

  /// Signs out this device.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get accountSignOut;

  /// Signs out every device.
  ///
  /// In en, this message translates to:
  /// **'Sign out on all devices'**
  String get accountSignOutAll;

  /// Sign-out confirmation title.
  ///
  /// In en, this message translates to:
  /// **'Sign out?'**
  String get signOutDialogTitle;

  /// Sign-out confirmation body.
  ///
  /// In en, this message translates to:
  /// **'Signing out removes your account data from this phone. Your preferences stay.'**
  String get signOutDialogBody;

  /// Warning about unsynced changes at sign-out.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 change has not been uploaded yet and will be lost.} other{{count} changes have not been uploaded yet and will be lost.}}'**
  String signOutPendingWarning(int count);

  /// Opens the data and privacy screen.
  ///
  /// In en, this message translates to:
  /// **'Data and privacy'**
  String get settingsDataPrivacy;

  /// Subtitle of the data and privacy entry.
  ///
  /// In en, this message translates to:
  /// **'Consents, sync and deleting data'**
  String get settingsDataPrivacySubtitle;

  /// Settings section.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAbout;

  /// Title of the data and privacy screen.
  ///
  /// In en, this message translates to:
  /// **'Data and privacy'**
  String get dataPrivacyTitle;

  /// Section heading.
  ///
  /// In en, this message translates to:
  /// **'Consents'**
  String get dataPrivacyConsents;

  /// Section heading.
  ///
  /// In en, this message translates to:
  /// **'On this phone'**
  String get dataPrivacyOnPhone;

  /// Explains local storage.
  ///
  /// In en, this message translates to:
  /// **'FlowWave\'s data is stored encrypted on this phone and is excluded from cloud backups.'**
  String get dataPrivacyOnPhoneBody;

  /// Number of stored consent decisions.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No consent decisions stored} =1{1 consent decision stored} other{{count} consent decisions stored}}'**
  String dataPrivacyConsentCount(int count);

  /// Section heading.
  ///
  /// In en, this message translates to:
  /// **'Sync'**
  String get dataPrivacySync;

  /// Sync state when signed out.
  ///
  /// In en, this message translates to:
  /// **'Sync is off. Sign in to back up your data.'**
  String get syncOff;

  /// Number of queued changes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Everything is uploaded.} =1{1 change is waiting to upload.} other{{count} changes are waiting to upload.}}'**
  String syncPending(int count);

  /// Number of refused changes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 change was refused or stopped. It is not retried automatically.} other{{count} changes were refused or stopped. They are not retried automatically.}}'**
  String syncRejected(int count);

  /// Starts sync.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get syncNow;

  /// Sync result.
  ///
  /// In en, this message translates to:
  /// **'Sync finished.'**
  String get syncDone;

  /// Sync result.
  ///
  /// In en, this message translates to:
  /// **'Could not sync right now. FlowWave will try again later.'**
  String get syncWillRetry;

  /// Action and dialog title.
  ///
  /// In en, this message translates to:
  /// **'Delete data on this phone'**
  String get deleteLocalTitle;

  /// Explains local deletion when signed in.
  ///
  /// In en, this message translates to:
  /// **'Removes everything FlowWave stored on this phone and signs you out. Your account and its synced data stay on the server.'**
  String get deleteLocalBodySignedIn;

  /// Explains local deletion when signed out.
  ///
  /// In en, this message translates to:
  /// **'Removes everything FlowWave stored on this phone. This cannot be undone.'**
  String get deleteLocalBodySignedOut;

  /// Action and dialog title.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccountTitle;

  /// Explains account deletion.
  ///
  /// In en, this message translates to:
  /// **'Deletes your account and all its data on the server at once, then removes it from this phone. This cannot be undone.'**
  String get deleteAccountBody;

  /// Asks for the password before deletion.
  ///
  /// In en, this message translates to:
  /// **'Enter your password to confirm.'**
  String get deleteAccountPasswordPrompt;

  /// Confirmation after deletion.
  ///
  /// In en, this message translates to:
  /// **'Your account was deleted.'**
  String get deleteAccountDone;

  /// Main button on Today: opens the check-in form.
  ///
  /// In en, this message translates to:
  /// **'Check in now'**
  String get checkInStart;

  /// Button on the check-in tab.
  ///
  /// In en, this message translates to:
  /// **'New check-in'**
  String get checkInNew;

  /// Title of the check-in form.
  ///
  /// In en, this message translates to:
  /// **'Check-in'**
  String get checkInFormTitle;

  /// Title of the form when editing.
  ///
  /// In en, this message translates to:
  /// **'Edit check-in'**
  String get checkInEditTitle;

  /// Short instruction at the top of the form.
  ///
  /// In en, this message translates to:
  /// **'How do you feel right now? Choose three numbers.'**
  String get checkInIntro;

  /// Scale name.
  ///
  /// In en, this message translates to:
  /// **'Energy'**
  String get checkInEnergy;

  /// Anchor of energy 1.
  ///
  /// In en, this message translates to:
  /// **'drained'**
  String get checkInEnergyLow;

  /// Anchor of energy 10.
  ///
  /// In en, this message translates to:
  /// **'full of energy'**
  String get checkInEnergyHigh;

  /// Scale name.
  ///
  /// In en, this message translates to:
  /// **'Focus'**
  String get checkInFocus;

  /// Anchor of focus 1.
  ///
  /// In en, this message translates to:
  /// **'scattered'**
  String get checkInFocusLow;

  /// Anchor of focus 10.
  ///
  /// In en, this message translates to:
  /// **'fully focused'**
  String get checkInFocusHigh;

  /// Scale name.
  ///
  /// In en, this message translates to:
  /// **'Overload'**
  String get checkInOverload;

  /// Anchor of overload 1.
  ///
  /// In en, this message translates to:
  /// **'calm'**
  String get checkInOverloadLow;

  /// Anchor of overload 10.
  ///
  /// In en, this message translates to:
  /// **'overwhelmed'**
  String get checkInOverloadHigh;

  /// Scale name.
  ///
  /// In en, this message translates to:
  /// **'Mood'**
  String get checkInMood;

  /// Anchor of mood 1.
  ///
  /// In en, this message translates to:
  /// **'very low'**
  String get checkInMoodLow;

  /// Anchor of mood 5.
  ///
  /// In en, this message translates to:
  /// **'very good'**
  String get checkInMoodHigh;

  /// Scale name.
  ///
  /// In en, this message translates to:
  /// **'Sleepiness'**
  String get checkInSleepiness;

  /// Anchor of sleepiness 1.
  ///
  /// In en, this message translates to:
  /// **'wide awake'**
  String get checkInSleepinessLow;

  /// Anchor of sleepiness 5.
  ///
  /// In en, this message translates to:
  /// **'very sleepy'**
  String get checkInSleepinessHigh;

  /// Scale name.
  ///
  /// In en, this message translates to:
  /// **'Stress'**
  String get checkInStress;

  /// Anchor of stress 1.
  ///
  /// In en, this message translates to:
  /// **'none'**
  String get checkInStressLow;

  /// Anchor of stress 5.
  ///
  /// In en, this message translates to:
  /// **'very high'**
  String get checkInStressHigh;

  /// Screen reader label of a scale button.
  ///
  /// In en, this message translates to:
  /// **'{scale}: {value} of {max}'**
  String checkInScaleValue(String scale, int value, int max);

  /// Screen reader label of the lowest and highest scale button.
  ///
  /// In en, this message translates to:
  /// **'{scale}: {value} of {max}, {anchor}'**
  String checkInScaleValueAnchor(
    String scale,
    int value,
    int max,
    String anchor,
  );

  /// Under the optional scales.
  ///
  /// In en, this message translates to:
  /// **'Tap the selected number again to clear it.'**
  String get checkInOptionalClearHint;

  /// Expands the optional part of the form.
  ///
  /// In en, this message translates to:
  /// **'More (optional)'**
  String get checkInMore;

  /// Subtitle of the optional part.
  ///
  /// In en, this message translates to:
  /// **'Mood, sleepiness, stress and a note'**
  String get checkInMoreHint;

  /// Label of the note field.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get checkInNote;

  /// Helper text of the note field.
  ///
  /// In en, this message translates to:
  /// **'Only for you. Please do not enter names or medication.'**
  String get checkInNoteHelper;

  /// Characters used in the note.
  ///
  /// In en, this message translates to:
  /// **'{count}/{max}'**
  String checkInNoteCounter(int count, int max);

  /// Saves the check-in.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get checkInSave;

  /// Shown while a main value is missing.
  ///
  /// In en, this message translates to:
  /// **'To save, choose energy, focus and overload.'**
  String get checkInSaveHint;

  /// Confirmation after saving a new check-in.
  ///
  /// In en, this message translates to:
  /// **'Check-in saved.'**
  String get checkInSaved;

  /// Confirmation after saving an edit.
  ///
  /// In en, this message translates to:
  /// **'Changes saved.'**
  String get checkInUpdated;

  /// Shown when the same values were saved again.
  ///
  /// In en, this message translates to:
  /// **'Nothing changed.'**
  String get checkInUnchanged;

  /// Opens the check-in for editing.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get checkInEdit;

  /// How long a check-in can be edited.
  ///
  /// In en, this message translates to:
  /// **'You can change it until {time}.'**
  String checkInEditableUntil(String time);

  /// Shown when a new check-in opens the recent one.
  ///
  /// In en, this message translates to:
  /// **'Your check-in from {time} is still open. Saving updates it instead of adding another.'**
  String checkInEditingRecent(String time);

  /// Shown when the edit window has passed.
  ///
  /// In en, this message translates to:
  /// **'This check-in can no longer be changed: changes are possible for 15 minutes.'**
  String get checkInWindowClosed;

  /// Shown when the check-in to edit was removed.
  ///
  /// In en, this message translates to:
  /// **'This check-in no longer exists.'**
  String get checkInNotFound;

  /// List heading.
  ///
  /// In en, this message translates to:
  /// **'Recent check-ins'**
  String get checkInRecent;

  /// Empty check-in list.
  ///
  /// In en, this message translates to:
  /// **'No check-ins yet. The first one takes a few seconds.'**
  String get checkInHistoryEmpty;

  /// Short summary of a check-in.
  ///
  /// In en, this message translates to:
  /// **'Energy {energy} · Focus {focus} · Overload {overload}'**
  String checkInSummary(int energy, int focus, int overload);

  /// Sync state of a check-in.
  ///
  /// In en, this message translates to:
  /// **'Waiting for upload'**
  String get checkInWaitingForUpload;

  /// Sync state of a check-in.
  ///
  /// In en, this message translates to:
  /// **'Uploaded'**
  String get checkInUploaded;

  /// On Today.
  ///
  /// In en, this message translates to:
  /// **'Last check-in: {time}'**
  String todayLastCheckIn(String time);

  /// On Today.
  ///
  /// In en, this message translates to:
  /// **'No check-in yet today.'**
  String get todayNoCheckIn;

  /// Settings section.
  ///
  /// In en, this message translates to:
  /// **'Check-in reminders'**
  String get settingsReminders;

  /// Switch that turns reminders on.
  ///
  /// In en, this message translates to:
  /// **'Remind me to check in'**
  String get remindersToggle;

  /// Under the reminders switch.
  ///
  /// In en, this message translates to:
  /// **'Up to {max} times a day. Android may show a reminder a few minutes late to save battery.'**
  String remindersToggleSubtitle(int max);

  /// Under the reminders switch when the consent was withdrawn.
  ///
  /// In en, this message translates to:
  /// **'Paused: the notifications consent is withdrawn.'**
  String get remindersPaused;

  /// One reminder time.
  ///
  /// In en, this message translates to:
  /// **'Reminder at {time}'**
  String reminderTime(String time);

  /// Under a reminder time.
  ///
  /// In en, this message translates to:
  /// **'Tap to change the time'**
  String get reminderChangeTime;

  /// Button that removes one reminder time.
  ///
  /// In en, this message translates to:
  /// **'Remove the reminder at {time}'**
  String reminderRemove(String time);

  /// Adds a reminder time.
  ///
  /// In en, this message translates to:
  /// **'Add a reminder time'**
  String get reminderAdd;

  /// Consent dialog title.
  ///
  /// In en, this message translates to:
  /// **'Turn on reminders?'**
  String get remindersConsentTitle;

  /// Consent dialog text.
  ///
  /// In en, this message translates to:
  /// **'FlowWave will show a notification with fixed text at the times you choose. It never contains your data. You can withdraw this consent in Data and privacy.'**
  String get remindersConsentBody;

  /// Grants the notifications consent.
  ///
  /// In en, this message translates to:
  /// **'Allow reminders'**
  String get remindersConsentAccept;

  /// When Android does not allow notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications for FlowWave are blocked in Android settings.'**
  String get remindersPermissionDenied;

  /// When notifications cannot be set up.
  ///
  /// In en, this message translates to:
  /// **'Reminders are not available on this device.'**
  String get remindersUnavailable;

  /// When scheduling failed.
  ///
  /// In en, this message translates to:
  /// **'Reminders could not be set. FlowWave will try again.'**
  String get remindersScheduleFailed;

  /// Notification title. Fixed text, never user data.
  ///
  /// In en, this message translates to:
  /// **'Time for a check-in'**
  String get reminderNotificationTitle;

  /// Notification text. Fixed text, never user data.
  ///
  /// In en, this message translates to:
  /// **'How are you right now? It takes a few seconds.'**
  String get reminderNotificationBody;

  /// Notification channel name in Android settings.
  ///
  /// In en, this message translates to:
  /// **'Check-in reminders'**
  String get reminderChannelName;

  /// Notification channel description in Android settings.
  ///
  /// In en, this message translates to:
  /// **'Reminders at the times you chose in FlowWave.'**
  String get reminderChannelDescription;

  /// Title of the quick-log card on Today.
  ///
  /// In en, this message translates to:
  /// **'Quick log'**
  String get quickLogTitle;

  /// Explains quick logging.
  ///
  /// In en, this message translates to:
  /// **'Two taps: choose what, then which. The time is now.'**
  String get quickLogHint;

  /// Heading of the recent choices.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get quickLogRecent;

  /// Screen reader label of a recent choice.
  ///
  /// In en, this message translates to:
  /// **'Log again: {event}'**
  String quickLogAgain(String event);

  /// Event type button.
  ///
  /// In en, this message translates to:
  /// **'Meal'**
  String get lifeEventTypeMeal;

  /// Event type button.
  ///
  /// In en, this message translates to:
  /// **'Caffeine'**
  String get lifeEventTypeCaffeine;

  /// Event type button.
  ///
  /// In en, this message translates to:
  /// **'Exercise'**
  String get lifeEventTypeExercise;

  /// Event type button.
  ///
  /// In en, this message translates to:
  /// **'Rest'**
  String get lifeEventTypeRest;

  /// Event type and title of a focus session.
  ///
  /// In en, this message translates to:
  /// **'Focus session'**
  String get lifeEventTypeFocus;

  /// Meal size small.
  ///
  /// In en, this message translates to:
  /// **'Light meal'**
  String get lifeEventMealSmall;

  /// Meal size medium.
  ///
  /// In en, this message translates to:
  /// **'Normal meal'**
  String get lifeEventMealMedium;

  /// Meal size large.
  ///
  /// In en, this message translates to:
  /// **'Heavy meal'**
  String get lifeEventMealLarge;

  /// Caffeine drink.
  ///
  /// In en, this message translates to:
  /// **'Coffee'**
  String get lifeEventCoffee;

  /// Caffeine drink.
  ///
  /// In en, this message translates to:
  /// **'Tea'**
  String get lifeEventTea;

  /// Caffeine drink.
  ///
  /// In en, this message translates to:
  /// **'Energy drink'**
  String get lifeEventEnergyDrink;

  /// Caffeine drink: other.
  ///
  /// In en, this message translates to:
  /// **'Other caffeine'**
  String get lifeEventOtherCaffeine;

  /// Exercise intensity.
  ///
  /// In en, this message translates to:
  /// **'Light exercise'**
  String get lifeEventExerciseLight;

  /// Exercise intensity.
  ///
  /// In en, this message translates to:
  /// **'Moderate exercise'**
  String get lifeEventExerciseModerate;

  /// Exercise intensity hard.
  ///
  /// In en, this message translates to:
  /// **'Intense exercise'**
  String get lifeEventExerciseHard;

  /// Kind of rest.
  ///
  /// In en, this message translates to:
  /// **'Short break'**
  String get lifeEventShortBreak;

  /// Kind of rest.
  ///
  /// In en, this message translates to:
  /// **'Walk'**
  String get lifeEventWalk;

  /// Kind of rest.
  ///
  /// In en, this message translates to:
  /// **'Nap'**
  String get lifeEventNap;

  /// Kind of rest.
  ///
  /// In en, this message translates to:
  /// **'Screen-free rest'**
  String get lifeEventScreenFree;

  /// Caffeine amount selector.
  ///
  /// In en, this message translates to:
  /// **'Amount (optional)'**
  String get lifeEventAmount;

  /// Caffeine amount.
  ///
  /// In en, this message translates to:
  /// **'Small'**
  String get lifeEventAmountSmall;

  /// Caffeine amount.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get lifeEventAmountMedium;

  /// Caffeine amount.
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get lifeEventAmountLarge;

  /// No caffeine amount.
  ///
  /// In en, this message translates to:
  /// **'Not given'**
  String get lifeEventAmountNotGiven;

  /// A duration.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String lifeEventMinutes(int minutes);

  /// Title of the meal choices.
  ///
  /// In en, this message translates to:
  /// **'How big was the meal?'**
  String get lifeEventSheetMeal;

  /// Title of the caffeine choices.
  ///
  /// In en, this message translates to:
  /// **'What did you drink?'**
  String get lifeEventSheetCaffeine;

  /// Title of the exercise choices.
  ///
  /// In en, this message translates to:
  /// **'How intense was it?'**
  String get lifeEventSheetExercise;

  /// Title of the rest choices.
  ///
  /// In en, this message translates to:
  /// **'What kind of rest?'**
  String get lifeEventSheetRest;

  /// Under exercise and rest choices.
  ///
  /// In en, this message translates to:
  /// **'Saved as just finished. You can change the time and duration later.'**
  String get lifeEventSheetDurationHint;

  /// Confirmation after a quick log.
  ///
  /// In en, this message translates to:
  /// **'Saved: {event}'**
  String lifeEventLogged(String event);

  /// Confirmation after deleting.
  ///
  /// In en, this message translates to:
  /// **'Deleted: {event}'**
  String lifeEventDeleted(String event);

  /// Undoes the last log or deletion.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get lifeEventUndo;

  /// Starts a focus session.
  ///
  /// In en, this message translates to:
  /// **'Start focus session'**
  String get focusStart;

  /// Stops the running focus session.
  ///
  /// In en, this message translates to:
  /// **'Stop focus session'**
  String get focusStop;

  /// Shown while a focus session runs.
  ///
  /// In en, this message translates to:
  /// **'Focus session since {time}'**
  String focusRunningSince(String time);

  /// Confirmation after starting.
  ///
  /// In en, this message translates to:
  /// **'Focus session started.'**
  String get focusStarted;

  /// Confirmation after stopping.
  ///
  /// In en, this message translates to:
  /// **'Focus session saved: {duration}.'**
  String focusStopped(String duration);

  /// Heading of today's events.
  ///
  /// In en, this message translates to:
  /// **'Today\'s events'**
  String get todayEventsTitle;

  /// When no events today.
  ///
  /// In en, this message translates to:
  /// **'Nothing logged yet today.'**
  String get todayEventsEmpty;

  /// A focus session that has not ended.
  ///
  /// In en, this message translates to:
  /// **'running'**
  String get lifeEventRunning;

  /// Title of the event editor.
  ///
  /// In en, this message translates to:
  /// **'Edit event'**
  String get lifeEventEditTitle;

  /// Time of a meal or caffeine.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get lifeEventTime;

  /// End of exercise or rest.
  ///
  /// In en, this message translates to:
  /// **'Finished at'**
  String get lifeEventFinishedAt;

  /// Start of a focus session.
  ///
  /// In en, this message translates to:
  /// **'Started at'**
  String get lifeEventStartedAt;

  /// End of a focus session.
  ///
  /// In en, this message translates to:
  /// **'Ended at'**
  String get lifeEventEndedAt;

  /// Screen reader label of the date button.
  ///
  /// In en, this message translates to:
  /// **'Change date, now {date}'**
  String lifeEventChangeDate(String date);

  /// Screen reader label of the time button.
  ///
  /// In en, this message translates to:
  /// **'Change time, now {time}'**
  String lifeEventChangeTime(String time);

  /// Duration of exercise or rest.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get lifeEventDuration;

  /// Makes the duration shorter.
  ///
  /// In en, this message translates to:
  /// **'5 minutes shorter'**
  String get lifeEventShorter;

  /// Makes the duration longer.
  ///
  /// In en, this message translates to:
  /// **'5 minutes longer'**
  String get lifeEventLonger;

  /// Saves the edit.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get lifeEventSave;

  /// Deletes the event.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get lifeEventDelete;

  /// Confirmation after an edit.
  ///
  /// In en, this message translates to:
  /// **'Changes saved.'**
  String get lifeEventUpdated;

  /// Saved without changes.
  ///
  /// In en, this message translates to:
  /// **'Nothing changed.'**
  String get lifeEventUnchanged;

  /// Editor of a deleted event.
  ///
  /// In en, this message translates to:
  /// **'This event no longer exists.'**
  String get lifeEventNotFound;

  /// Edit refused.
  ///
  /// In en, this message translates to:
  /// **'The time can\'t be in the future.'**
  String get lifeEventInFuture;

  /// Edit refused.
  ///
  /// In en, this message translates to:
  /// **'The end must be after the start and within the allowed length.'**
  String get lifeEventInvalidEnd;

  /// Event type and title of sleep entered by hand.
  ///
  /// In en, this message translates to:
  /// **'Sleep'**
  String get lifeEventTypeSleep;

  /// Title of the editor for a new sleep entry.
  ///
  /// In en, this message translates to:
  /// **'Last night\'s sleep'**
  String get sleepNewTitle;

  /// Start of sleep.
  ///
  /// In en, this message translates to:
  /// **'Went to bed'**
  String get sleepWentToBed;

  /// End of sleep.
  ///
  /// In en, this message translates to:
  /// **'Woke up'**
  String get sleepWokeUp;

  /// Sleep edit refused.
  ///
  /// In en, this message translates to:
  /// **'Sleep must last 30 minutes to 18 hours.'**
  String get sleepInvalidLength;

  /// Health data scope.
  ///
  /// In en, this message translates to:
  /// **'Exercise sessions'**
  String get consentScopeExerciseSessions;

  /// Settings entry of the Health Connect screen.
  ///
  /// In en, this message translates to:
  /// **'Read steps, heart rate, sleep and exercise from your band'**
  String get settingsHealthConnectSubtitle;

  /// Title of the Health Connect screen.
  ///
  /// In en, this message translates to:
  /// **'Health Connect'**
  String get healthConnectTitle;

  /// Introduction on the Health Connect screen.
  ///
  /// In en, this message translates to:
  /// **'FlowWave can read data your band or phone writes to Health Connect, such as Mi Fitness. It only reads, never writes, and only the types you allow.'**
  String get healthIntro;

  /// Availability state.
  ///
  /// In en, this message translates to:
  /// **'Health Connect is not installed'**
  String get healthNotInstalled;

  /// Explains the install button.
  ///
  /// In en, this message translates to:
  /// **'Install Health Connect from Google Play to import data from your band.'**
  String get healthNotInstalledBody;

  /// Opens Health Connect in Google Play.
  ///
  /// In en, this message translates to:
  /// **'Install Health Connect'**
  String get healthInstall;

  /// Availability state.
  ///
  /// In en, this message translates to:
  /// **'Health Connect needs an update'**
  String get healthUpdateRequired;

  /// Explains the update button.
  ///
  /// In en, this message translates to:
  /// **'The installed version of Health Connect is too old for FlowWave.'**
  String get healthUpdateRequiredBody;

  /// Opens Health Connect in Google Play.
  ///
  /// In en, this message translates to:
  /// **'Update Health Connect'**
  String get healthUpdate;

  /// No store or settings app could be opened.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open Health Connect on this phone.'**
  String get healthStoreMissing;

  /// Health Connect state.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get healthStatusConnected;

  /// Health Connect state.
  ///
  /// In en, this message translates to:
  /// **'Not connected'**
  String get healthStatusNotConnected;

  /// Time of the last successful import.
  ///
  /// In en, this message translates to:
  /// **'Last successful sync: {time}'**
  String healthLastSync(String time);

  /// No successful import yet.
  ///
  /// In en, this message translates to:
  /// **'Not synced yet'**
  String get healthLastSyncNever;

  /// The health data consent is outdated.
  ///
  /// In en, this message translates to:
  /// **'The consent text changed. Connect again to confirm what FlowWave may read.'**
  String get healthConsentOutdated;

  /// Starts connecting to Health Connect.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get healthConnect;

  /// Opens the permission dialog again.
  ///
  /// In en, this message translates to:
  /// **'Choose data types'**
  String get healthChooseTypes;

  /// Imports from Health Connect now.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get healthSyncNow;

  /// Opens Health Connect settings.
  ///
  /// In en, this message translates to:
  /// **'Manage permissions in Health Connect'**
  String get healthManagePermissions;

  /// Asks for the history permission.
  ///
  /// In en, this message translates to:
  /// **'Import older history (up to 90 days)'**
  String get healthImportHistory;

  /// After the history import.
  ///
  /// In en, this message translates to:
  /// **'Older history imported.'**
  String get healthHistoryImported;

  /// History permission refused.
  ///
  /// In en, this message translates to:
  /// **'Older history was not allowed in Health Connect.'**
  String get healthHistoryNotAllowed;

  /// Disconnects Health Connect.
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get healthDisconnect;

  /// Disconnect dialog title.
  ///
  /// In en, this message translates to:
  /// **'Disconnect Health Connect?'**
  String get healthDisconnectTitle;

  /// Disconnect dialog text.
  ///
  /// In en, this message translates to:
  /// **'FlowWave stops reading, withdraws your consent and asks Health Connect to remove its permissions.'**
  String get healthDisconnectBody;

  /// Option in the disconnect dialog.
  ///
  /// In en, this message translates to:
  /// **'Also delete the imported data on this phone and on the server'**
  String get healthDisconnectDelete;

  /// Closes a dialog.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get healthCancel;

  /// After disconnecting.
  ///
  /// In en, this message translates to:
  /// **'Disconnected. Imported data was kept.'**
  String get healthDisconnected;

  /// After disconnecting with deletion.
  ///
  /// In en, this message translates to:
  /// **'Disconnected and imported data deleted.'**
  String get healthDisconnectedDeleted;

  /// After connecting.
  ///
  /// In en, this message translates to:
  /// **'Connected. The first import has run.'**
  String get healthConnected;

  /// Every type was switched off in the dialog.
  ///
  /// In en, this message translates to:
  /// **'No data types were allowed, so nothing is read.'**
  String get healthNothingAllowed;

  /// After an import.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Up to date.} =1{1 change imported.} other{{count} changes imported.}}'**
  String healthSyncDone(int count);

  /// Types whose permission was removed.
  ///
  /// In en, this message translates to:
  /// **'Switched off in Health Connect, no longer read: {types}'**
  String healthRevokedNotice(String types);

  /// Import failure.
  ///
  /// In en, this message translates to:
  /// **'Health Connect refused access. Check the permissions.'**
  String get healthErrorPermission;

  /// Import failure.
  ///
  /// In en, this message translates to:
  /// **'Health Connect asked FlowWave to wait. Try again later.'**
  String get healthErrorRateLimited;

  /// Import failure.
  ///
  /// In en, this message translates to:
  /// **'Health Connect is not available right now.'**
  String get healthErrorUnavailable;

  /// Import failure with a stable code.
  ///
  /// In en, this message translates to:
  /// **'Import failed ({code}).'**
  String healthErrorOther(String code);

  /// Heading of the metrics list.
  ///
  /// In en, this message translates to:
  /// **'Data types'**
  String get healthMetricsTitle;

  /// Metric state.
  ///
  /// In en, this message translates to:
  /// **'Health Connect is not available'**
  String get healthMetricUnavailable;

  /// Metric state.
  ///
  /// In en, this message translates to:
  /// **'Switched off in Health Connect'**
  String get healthMetricSwitchedOff;

  /// Metric state.
  ///
  /// In en, this message translates to:
  /// **'Not allowed in FlowWave'**
  String get healthMetricNotAllowed;

  /// Metric state; never shown as zero.
  ///
  /// In en, this message translates to:
  /// **'Reading · no data in the imported period'**
  String get healthMetricNoData;

  /// Metric state with the latest day and its apps.
  ///
  /// In en, this message translates to:
  /// **'Reading · latest data {day} from {sources}'**
  String healthMetricLatest(String day, String sources);

  /// State of a type FlowWave does not read.
  ///
  /// In en, this message translates to:
  /// **'Not used by FlowWave yet'**
  String get healthMetricNotUsed;

  /// Data type not read.
  ///
  /// In en, this message translates to:
  /// **'Active calories'**
  String get healthMetricActiveCalories;

  /// Data type not read.
  ///
  /// In en, this message translates to:
  /// **'Total calories'**
  String get healthMetricTotalCalories;

  /// Data type not read.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get healthMetricDistance;

  /// Data type not read.
  ///
  /// In en, this message translates to:
  /// **'Heart rate variability'**
  String get healthMetricHrv;

  /// Data type not read.
  ///
  /// In en, this message translates to:
  /// **'Oxygen saturation'**
  String get healthMetricOxygenSaturation;

  /// Disclaimer.
  ///
  /// In en, this message translates to:
  /// **'FlowWave is not a medical device. Values from Health Connect are not used for diagnosis.'**
  String get healthNotMedical;

  /// Title of the explanation before connecting.
  ///
  /// In en, this message translates to:
  /// **'What FlowWave reads'**
  String get healthConnectSheetTitle;

  /// Explanation before the permission dialog.
  ///
  /// In en, this message translates to:
  /// **'Next, Health Connect asks you about each type. You can switch any of them off; FlowWave reads only what you allow.'**
  String get healthConnectSheetBody;

  /// Opens the permission dialog.
  ///
  /// In en, this message translates to:
  /// **'Continue to Health Connect'**
  String get healthConnectContinue;

  /// Why steps are read.
  ///
  /// In en, this message translates to:
  /// **'Hourly totals, to see when you were active.'**
  String get healthPurposeSteps;

  /// Why heart rate is read.
  ///
  /// In en, this message translates to:
  /// **'Minimum, average and maximum per 5 minutes, as one input to your energy rhythm.'**
  String get healthPurposeHeartRate;

  /// Why resting heart rate is read.
  ///
  /// In en, this message translates to:
  /// **'One value per day, to compare days with your own usual level.'**
  String get healthPurposeRestingHeartRate;

  /// Why sleep is read.
  ///
  /// In en, this message translates to:
  /// **'When you slept and, if your band records them, the sleep stages.'**
  String get healthPurposeSleep;

  /// Why exercise is read.
  ///
  /// In en, this message translates to:
  /// **'The type, start and end of workouts. Titles, notes and routes are never read.'**
  String get healthPurposeExercise;

  /// Title of the rationale screen.
  ///
  /// In en, this message translates to:
  /// **'Health Connect and your privacy'**
  String get healthRationaleTitle;

  /// Introduction of the rationale screen.
  ///
  /// In en, this message translates to:
  /// **'FlowWave estimates your personal energy and focus rhythm. With your permission it reads these types from Health Connect:'**
  String get healthRationaleIntro;

  /// Rationale point.
  ///
  /// In en, this message translates to:
  /// **'FlowWave only reads. It never writes or changes anything in Health Connect.'**
  String get healthRationaleReadOnly;

  /// Rationale point.
  ///
  /// In en, this message translates to:
  /// **'Imported data is stored encrypted on this phone. It leaves the phone only when you sign in, to sync with your FlowWave account.'**
  String get healthRationaleOnPhone;

  /// Rationale point.
  ///
  /// In en, this message translates to:
  /// **'Calories, distance, heart rate variability and oxygen saturation are not read.'**
  String get healthRationaleNotRead;

  /// Rationale point.
  ///
  /// In en, this message translates to:
  /// **'You can switch off any type in Health Connect or disconnect in FlowWave at any time, and delete the imported data.'**
  String get healthRationaleWithdraw;

  /// Title of the diagnostics screen.
  ///
  /// In en, this message translates to:
  /// **'Health Connect diagnostics'**
  String get healthDiagnosticsTitle;

  /// Introduction of the diagnostics screen.
  ///
  /// In en, this message translates to:
  /// **'For troubleshooting. Shows the import state without any health values.'**
  String get healthDiagnosticsIntro;

  /// Diagnostics section.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get healthDiagnosticsStatus;

  /// Diagnostics row.
  ///
  /// In en, this message translates to:
  /// **'Health Connect'**
  String get healthDiagnosticsAvailability;

  /// Diagnostics value.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get healthDiagnosticsAvailable;

  /// Diagnostics row.
  ///
  /// In en, this message translates to:
  /// **'Background reading supported'**
  String get healthDiagnosticsBackground;

  /// Diagnostics row.
  ///
  /// In en, this message translates to:
  /// **'History reading supported'**
  String get healthDiagnosticsHistory;

  /// Diagnostics row.
  ///
  /// In en, this message translates to:
  /// **'History permission granted'**
  String get healthDiagnosticsHistoryGranted;

  /// Diagnostics row.
  ///
  /// In en, this message translates to:
  /// **'Consent in FlowWave'**
  String get healthDiagnosticsConsent;

  /// Diagnostics row.
  ///
  /// In en, this message translates to:
  /// **'Permission in Health Connect'**
  String get healthDiagnosticsPermission;

  /// Diagnostics row.
  ///
  /// In en, this message translates to:
  /// **'Allowed in FlowWave'**
  String get healthDiagnosticsConsentScope;

  /// Diagnostics row.
  ///
  /// In en, this message translates to:
  /// **'Changes token stored'**
  String get healthDiagnosticsToken;

  /// Diagnostics row.
  ///
  /// In en, this message translates to:
  /// **'Last attempt'**
  String get healthDiagnosticsLastAttempt;

  /// Diagnostics row.
  ///
  /// In en, this message translates to:
  /// **'Last success'**
  String get healthDiagnosticsLastSuccess;

  /// Diagnostics row.
  ///
  /// In en, this message translates to:
  /// **'Last error'**
  String get healthDiagnosticsLastError;

  /// No error.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get healthDiagnosticsNoError;

  /// Diagnostics row.
  ///
  /// In en, this message translates to:
  /// **'Stored records'**
  String get healthDiagnosticsStored;

  /// Diagnostics row.
  ///
  /// In en, this message translates to:
  /// **'Waiting for upload'**
  String get healthDiagnosticsWaiting;

  /// Diagnostics row.
  ///
  /// In en, this message translates to:
  /// **'Refused by the server'**
  String get healthDiagnosticsRejected;

  /// Diagnostics row.
  ///
  /// In en, this message translates to:
  /// **'Skipped as out of range (last import)'**
  String get healthDiagnosticsSkipped;

  /// Repeats the first import.
  ///
  /// In en, this message translates to:
  /// **'Read everything again'**
  String get healthReadAgain;

  /// Explains read everything again.
  ///
  /// In en, this message translates to:
  /// **'Reads the imported period again. Unchanged records are recognised and not uploaded again.'**
  String get healthReadAgainHint;

  /// Diagnostics value.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get healthYes;

  /// Diagnostics value.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get healthNo;

  /// Diagnostics value.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get healthUnknown;

  /// Diagnostics value.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get healthNever;

  /// Settings entry of the phone usage screen.
  ///
  /// In en, this message translates to:
  /// **'Screen time, unlocks and app categories'**
  String get settingsDeviceUsageSubtitle;

  /// Title of the phone usage screen.
  ///
  /// In en, this message translates to:
  /// **'Phone usage'**
  String get deviceUsageTitle;

  /// Introduction on the phone usage screen.
  ///
  /// In en, this message translates to:
  /// **'FlowWave can measure how you use your phone, as one input to your energy and focus rhythm: scattered attention and late screen time affect many people with ADHD.'**
  String get deviceUsageIntro;

  /// Section header.
  ///
  /// In en, this message translates to:
  /// **'What is measured'**
  String get deviceUsageMeasuredTitle;

  /// What is measured.
  ///
  /// In en, this message translates to:
  /// **'Screen-active time per half hour'**
  String get deviceUsageMeasuredScreen;

  /// What is measured.
  ///
  /// In en, this message translates to:
  /// **'How often you unlock the phone'**
  String get deviceUsageMeasuredUnlocks;

  /// What is measured.
  ///
  /// In en, this message translates to:
  /// **'How often you switch between apps'**
  String get deviceUsageMeasuredSwitches;

  /// What is measured.
  ///
  /// In en, this message translates to:
  /// **'Time per app category, such as communication, video or work. Apps are sorted into categories on this phone; app names are never stored or sent.'**
  String get deviceUsageMeasuredCategories;

  /// Section header.
  ///
  /// In en, this message translates to:
  /// **'Never collected'**
  String get deviceUsageNeverTitle;

  /// What is never collected.
  ///
  /// In en, this message translates to:
  /// **'Web addresses, page and window titles, notification contents, messages, files, typed text, screenshots, the clipboard and accessibility data.'**
  String get deviceUsageNeverBody;

  /// Section header.
  ///
  /// In en, this message translates to:
  /// **'How it works'**
  String get deviceUsageHowTitle;

  /// How it works.
  ///
  /// In en, this message translates to:
  /// **'Android asks you to allow usage access for FlowWave in its settings. FlowWave then reads usage events every few hours, only when the battery is not low, and adds them up on this phone. Times without usage access are marked as not measured, never as zero. You can stop at any time.'**
  String get deviceUsageHowBody;

  /// Grants consent and opens Android's usage access settings.
  ///
  /// In en, this message translates to:
  /// **'Allow and open settings'**
  String get deviceUsageAllow;

  /// Status when not allowed.
  ///
  /// In en, this message translates to:
  /// **'Not measured'**
  String get deviceUsageStatusOff;

  /// Status when measuring.
  ///
  /// In en, this message translates to:
  /// **'Measuring'**
  String get deviceUsageStatusOn;

  /// Missing permission status.
  ///
  /// In en, this message translates to:
  /// **'Usage access is off'**
  String get deviceUsageStatusNoAccess;

  /// Missing permission explanation.
  ///
  /// In en, this message translates to:
  /// **'You allowed phone usage in FlowWave, but Android\'s usage access for FlowWave is off. Until you switch it on, these times are recorded as not measured.'**
  String get deviceUsageNoAccessBody;

  /// Opens Android's usage access settings.
  ///
  /// In en, this message translates to:
  /// **'Open usage access settings'**
  String get deviceUsageOpenSettings;

  /// Shown when the settings cannot be opened.
  ///
  /// In en, this message translates to:
  /// **'This phone has no usage access settings.'**
  String get deviceUsageSettingsMissing;

  /// Outdated consent.
  ///
  /// In en, this message translates to:
  /// **'The consent text changed. Allow again to continue measuring.'**
  String get deviceUsageConsentOutdated;

  /// Time of the last successful collection.
  ///
  /// In en, this message translates to:
  /// **'Last measured: {time}'**
  String deviceUsageLastRun(String time);

  /// No collection yet.
  ///
  /// In en, this message translates to:
  /// **'Not measured yet'**
  String get deviceUsageLastRunNever;

  /// Counts of stored buckets.
  ///
  /// In en, this message translates to:
  /// **'Half hours measured: {measured}. Not measured: {missing}.'**
  String deviceUsageSummary(int measured, int missing);

  /// Last collection failed.
  ///
  /// In en, this message translates to:
  /// **'The last reading failed. FlowWave tries again later.'**
  String get deviceUsageLastError;

  /// Collects now.
  ///
  /// In en, this message translates to:
  /// **'Update now'**
  String get deviceUsageUpdateNow;

  /// After collecting.
  ///
  /// In en, this message translates to:
  /// **'Updated.'**
  String get deviceUsageUpdated;

  /// Collection failed.
  ///
  /// In en, this message translates to:
  /// **'Could not read usage data. Try again later.'**
  String get deviceUsageUpdateFailed;

  /// Withdraws the consent.
  ///
  /// In en, this message translates to:
  /// **'Stop measuring'**
  String get deviceUsageStop;

  /// Withdrawal dialog title.
  ///
  /// In en, this message translates to:
  /// **'Stop measuring phone usage?'**
  String get deviceUsageStopTitle;

  /// Withdrawal dialog text.
  ///
  /// In en, this message translates to:
  /// **'FlowWave stops measuring and withdraws your consent. Usage access stays on in Android until you switch it off there.'**
  String get deviceUsageStopBody;

  /// Option in the withdrawal dialog.
  ///
  /// In en, this message translates to:
  /// **'Also delete the measured data on this phone and on the server'**
  String get deviceUsageStopDelete;

  /// After withdrawal.
  ///
  /// In en, this message translates to:
  /// **'Measuring stopped.'**
  String get deviceUsageStopped;

  /// After withdrawal with deletion.
  ///
  /// In en, this message translates to:
  /// **'Measuring stopped and the data deleted.'**
  String get deviceUsageStoppedDeleted;

  /// Opens settings to remove the permission.
  ///
  /// In en, this message translates to:
  /// **'Switch off usage access in Android'**
  String get deviceUsageRemoveAccess;

  /// Cancel button.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get deviceUsageCancel;

  /// Disclaimer.
  ///
  /// In en, this message translates to:
  /// **'FlowWave is not a medical device. Phone usage is one rhythm input, not a diagnosis.'**
  String get deviceUsageNotMedical;

  /// Sync state and result while offline.
  ///
  /// In en, this message translates to:
  /// **'Waiting for a network connection. FlowWave syncs as soon as you are online again.'**
  String get syncWaitingForNetwork;

  /// Heading above the sync status per data category.
  ///
  /// In en, this message translates to:
  /// **'Upload state per kind of data'**
  String get syncCategoriesHint;

  /// Data category in the sync status.
  ///
  /// In en, this message translates to:
  /// **'Consent decisions'**
  String get syncCategoryConsents;

  /// Data category in the sync status.
  ///
  /// In en, this message translates to:
  /// **'Check-ins'**
  String get syncCategoryCheckIns;

  /// Data category in the sync status.
  ///
  /// In en, this message translates to:
  /// **'Lifestyle events'**
  String get syncCategoryLifeEvents;

  /// Data category in the sync status.
  ///
  /// In en, this message translates to:
  /// **'Health Connect data'**
  String get syncCategoryHealthData;

  /// Data category in the sync status.
  ///
  /// In en, this message translates to:
  /// **'Phone usage'**
  String get syncCategoryDeviceUsage;

  /// Sync status of a data category.
  ///
  /// In en, this message translates to:
  /// **'Up to date'**
  String get syncConditionUpToDate;

  /// Sync status of a data category with the time of the last successful upload.
  ///
  /// In en, this message translates to:
  /// **'Up to date. Last upload: {time}'**
  String syncConditionUpToDateSince(String time);

  /// Sync status of a data category.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 change is being uploaded.} other{{count} changes are being uploaded.}}'**
  String syncConditionWaiting(int count);

  /// Sync status of a data category.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 change is waiting for a network connection.} other{{count} changes are waiting for a network connection.}}'**
  String syncConditionWaitingForNetwork(int count);

  /// Sync status of a data category after a temporary failure.
  ///
  /// In en, this message translates to:
  /// **'Upload failed. FlowWave tries again at {time}.'**
  String syncConditionRetrying(String time);

  /// Sync status of a data category after the session ended.
  ///
  /// In en, this message translates to:
  /// **'Waiting until you sign in again.'**
  String get syncConditionNeedsSignIn;

  /// Sync status of a data category.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{The server refused 1 change.} other{The server refused {count} changes.}}'**
  String syncConditionRefused(int count);

  /// Sync status of a data category with dead-letter operations.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 change could not be uploaded after several tries. Automatic retries stopped.} other{{count} changes could not be uploaded after several tries. Automatic retries stopped.}}'**
  String syncConditionFailed(int count);

  /// Sends refused or stopped changes of one data category again.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get syncTryAgain;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'pl'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'pl':
      return AppLocalizationsPl();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
