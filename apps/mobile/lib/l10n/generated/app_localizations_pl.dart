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
      'Sen, kroki, tętno i ćwiczenia z Health Connect do szacowania Twojego rytmu. Odczytywane dopiero, gdy pozwolisz na każdy rodzaj także w Health Connect.';

  @override
  String get consentDeviceUsageTitle => 'Wzorce korzystania z telefonu';

  @override
  String get consentDeviceUsageBody =>
      'Czas ekranu, odblokowania, przełączenia i czas w kategoriach aplikacji w półgodzinnych przedziałach. Nigdy nazwy aplikacji, treści, adresy ani wpisywany tekst.';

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
  String get consentScopeSleepDuration => 'Sen i fazy snu';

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
      other:
          '$count zmiany zostały odrzucone lub wstrzymane. Nie są ponawiane automatycznie.',
      many:
          '$count zmian zostało odrzuconych lub wstrzymanych. Nie są ponawiane automatycznie.',
      few:
          '$count zmiany zostały odrzucone lub wstrzymane. Nie są ponawiane automatycznie.',
      one: '1 zmiana została odrzucona lub wstrzymana. Nie jest ponawiana automatycznie.',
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

  @override
  String get lifeEventTypeSleep => 'Sen';

  @override
  String get sleepNewTitle => 'Ostatni sen';

  @override
  String get sleepWentToBed => 'Położenie się spać';

  @override
  String get sleepWokeUp => 'Pobudka';

  @override
  String get sleepInvalidLength => 'Sen musi trwać od 30 minut do 18 godzin.';

  @override
  String get consentScopeExerciseSessions => 'Sesje ćwiczeń';

  @override
  String get settingsHealthConnectSubtitle =>
      'Odczyt kroków, tętna, snu i ćwiczeń z opaski';

  @override
  String get healthConnectTitle => 'Health Connect';

  @override
  String get healthIntro =>
      'FlowWave może odczytywać dane, które opaska lub telefon zapisują w Health Connect, na przykład Mi Fitness. Tylko odczytuje, nigdy nie zapisuje, i tylko rodzaje, na które pozwolisz.';

  @override
  String get healthNotInstalled => 'Health Connect nie jest zainstalowane';

  @override
  String get healthNotInstalledBody =>
      'Zainstaluj Health Connect z Google Play, aby importować dane z opaski.';

  @override
  String get healthInstall => 'Zainstaluj Health Connect';

  @override
  String get healthUpdateRequired => 'Health Connect wymaga aktualizacji';

  @override
  String get healthUpdateRequiredBody =>
      'Zainstalowana wersja Health Connect jest za stara dla FlowWave.';

  @override
  String get healthUpdate => 'Zaktualizuj Health Connect';

  @override
  String get healthStoreMissing =>
      'Nie udało się otworzyć Health Connect na tym telefonie.';

  @override
  String get healthStatusConnected => 'Połączono';

  @override
  String get healthStatusNotConnected => 'Nie połączono';

  @override
  String healthLastSync(String time) {
    return 'Ostatnia udana synchronizacja: $time';
  }

  @override
  String get healthLastSyncNever => 'Jeszcze nie zsynchronizowano';

  @override
  String get healthConsentOutdated =>
      'Treść zgody się zmieniła. Połącz ponownie, aby potwierdzić, co FlowWave może odczytywać.';

  @override
  String get healthConnect => 'Połącz';

  @override
  String get healthChooseTypes => 'Wybierz rodzaje danych';

  @override
  String get healthSyncNow => 'Synchronizuj teraz';

  @override
  String get healthManagePermissions =>
      'Zarządzaj uprawnieniami w Health Connect';

  @override
  String get healthImportHistory => 'Importuj starszą historię (do 90 dni)';

  @override
  String get healthHistoryImported => 'Zaimportowano starszą historię.';

  @override
  String get healthHistoryNotAllowed =>
      'Starsza historia nie została dozwolona w Health Connect.';

  @override
  String get healthDisconnect => 'Rozłącz';

  @override
  String get healthDisconnectTitle => 'Rozłączyć Health Connect?';

  @override
  String get healthDisconnectBody =>
      'FlowWave przestanie odczytywać dane, wycofa Twoją zgodę i poprosi Health Connect o usunięcie uprawnień.';

  @override
  String get healthDisconnectDelete =>
      'Usuń też zaimportowane dane na tym telefonie i na serwerze';

  @override
  String get healthCancel => 'Anuluj';

  @override
  String get healthDisconnected =>
      'Rozłączono. Zaimportowane dane zostały zachowane.';

  @override
  String get healthDisconnectedDeleted =>
      'Rozłączono i usunięto zaimportowane dane.';

  @override
  String get healthConnected => 'Połączono. Pierwszy import został wykonany.';

  @override
  String get healthNothingAllowed =>
      'Nie dozwolono żadnego rodzaju danych, więc nic nie jest odczytywane.';

  @override
  String healthSyncDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Zaimportowano $count zmiany.',
      many: 'Zaimportowano $count zmian.',
      few: 'Zaimportowano $count zmiany.',
      one: 'Zaimportowano 1 zmianę.',
      zero: 'Dane są aktualne.',
    );
    return '$_temp0';
  }

  @override
  String healthRevokedNotice(String types) {
    return 'Wyłączone w Health Connect, nie są już odczytywane: $types';
  }

  @override
  String get healthErrorPermission =>
      'Health Connect odmówiło dostępu. Sprawdź uprawnienia.';

  @override
  String get healthErrorRateLimited =>
      'Health Connect poprosiło FlowWave o odczekanie. Spróbuj później.';

  @override
  String get healthErrorUnavailable => 'Health Connect jest teraz niedostępne.';

  @override
  String healthErrorOther(String code) {
    return 'Import się nie udał ($code).';
  }

  @override
  String get healthMetricsTitle => 'Rodzaje danych';

  @override
  String get healthMetricUnavailable => 'Health Connect jest niedostępne';

  @override
  String get healthMetricSwitchedOff => 'Wyłączone w Health Connect';

  @override
  String get healthMetricNotAllowed => 'Niedozwolone we FlowWave';

  @override
  String get healthMetricNoData =>
      'Odczytywane · brak danych w zaimportowanym okresie';

  @override
  String healthMetricLatest(String day, String sources) {
    return 'Odczytywane · najnowsze dane $day z $sources';
  }

  @override
  String get healthMetricNotUsed => 'Jeszcze nieużywane przez FlowWave';

  @override
  String get healthMetricActiveCalories => 'Aktywne kalorie';

  @override
  String get healthMetricTotalCalories => 'Kalorie łącznie';

  @override
  String get healthMetricDistance => 'Dystans';

  @override
  String get healthMetricHrv => 'Zmienność rytmu serca';

  @override
  String get healthMetricOxygenSaturation => 'Saturacja tlenem';

  @override
  String get healthNotMedical =>
      'FlowWave nie jest wyrobem medycznym. Wartości z Health Connect nie służą do diagnozy.';

  @override
  String get healthConnectSheetTitle => 'Co odczytuje FlowWave';

  @override
  String get healthConnectSheetBody =>
      'Za chwilę Health Connect zapyta o każdy rodzaj danych. Możesz wyłączyć dowolny; FlowWave odczyta tylko to, na co pozwolisz.';

  @override
  String get healthConnectContinue => 'Przejdź do Health Connect';

  @override
  String get healthPurposeSteps =>
      'Sumy godzinowe, aby widzieć, kiedy byłeś aktywny.';

  @override
  String get healthPurposeHeartRate =>
      'Minimum, średnia i maksimum na 5 minut, jako jedno z wejść rytmu energii.';

  @override
  String get healthPurposeRestingHeartRate =>
      'Jedna wartość dziennie, aby porównywać dni z Twoim zwykłym poziomem.';

  @override
  String get healthPurposeSleep =>
      'Kiedy spałeś oraz, jeśli opaska je rejestruje, fazy snu.';

  @override
  String get healthPurposeExercise =>
      'Rodzaj, początek i koniec treningów. Tytuły, notatki i trasy nigdy nie są odczytywane.';

  @override
  String get healthRationaleTitle => 'Health Connect i Twoja prywatność';

  @override
  String get healthRationaleIntro =>
      'FlowWave szacuje Twój osobisty rytm energii i skupienia. Za Twoją zgodą odczytuje z Health Connect te rodzaje danych:';

  @override
  String get healthRationaleReadOnly =>
      'FlowWave tylko odczytuje. Nigdy niczego nie zapisuje ani nie zmienia w Health Connect.';

  @override
  String get healthRationaleOnPhone =>
      'Zaimportowane dane są przechowywane w zaszyfrowanej postaci na tym telefonie. Opuszczają telefon tylko po zalogowaniu, w celu synchronizacji z kontem FlowWave.';

  @override
  String get healthRationaleNotRead =>
      'Kalorie, dystans, zmienność rytmu serca i saturacja nie są odczytywane.';

  @override
  String get healthRationaleWithdraw =>
      'W każdej chwili możesz wyłączyć dowolny rodzaj danych w Health Connect lub rozłączyć się we FlowWave i usunąć zaimportowane dane.';

  @override
  String get healthDiagnosticsTitle => 'Diagnostyka Health Connect';

  @override
  String get healthDiagnosticsIntro =>
      'Do rozwiązywania problemów. Pokazuje stan importu bez żadnych wartości zdrowotnych.';

  @override
  String get healthDiagnosticsStatus => 'Stan';

  @override
  String get healthDiagnosticsAvailability => 'Health Connect';

  @override
  String get healthDiagnosticsAvailable => 'Dostępne';

  @override
  String get healthDiagnosticsBackground => 'Odczyt w tle obsługiwany';

  @override
  String get healthDiagnosticsHistory => 'Odczyt historii obsługiwany';

  @override
  String get healthDiagnosticsHistoryGranted =>
      'Uprawnienie do historii przyznane';

  @override
  String get healthDiagnosticsConsent => 'Zgoda we FlowWave';

  @override
  String get healthDiagnosticsPermission => 'Uprawnienie w Health Connect';

  @override
  String get healthDiagnosticsConsentScope => 'Dozwolone we FlowWave';

  @override
  String get healthDiagnosticsToken => 'Zapisany token zmian';

  @override
  String get healthDiagnosticsLastAttempt => 'Ostatnia próba';

  @override
  String get healthDiagnosticsLastSuccess => 'Ostatni sukces';

  @override
  String get healthDiagnosticsLastError => 'Ostatni błąd';

  @override
  String get healthDiagnosticsNoError => 'Brak';

  @override
  String get healthDiagnosticsStored => 'Zapisane rekordy';

  @override
  String get healthDiagnosticsWaiting => 'Czekające na wysłanie';

  @override
  String get healthDiagnosticsRejected => 'Odrzucone przez serwer';

  @override
  String get healthDiagnosticsSkipped =>
      'Pominięte jako poza zakresem (ostatni import)';

  @override
  String get healthReadAgain => 'Odczytaj wszystko ponownie';

  @override
  String get healthReadAgainHint =>
      'Ponownie odczytuje zaimportowany okres. Niezmienione rekordy są rozpoznawane i nie są wysyłane ponownie.';

  @override
  String get healthYes => 'Tak';

  @override
  String get healthNo => 'Nie';

  @override
  String get healthUnknown => 'Nieznane';

  @override
  String get healthNever => 'Nigdy';

  @override
  String get settingsDeviceUsageSubtitle =>
      'Czas ekranu, odblokowania i kategorie aplikacji';

  @override
  String get deviceUsageTitle => 'Korzystanie z telefonu';

  @override
  String get deviceUsageIntro =>
      'FlowWave może mierzyć, jak korzystasz z telefonu, jako jeden z sygnałów rytmu energii i skupienia: rozproszona uwaga i późne korzystanie z ekranu wpływają na wiele osób z ADHD.';

  @override
  String get deviceUsageMeasuredTitle => 'Co jest mierzone';

  @override
  String get deviceUsageMeasuredScreen =>
      'Czas aktywnego ekranu w każdym półgodzinnym przedziale';

  @override
  String get deviceUsageMeasuredUnlocks => 'Jak często odblokowujesz telefon';

  @override
  String get deviceUsageMeasuredSwitches =>
      'Jak często przełączasz się między aplikacjami';

  @override
  String get deviceUsageMeasuredCategories =>
      'Czas w kategoriach aplikacji, np. komunikacja, wideo lub praca. Aplikacje są przypisywane do kategorii na tym telefonie; ich nazwy nigdy nie są zapisywane ani wysyłane.';

  @override
  String get deviceUsageNeverTitle => 'Nigdy nie zbieramy';

  @override
  String get deviceUsageNeverBody =>
      'Adresów stron, tytułów stron i okien, treści powiadomień, wiadomości, plików, wpisywanego tekstu, zrzutów ekranu, schowka ani danych usług ułatwień dostępu.';

  @override
  String get deviceUsageHowTitle => 'Jak to działa';

  @override
  String get deviceUsageHowBody =>
      'Android poprosi o włączenie dostępu do danych o użyciu dla FlowWave w ustawieniach. FlowWave odczytuje wtedy zdarzenia co kilka godzin, tylko gdy bateria nie jest słaba, i sumuje je na tym telefonie. Czas bez dostępu jest oznaczany jako niezmierzony, nigdy jako zero. Możesz przestać w każdej chwili.';

  @override
  String get deviceUsageAllow => 'Zezwól i otwórz ustawienia';

  @override
  String get deviceUsageStatusOff => 'Nie mierzone';

  @override
  String get deviceUsageStatusOn => 'Pomiar włączony';

  @override
  String get deviceUsageStatusNoAccess =>
      'Dostęp do danych o użyciu jest wyłączony';

  @override
  String get deviceUsageNoAccessBody =>
      'Zezwolono na pomiar w FlowWave, ale dostęp do danych o użyciu w Androidzie jest wyłączony. Dopóki go nie włączysz, ten czas jest zapisywany jako niezmierzony.';

  @override
  String get deviceUsageOpenSettings =>
      'Otwórz ustawienia dostępu do danych o użyciu';

  @override
  String get deviceUsageSettingsMissing =>
      'Ten telefon nie ma ustawień dostępu do danych o użyciu.';

  @override
  String get deviceUsageConsentOutdated =>
      'Treść zgody się zmieniła. Zezwól ponownie, aby kontynuować pomiar.';

  @override
  String deviceUsageLastRun(String time) {
    return 'Ostatni pomiar: $time';
  }

  @override
  String get deviceUsageLastRunNever => 'Jeszcze nie zmierzono';

  @override
  String deviceUsageSummary(int measured, int missing) {
    return 'Zmierzone półgodziny: $measured. Niezmierzone: $missing.';
  }

  @override
  String get deviceUsageLastError =>
      'Ostatni odczyt się nie powiódł. FlowWave spróbuje ponownie później.';

  @override
  String get deviceUsageUpdateNow => 'Aktualizuj teraz';

  @override
  String get deviceUsageUpdated => 'Zaktualizowano.';

  @override
  String get deviceUsageUpdateFailed =>
      'Nie udało się odczytać danych o użyciu. Spróbuj później.';

  @override
  String get deviceUsageStop => 'Zatrzymaj pomiar';

  @override
  String get deviceUsageStopTitle => 'Zatrzymać pomiar korzystania z telefonu?';

  @override
  String get deviceUsageStopBody =>
      'FlowWave przestanie mierzyć i wycofa Twoją zgodę. Dostęp do danych o użyciu pozostanie włączony w Androidzie, dopóki go tam nie wyłączysz.';

  @override
  String get deviceUsageStopDelete =>
      'Usuń też zmierzone dane z tego telefonu i z serwera';

  @override
  String get deviceUsageStopped => 'Pomiar zatrzymany.';

  @override
  String get deviceUsageStoppedDeleted => 'Pomiar zatrzymany, a dane usunięte.';

  @override
  String get deviceUsageRemoveAccess =>
      'Wyłącz dostęp do danych o użyciu w Androidzie';

  @override
  String get deviceUsageCancel => 'Anuluj';

  @override
  String get deviceUsageNotMedical =>
      'FlowWave nie jest wyrobem medycznym. Korzystanie z telefonu to jeden z sygnałów rytmu, a nie diagnoza.';

  @override
  String get syncWaitingForNetwork =>
      'Czekam na połączenie z siecią. FlowWave zsynchronizuje dane, gdy tylko wrócisz do sieci.';

  @override
  String get syncCategoriesHint => 'Stan wysyłania według rodzaju danych';

  @override
  String get syncCategoryConsents => 'Decyzje o zgodach';

  @override
  String get syncCategoryCheckIns => 'Check-iny';

  @override
  String get syncCategoryLifeEvents => 'Wpisy o stylu życia';

  @override
  String get syncCategoryHealthData => 'Dane z Health Connect';

  @override
  String get syncCategoryDeviceUsage => 'Korzystanie z telefonu';

  @override
  String get syncConditionUpToDate => 'Aktualne';

  @override
  String syncConditionUpToDateSince(String time) {
    return 'Aktualne. Ostatnie wysłanie: $time';
  }

  @override
  String syncConditionWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count zmiany są wysyłane.',
      many: '$count zmian jest wysyłanych.',
      few: '$count zmiany są wysyłane.',
      one: '1 zmiana jest wysyłana.',
    );
    return '$_temp0';
  }

  @override
  String syncConditionWaitingForNetwork(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count zmiany czekają na połączenie z siecią.',
      many: '$count zmian czeka na połączenie z siecią.',
      few: '$count zmiany czekają na połączenie z siecią.',
      one: '1 zmiana czeka na połączenie z siecią.',
    );
    return '$_temp0';
  }

  @override
  String syncConditionRetrying(String time) {
    return 'Wysyłanie się nie udało. FlowWave spróbuje ponownie o $time.';
  }

  @override
  String get syncConditionNeedsSignIn => 'Czeka, aż zalogujesz się ponownie.';

  @override
  String syncConditionRefused(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Serwer odrzucił $count zmiany.',
      many: 'Serwer odrzucił $count zmian.',
      few: 'Serwer odrzucił $count zmiany.',
      one: 'Serwer odrzucił 1 zmianę.',
    );
    return '$_temp0';
  }

  @override
  String syncConditionFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Nie udało się wysłać $count zmiany mimo kilku prób. Automatyczne ponawianie zostało wstrzymane.',
      many:
          'Nie udało się wysłać $count zmian mimo kilku prób. Automatyczne ponawianie zostało wstrzymane.',
      few:
          'Nie udało się wysłać $count zmian mimo kilku prób. Automatyczne ponawianie zostało wstrzymane.',
      one: 'Nie udało się wysłać 1 zmiany mimo kilku prób. Automatyczne ponawianie zostało wstrzymane.',
    );
    return '$_temp0';
  }

  @override
  String get syncTryAgain => 'Spróbuj ponownie';
}
