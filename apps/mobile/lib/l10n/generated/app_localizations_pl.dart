// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Polish (`pl`).
class AppLocalizationsPl extends AppLocalizations {
  AppLocalizationsPl([String locale = 'pl']) : super(locale);

  @override
  String get appTitle => 'FlowWave';

  @override
  String get disclaimer =>
      'FlowWave pokazuje osobiste szacunki rytmu na podstawie danych, które zdecydujesz się udostępnić. Nie są to oceny medyczne ani diagnozy.';

  @override
  String get actionContinue => 'Dalej';

  @override
  String get actionNext => 'Następna';

  @override
  String get actionCancel => 'Anuluj';

  @override
  String get actionRetry => 'Spróbuj ponownie';

  @override
  String get actionDelete => 'Usuń';

  @override
  String get splashLoading => 'Przygotowuję FlowWave…';

  @override
  String get startupFailedTitle => 'Nie udało się uruchomić FlowWave';

  @override
  String get startupFailedBody =>
      'Coś poszło nie tak podczas otwierania danych zapisanych na tym telefonie.';

  @override
  String get startupKeyLostTitle =>
      'Nie można odczytać danych na tym telefonie';

  @override
  String get startupKeyLostBody =>
      'Brakuje klucza, który chroni dane FlowWave na tym telefonie, więc nie da się ich odszyfrować. To, co zostało zsynchronizowane z kontem, wróci po ponownym zalogowaniu. To, czego nigdy nie zsynchronizowano, przepadło.';

  @override
  String get startupEncryptionUnavailableBody =>
      'Ten telefon nie potrafi zaszyfrować danych FlowWave. FlowWave nigdy nie zapisuje danych bez szyfrowania, więc nie może się uruchomić.';

  @override
  String get startupResetAction => 'Wyczyść dane na tym telefonie';

  @override
  String get startupResetConfirmBody =>
      'To usunie nieczytelne dane z tego telefonu i uruchomi FlowWave od początku.';

  @override
  String get privacyIntroTitle => 'Twoje dane należą do Ciebie';

  @override
  String get privacyIntroLead =>
      'FlowWave pomaga zauważyć Twój rytm energii i skupienia. Oto jak traktuje Twoje dane.';

  @override
  String get privacyIntroLocal =>
      'Wszystko trafia najpierw, w postaci zaszyfrowanej, na ten telefon. FlowWave działa bez konta i bez internetu.';

  @override
  String get privacyIntroConsent =>
      'Nic nie jest odczytywane z innych aplikacji ani urządzeń, dopóki tego nie włączysz. W każdej chwili możesz zmienić zdanie.';

  @override
  String get privacyIntroNoContent =>
      'FlowWave nigdy nie zbiera tego, co piszesz, czytasz lub tworzysz: żadnych wiadomości, adresów stron, tytułów okien, nazw plików ani naciśnięć klawiszy.';

  @override
  String get privacyIntroNotMedical =>
      'FlowWave nie jest aplikacją medyczną. Jej szacunki nie są diagnozami i nie zastępują porady specjalisty.';

  @override
  String get privacyIntroAccount =>
      'Konto jest opcjonalne. Z kontem masz kopię zapasową danych i w każdej chwili możesz usunąć konto razem z danymi.';

  @override
  String get consentTitle => 'Wybierz, czego FlowWave może używać';

  @override
  String get consentLead =>
      'Wszystko jest wyłączone, dopóki tego nie włączysz. Na razie nic nie jest zbierane: każda funkcja użyje swoich danych dopiero wtedy, gdy pojawi się w aplikacji.';

  @override
  String get consentHealthTitle => 'Dane zdrowotne z Health Connect';

  @override
  String get consentHealthBody =>
      'Sen, kroki i tętno do szacowania Twojego rytmu. Import pojawi się w jednej z kolejnych wersji.';

  @override
  String get consentDeviceUsageTitle => 'Wzorce korzystania z telefonu';

  @override
  String get consentDeviceUsageBody =>
      'Czas w poszczególnych kategoriach aplikacji, nigdy treść ani nazwy aplikacji. Pojawi się w jednej z kolejnych wersji.';

  @override
  String get consentNotificationsTitle => 'Przypomnienia';

  @override
  String get consentNotificationsBody =>
      'Delikatne przypomnienia o check-inie w wybranych przez Ciebie porach.';

  @override
  String get consentAnalyticsTitle => 'Anonimowe statystyki użycia';

  @override
  String get consentAnalyticsBody =>
      'Pomagają ulepszać FlowWave. Nigdy nie zawierają wartości zdrowotnych.';

  @override
  String get consentScopesLabel => 'Rodzaje danych';

  @override
  String get consentScopeSleepDuration => 'Długość snu';

  @override
  String get consentScopeSteps => 'Kroki';

  @override
  String get consentScopeHeartRate => 'Tętno';

  @override
  String get consentScopeRestingHeartRate => 'Tętno spoczynkowe';

  @override
  String get consentOutdated =>
      'Opis zmienił się od czasu Twojej zgody. Włącz ponownie, aby zgodzić się na nową wersję.';

  @override
  String get consentChangeLater =>
      'Te wybory możesz zmienić w każdej chwili w Ustawieniach, w sekcji Dane i prywatność.';

  @override
  String get consentStatusOn => 'Włączone';

  @override
  String get consentStatusOff => 'Wyłączone';

  @override
  String get onboardingCheckInTitle => 'Krótkie check-iny';

  @override
  String get onboardingCheckInBody =>
      'Powiedz FlowWave, jak czujesz swoją energię i skupienie, w kilku dotknięciach.';

  @override
  String get onboardingRhythmTitle => 'Twój rytm z wyjaśnieniem';

  @override
  String get onboardingRhythmBody =>
      'FlowWave szuka wzorców w Twoich check-inach i pokazuje, na jakich danych opiera się każdy szacunek.';

  @override
  String get onboardingOfflineTitle => 'Działa offline';

  @override
  String get onboardingOfflineBody =>
      'Korzystaj z FlowWave bez konta. Załóż je, jeśli chcesz mieć kopię zapasową i dostęp na innych urządzeniach.';

  @override
  String onboardingPageLabel(int current, int total) {
    return 'Strona $current z $total';
  }

  @override
  String get onboardingCreateAccount => 'Załóż konto';

  @override
  String get onboardingSignIn => 'Mam już konto';

  @override
  String get onboardingWithoutAccount => 'Kontynuuj bez konta';

  @override
  String get accountsUnavailable =>
      'Konta nie są dostępne w tej wersji. Twoje dane zostają na tym telefonie.';

  @override
  String get loginTitle => 'Zaloguj się';

  @override
  String get registerTitle => 'Załóż konto';

  @override
  String get fieldEmail => 'E-mail';

  @override
  String get fieldPassword => 'Hasło';

  @override
  String get fieldPasswordRepeat => 'Powtórz hasło';

  @override
  String get passwordHint =>
      'Co najmniej 12 znaków. Dobrze sprawdza się krótkie zdanie.';

  @override
  String get showPassword => 'Pokaż hasło';

  @override
  String get hidePassword => 'Ukryj hasło';

  @override
  String get validationEmail => 'Wpisz poprawny adres e-mail.';

  @override
  String get validationPasswordRequired => 'Wpisz hasło.';

  @override
  String get validationPasswordLength => 'Użyj od 12 do 128 znaków.';

  @override
  String get validationPasswordMismatch => 'Hasła nie są takie same.';

  @override
  String get loginAction => 'Zaloguj się';

  @override
  String get registerAction => 'Załóż konto';

  @override
  String get loginToRegister => 'Nie masz konta? Załóż je';

  @override
  String get registerToLogin => 'Masz już konto? Zaloguj się';

  @override
  String registerTimeZoneNote(String zone) {
    return 'Twoja strefa czasowa ($zone) zostanie zapisana z kontem, aby godziny były pokazywane tam, gdzie coś się wydarzyło.';
  }

  @override
  String get registerEmailNote =>
      'Twój e-mail służy wyłącznie do logowania. FlowWave nie wysyła reklam.';

  @override
  String get errorNetwork =>
      'Brak połączenia z serwerem FlowWave. Twoje dane są bezpieczne na tym telefonie; spróbuj później.';

  @override
  String get errorNotConfigured =>
      'Ta wersja FlowWave nie ma skonfigurowanego serwera.';

  @override
  String get errorNotSignedIn =>
      'Wylogowano Cię. Zaloguj się, aby dalej synchronizować dane.';

  @override
  String get errorInvalidCredentials => 'Nieprawidłowy e-mail lub hasło.';

  @override
  String get errorSessionEnded => 'Twoja sesja wygasła. Zaloguj się ponownie.';

  @override
  String get errorWrongPassword => 'Nieprawidłowe hasło.';

  @override
  String get errorForbidden => 'Ta czynność jest niedozwolona.';

  @override
  String get errorConsentRequired => 'To wymaga najpierw Twojej zgody.';

  @override
  String get errorValidation =>
      'Niektóre dane są nieprawidłowe. Sprawdź je i spróbuj ponownie.';

  @override
  String get errorEmailTaken => 'Konto z tym adresem e-mail już istnieje.';

  @override
  String get errorConflict => 'Ta zmiana jest sprzeczna z danymi na serwerze.';

  @override
  String get errorNotFound => 'Nie znaleziono.';

  @override
  String get errorRateLimited =>
      'Zbyt wiele prób. Odczekaj chwilę i spróbuj ponownie.';

  @override
  String get errorServer => 'Serwer ma problem. Spróbuj później.';

  @override
  String get errorStorage => 'Nie udało się zapisać danych na tym telefonie.';

  @override
  String get errorUnknown => 'Coś poszło nie tak. Spróbuj ponownie.';

  @override
  String get navToday => 'Dziś';

  @override
  String get navCheckIn => 'Check-in';

  @override
  String get navTimeline => 'Oś czasu';

  @override
  String get navInsights => 'Wnioski';

  @override
  String get openSettings => 'Ustawienia';

  @override
  String get comingLater => 'Pojawi się w jednej z kolejnych wersji';

  @override
  String get todayPlaceholder =>
      'Tutaj zobaczysz swój dzień w skrócie: check-iny i szacunek rytmu energii i skupienia wraz z jego uzasadnieniem.';

  @override
  String get timelinePlaceholder =>
      'Tutaj pojawią się po kolei Twoje check-iny i zsynchronizowane dane, w czasie lokalnym miejsca, w którym się wydarzyły.';

  @override
  String get insightsPlaceholder =>
      'Tutaj pojawią się wzorce Twojego rytmu, gdy zbierze się wystarczająco dużo danych, zawsze z czynnikami, na których się opierają.';

  @override
  String get settingsTitle => 'Ustawienia';

  @override
  String get settingsAppearance => 'Wygląd';

  @override
  String get settingsTheme => 'Motyw';

  @override
  String get themeSystem => 'Systemowy';

  @override
  String get themeLight => 'Jasny';

  @override
  String get themeDark => 'Ciemny';

  @override
  String get settingsLanguage => 'Język';

  @override
  String get languageSystem => 'Systemowy';

  @override
  String get languageEnglish => 'English';

  @override
  String get languagePolish => 'Polski';

  @override
  String get settingsAccount => 'Konto';

  @override
  String get accountSignedIn =>
      'Zalogowano. Dane synchronizują się, gdy masz internet.';

  @override
  String get accountSignedOut =>
      'Nie zalogowano. Dane są zapisane tylko na tym telefonie.';

  @override
  String get accountSignIn => 'Zaloguj się';

  @override
  String get accountCreate => 'Załóż konto';

  @override
  String get accountSignOut => 'Wyloguj się';

  @override
  String get accountSignOutAll => 'Wyloguj się na wszystkich urządzeniach';

  @override
  String get signOutDialogTitle => 'Wylogować się?';

  @override
  String get signOutDialogBody =>
      'Wylogowanie usuwa dane konta z tego telefonu. Twoje preferencje zostają.';

  @override
  String signOutPendingWarning(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count zmiany nie zostały jeszcze wysłane i przepadną.',
      many: '$count zmian nie zostało jeszcze wysłanych i przepadnie.',
      few: '$count zmiany nie zostały jeszcze wysłane i przepadną.',
      one: '1 zmiana nie została jeszcze wysłana i przepadnie.',
    );
    return '$_temp0';
  }

  @override
  String get settingsDataPrivacy => 'Dane i prywatność';

  @override
  String get settingsDataPrivacySubtitle =>
      'Zgody, synchronizacja i usuwanie danych';

  @override
  String get settingsAbout => 'O aplikacji';

  @override
  String get dataPrivacyTitle => 'Dane i prywatność';

  @override
  String get dataPrivacyConsents => 'Zgody';

  @override
  String get dataPrivacyOnPhone => 'Na tym telefonie';

  @override
  String get dataPrivacyOnPhoneBody =>
      'Dane FlowWave są zapisane na tym telefonie w postaci zaszyfrowanej i nie trafiają do kopii zapasowych w chmurze.';

  @override
  String dataPrivacyConsentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count zapisanej decyzji o zgodach',
      many: '$count zapisanych decyzji o zgodach',
      few: '$count zapisane decyzje o zgodach',
      one: '1 zapisana decyzja o zgodzie',
      zero: 'Brak zapisanych decyzji o zgodach',
    );
    return '$_temp0';
  }

  @override
  String get dataPrivacySync => 'Synchronizacja';

  @override
  String get syncOff =>
      'Synchronizacja jest wyłączona. Zaloguj się, aby mieć kopię zapasową danych.';

  @override
  String syncPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count zmiany czekają na wysłanie.',
      many: '$count zmian czeka na wysłanie.',
      few: '$count zmiany czekają na wysłanie.',
      one: '1 zmiana czeka na wysłanie.',
      zero: 'Wszystko zostało wysłane.',
    );
    return '$_temp0';
  }

  @override
  String syncRejected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Serwer odrzucił $count zmiany. Nie zostaną ponowione.',
      many: 'Serwer odrzucił $count zmian. Nie zostaną ponowione.',
      few: 'Serwer odrzucił $count zmiany. Nie zostaną ponowione.',
      one: 'Serwer odrzucił 1 zmianę. Nie zostanie ponowiona.',
    );
    return '$_temp0';
  }

  @override
  String get syncNow => 'Synchronizuj teraz';

  @override
  String get syncDone => 'Synchronizacja zakończona.';

  @override
  String get syncWillRetry =>
      'Nie udało się teraz zsynchronizować. FlowWave spróbuje ponownie później.';

  @override
  String get deleteLocalTitle => 'Usuń dane z tego telefonu';

  @override
  String get deleteLocalBodySignedIn =>
      'Usuwa wszystko, co FlowWave zapisała na tym telefonie, i wylogowuje Cię. Konto i zsynchronizowane dane zostają na serwerze.';

  @override
  String get deleteLocalBodySignedOut =>
      'Usuwa wszystko, co FlowWave zapisała na tym telefonie. Tej operacji nie można cofnąć.';

  @override
  String get deleteAccountTitle => 'Usuń konto';

  @override
  String get deleteAccountBody =>
      'Od razu usuwa Twoje konto i wszystkie jego dane z serwera, a potem z tego telefonu. Tej operacji nie można cofnąć.';

  @override
  String get deleteAccountPasswordPrompt => 'Wpisz hasło, aby potwierdzić.';

  @override
  String get deleteAccountDone => 'Twoje konto zostało usunięte.';

  @override
  String get checkInStart => 'Zrób check-in';

  @override
  String get checkInNew => 'Nowy check-in';

  @override
  String get checkInFormTitle => 'Check-in';

  @override
  String get checkInEditTitle => 'Edycja check-inu';

  @override
  String get checkInIntro => 'Jak się teraz czujesz? Wybierz trzy liczby.';

  @override
  String get checkInEnergy => 'Energia';

  @override
  String get checkInEnergyLow => 'wyczerpanie';

  @override
  String get checkInEnergyHigh => 'pełnia energii';

  @override
  String get checkInFocus => 'Skupienie';

  @override
  String get checkInFocusLow => 'rozproszenie';

  @override
  String get checkInFocusHigh => 'pełne skupienie';

  @override
  String get checkInOverload => 'Przeciążenie';

  @override
  String get checkInOverloadLow => 'spokój';

  @override
  String get checkInOverloadHigh => 'przytłoczenie';

  @override
  String get checkInMood => 'Nastrój';

  @override
  String get checkInMoodLow => 'bardzo słaby';

  @override
  String get checkInMoodHigh => 'bardzo dobry';

  @override
  String get checkInSleepiness => 'Senność';

  @override
  String get checkInSleepinessLow => 'pełna czujność';

  @override
  String get checkInSleepinessHigh => 'duża senność';

  @override
  String get checkInStress => 'Stres';

  @override
  String get checkInStressLow => 'brak';

  @override
  String get checkInStressHigh => 'bardzo duży';

  @override
  String checkInScaleValue(String scale, int value, int max) {
    return '$scale: $value z $max';
  }

  @override
  String checkInScaleValueAnchor(
    String scale,
    int value,
    int max,
    String anchor,
  ) {
    return '$scale: $value z $max, $anchor';
  }

  @override
  String get checkInOptionalClearHint =>
      'Dotknij wybranej liczby ponownie, aby ją wyczyścić.';

  @override
  String get checkInMore => 'Więcej (opcjonalnie)';

  @override
  String get checkInMoreHint => 'Nastrój, senność, stres i notatka';

  @override
  String get checkInNote => 'Notatka';

  @override
  String get checkInNoteHelper =>
      'Tylko dla Ciebie. Nie wpisuj nazwisk ani nazw leków.';

  @override
  String checkInNoteCounter(int count, int max) {
    return '$count/$max';
  }

  @override
  String get checkInSave => 'Zapisz';

  @override
  String get checkInSaveHint =>
      'Aby zapisać, wybierz energię, skupienie i przeciążenie.';

  @override
  String get checkInSaved => 'Check-in zapisany.';

  @override
  String get checkInUpdated => 'Zmiany zapisane.';

  @override
  String get checkInUnchanged => 'Bez zmian.';

  @override
  String get checkInEdit => 'Edytuj';

  @override
  String checkInEditableUntil(String time) {
    return 'Możesz go zmienić do $time.';
  }

  @override
  String checkInEditingRecent(String time) {
    return 'Check-in z $time jest jeszcze otwarty. Zapisanie zaktualizuje go zamiast dodawać kolejny.';
  }

  @override
  String get checkInWindowClosed =>
      'Tego check-inu nie można już zmienić: zmiany są możliwe przez 15 minut.';

  @override
  String get checkInNotFound => 'Ten check-in już nie istnieje.';

  @override
  String get checkInRecent => 'Ostatnie check-iny';

  @override
  String get checkInHistoryEmpty =>
      'Nie ma jeszcze check-inów. Pierwszy zajmie kilka sekund.';

  @override
  String checkInSummary(int energy, int focus, int overload) {
    return 'Energia $energy · Skupienie $focus · Przeciążenie $overload';
  }

  @override
  String get checkInWaitingForUpload => 'Czeka na wysłanie';

  @override
  String get checkInUploaded => 'Wysłany';

  @override
  String todayLastCheckIn(String time) {
    return 'Ostatni check-in: $time';
  }

  @override
  String get todayNoCheckIn => 'Dziś nie było jeszcze check-inu.';

  @override
  String get settingsReminders => 'Przypomnienia o check-inie';

  @override
  String get remindersToggle => 'Przypominaj o check-inie';

  @override
  String remindersToggleSubtitle(int max) {
    return 'Do $max razy dziennie. Android może pokazać przypomnienie kilka minut później, aby oszczędzać baterię.';
  }

  @override
  String get remindersPaused =>
      'Wstrzymane: zgoda na powiadomienia została wycofana.';

  @override
  String reminderTime(String time) {
    return 'Przypomnienie o $time';
  }

  @override
  String get reminderChangeTime => 'Dotknij, aby zmienić godzinę';

  @override
  String reminderRemove(String time) {
    return 'Usuń przypomnienie o $time';
  }

  @override
  String get reminderAdd => 'Dodaj godzinę przypomnienia';

  @override
  String get remindersConsentTitle => 'Włączyć przypomnienia?';

  @override
  String get remindersConsentBody =>
      'FlowWave pokaże powiadomienie ze stałym tekstem o wybranych przez Ciebie godzinach. Powiadomienie nigdy nie zawiera Twoich danych. Zgodę możesz wycofać w sekcji Dane i prywatność.';

  @override
  String get remindersConsentAccept => 'Zezwól na przypomnienia';

  @override
  String get remindersPermissionDenied =>
      'Powiadomienia FlowWave są zablokowane w ustawieniach Androida.';

  @override
  String get remindersUnavailable =>
      'Przypomnienia nie są dostępne na tym urządzeniu.';

  @override
  String get remindersScheduleFailed =>
      'Nie udało się ustawić przypomnień. FlowWave spróbuje ponownie.';

  @override
  String get reminderNotificationTitle => 'Czas na check-in';

  @override
  String get reminderNotificationBody =>
      'Jak się teraz czujesz? To zajmie kilka sekund.';

  @override
  String get reminderChannelName => 'Przypomnienia o check-inie';

  @override
  String get reminderChannelDescription =>
      'Przypomnienia o godzinach wybranych w FlowWave.';

  @override
  String get quickLogTitle => 'Szybki wpis';

  @override
  String get quickLogHint =>
      'Dwa dotknięcia: co, a potem jakie. Czas to teraz.';

  @override
  String get quickLogRecent => 'Ostatnie';

  @override
  String quickLogAgain(String event) {
    return 'Zapisz ponownie: $event';
  }

  @override
  String get lifeEventTypeMeal => 'Posiłek';

  @override
  String get lifeEventTypeCaffeine => 'Kofeina';

  @override
  String get lifeEventTypeExercise => 'Ruch';

  @override
  String get lifeEventTypeRest => 'Odpoczynek';

  @override
  String get lifeEventTypeFocus => 'Sesja skupienia';

  @override
  String get lifeEventMealSmall => 'Lekki posiłek';

  @override
  String get lifeEventMealMedium => 'Normalny posiłek';

  @override
  String get lifeEventMealLarge => 'Ciężki posiłek';

  @override
  String get lifeEventCoffee => 'Kawa';

  @override
  String get lifeEventTea => 'Herbata';

  @override
  String get lifeEventEnergyDrink => 'Napój energetyczny';

  @override
  String get lifeEventOtherCaffeine => 'Inny napój z kofeiną';

  @override
  String get lifeEventExerciseLight => 'Lekki ruch';

  @override
  String get lifeEventExerciseModerate => 'Umiarkowany ruch';

  @override
  String get lifeEventExerciseHard => 'Intensywny ruch';

  @override
  String get lifeEventShortBreak => 'Krótka przerwa';

  @override
  String get lifeEventWalk => 'Spacer';

  @override
  String get lifeEventNap => 'Drzemka';

  @override
  String get lifeEventScreenFree => 'Odpoczynek bez ekranu';

  @override
  String get lifeEventAmount => 'Ilość (opcjonalnie)';

  @override
  String get lifeEventAmountSmall => 'Mała';

  @override
  String get lifeEventAmountMedium => 'Średnia';

  @override
  String get lifeEventAmountLarge => 'Duża';

  @override
  String get lifeEventAmountNotGiven => 'Nie podano';

  @override
  String lifeEventMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get lifeEventSheetMeal => 'Jak duży był posiłek?';

  @override
  String get lifeEventSheetCaffeine => 'Jaki napój z kofeiną?';

  @override
  String get lifeEventSheetExercise => 'Jak intensywny był ruch?';

  @override
  String get lifeEventSheetRest => 'Jaki odpoczynek?';

  @override
  String get lifeEventSheetDurationHint =>
      'Zapisane jako właśnie zakończone. Czas i długość możesz zmienić później.';

  @override
  String lifeEventLogged(String event) {
    return 'Zapisano: $event';
  }

  @override
  String lifeEventDeleted(String event) {
    return 'Usunięto: $event';
  }

  @override
  String get lifeEventUndo => 'Cofnij';

  @override
  String get focusStart => 'Zacznij sesję skupienia';

  @override
  String get focusStop => 'Zakończ sesję skupienia';

  @override
  String focusRunningSince(String time) {
    return 'Sesja skupienia od $time';
  }

  @override
  String get focusStarted => 'Sesja skupienia rozpoczęta.';

  @override
  String focusStopped(String duration) {
    return 'Sesja skupienia zapisana: $duration.';
  }

  @override
  String get todayEventsTitle => 'Dzisiejsze wpisy';

  @override
  String get todayEventsEmpty => 'Dziś nic jeszcze nie zapisano.';

  @override
  String get lifeEventRunning => 'w toku';

  @override
  String get lifeEventEditTitle => 'Edytuj wpis';

  @override
  String get lifeEventTime => 'Godzina';

  @override
  String get lifeEventFinishedAt => 'Zakończono o';

  @override
  String get lifeEventStartedAt => 'Rozpoczęto o';

  @override
  String get lifeEventEndedAt => 'Zakończono o';

  @override
  String lifeEventChangeDate(String date) {
    return 'Zmień datę, teraz $date';
  }

  @override
  String lifeEventChangeTime(String time) {
    return 'Zmień godzinę, teraz $time';
  }

  @override
  String get lifeEventDuration => 'Czas trwania';

  @override
  String get lifeEventShorter => 'Krócej o 5 minut';

  @override
  String get lifeEventLonger => 'Dłużej o 5 minut';

  @override
  String get lifeEventSave => 'Zapisz';

  @override
  String get lifeEventDelete => 'Usuń';

  @override
  String get lifeEventUpdated => 'Zmiany zapisane.';

  @override
  String get lifeEventUnchanged => 'Nic się nie zmieniło.';

  @override
  String get lifeEventNotFound => 'Ten wpis już nie istnieje.';

  @override
  String get lifeEventInFuture => 'Czas nie może być w przyszłości.';

  @override
  String get lifeEventInvalidEnd =>
      'Koniec musi być po początku i w dozwolonym czasie trwania.';
}
