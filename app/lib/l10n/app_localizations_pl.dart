// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Polish (`pl`).
class AppLocalizationsPl extends AppLocalizations {
  AppLocalizationsPl([String locale = 'pl']) : super(locale);

  @override
  String get appTitle => 'GI Home';

  @override
  String get actionRetry => 'Spróbuj ponownie';

  @override
  String get actionCancel => 'Anuluj';

  @override
  String get actionClose => 'Zamknij';

  @override
  String get actionChangeAppliance => 'Zmień urządzenie';

  @override
  String get actionOpenSettings => 'Otwórz ustawienia';

  @override
  String get actionFindAppliance => 'Znajdź GI Home';

  @override
  String get commonLoading => 'Ładowanie…';

  @override
  String get commonNoData => 'Brak danych';

  @override
  String get commonNoDataValue => '—';

  @override
  String get navHome => 'Dom';

  @override
  String get navSettings => 'Ustawienia';

  @override
  String get connectTitle => 'Połącz z GI Home';

  @override
  String get connectIntro =>
      'Telefon musi być w tej samej sieci Wi-Fi co GI Home. Wybierz znalezione urządzenie albo wpisz jego adres.';

  @override
  String get connectAddressLabel => 'Adres GI Home';

  @override
  String get connectAddressHint => 'np. gi-home.local lub 192.168.1.20:3000';

  @override
  String get connectAddressRequired => 'Wpisz adres GI Home';

  @override
  String get connectSearchTitle => 'Znajdź GI Home';

  @override
  String get connectSearching => 'Szukam GI Home…';

  @override
  String get connectSearchNoneFound =>
      'Nie znaleziono GI Home w tej sieci. Wpisz jego adres poniżej, najlepiej adres IP.';

  @override
  String get connectSearchAgain => 'Szukaj ponownie';

  @override
  String get connectCandidateCurrent => 'Obecne urządzenie';

  @override
  String get connectCandidateNotSetUp => 'Nieskonfigurowane';

  @override
  String get connectManualTitle => 'Albo wpisz adres';

  @override
  String get connectHintsTitle => 'Podpowiedzi';

  @override
  String get connectHintAndroidEmulator => 'Emulator Androida';

  @override
  String get connectHintIosSimulator => 'Symulator iOS';

  @override
  String get connectHintAndroidUsb => 'Android przez USB';

  @override
  String get connectHintLanPhone => 'Telefon w LAN';

  @override
  String get connectHintLanProxy => 'Przez dev_lan_proxy';

  @override
  String get connectHintComputerIp => 'IP-komputera';

  @override
  String connectHintUsbNote(String command) {
    return 'Android przez USB: najpierw uruchom na komputerze $command, a potem połącz się z localhost:3000.';
  }

  @override
  String get connectHintProxyNote =>
      'Przez dev_lan_proxy: gdy GI Core zostaje na loopbacku, forwarder na komputerze przekazuje port 8080 do 127.0.0.1:3000. Wpisz IP komputera przed :8080.';

  @override
  String get connectHintLan =>
      'Telefon w sieci Wi-Fi: wpisz adres IP komputera w sieci LAN przed :3000. Backend musi działać z GI_CORE_BIND_ADDRESS=0.0.0.0 (dev-up -Lan), a port 3000 musi być otwarty w zaporze.';

  @override
  String get connectSubmit => 'Sprawdź';

  @override
  String get connectProbing => 'Sprawdzam adres…';

  @override
  String get connectConfirmTitle => 'Czy to Twój GI Home?';

  @override
  String connectConfirmSubtitle(String deviceName, String host) {
    return '$deviceName · $host';
  }

  @override
  String get connectNotInitializedNote =>
      'To urządzenie nie jest jeszcze skonfigurowane.';

  @override
  String get connectCleartextNote =>
      'Połączenie w sieci domowej nie jest szyfrowane. Używaj tylko w zaufanej sieci Wi-Fi.';

  @override
  String get connectConfirmYes => 'Tak, połącz';

  @override
  String get connectConfirmNo => 'Nie, wpisz inny adres';

  @override
  String get connectErrorInvalidAddress =>
      'To nie wygląda na poprawny adres. Wpisz nazwę, adres IP lub URL GI Home.';

  @override
  String get connectErrorNotGiHome =>
      'Pod tym adresem odpowiada inne urządzenie, nie GI Home.';

  @override
  String get errorUnreachable =>
      'Nie można połączyć się z GI Home. Sprawdź, czy telefon jest w tej samej sieci Wi-Fi.';

  @override
  String get errorTimeout =>
      'GI Home nie odpowiedział na czas. Spróbuj ponownie.';

  @override
  String get errorTlsUntrusted =>
      'Certyfikat serwera nie jest zaufany – użyj http:// w sieci domowej lub certyfikatu z publicznego CA.';

  @override
  String get errorLocalNetworkDenied =>
      'GI Home nie ma dostępu do sieci lokalnej. Zezwól na dostęp w Ustawieniach telefonu.';

  @override
  String get errorInsecureTransport =>
      'Połączenie nieszyfrowane (http://) jest dozwolone tylko w sieci domowej. Dla innych adresów użyj https://.';

  @override
  String get errorForbidden => 'Nie masz uprawnień do tej operacji.';

  @override
  String get errorNotFound => 'Element został usunięty lub zmieniony.';

  @override
  String get errorRouteAbsent => 'Funkcja niedostępna w tej wersji GI Home.';

  @override
  String get errorValidation => 'Sprawdź wprowadzone dane.';

  @override
  String get errorRateLimited => 'Zbyt wiele prób. Spróbuj ponownie za chwilę.';

  @override
  String get errorServer =>
      'Wystąpił błąd po stronie GI Home. Spróbuj ponownie.';

  @override
  String get errorMaintenance =>
      'GI Home jest chwilowo niedostępny – uruchamia się lub trwa konserwacja. Spróbuj ponownie za kilka minut.';

  @override
  String get errorUnexpectedResponse =>
      'GI Home zwrócił nieoczekiwaną odpowiedź. Sprawdź adres urządzenia.';

  @override
  String get errorUnexpectedShape =>
      'Nie udało się odczytać odpowiedzi GI Home. Aplikacja może wymagać aktualizacji.';

  @override
  String get errorUnauthorized => 'GI Home odrzucił żądanie. Spróbuj ponownie.';

  @override
  String get errorRefreshCookieMissing =>
      'GI Home nie przekazał danych sesji. Spróbuj zalogować się ponownie.';

  @override
  String get errorSessionRenewedNotRepeated =>
      'Sesja została odnowiona, ale ta czynność nie została wykonana. Sprawdź bieżący stan i w razie potrzeby powtórz ją.';

  @override
  String get errorVaultUnavailable =>
      'Nie można odczytać danych logowania – spróbuj ponownie.';

  @override
  String get errorDifferentAppliance =>
      'Pod zapamiętanym adresem działa inny GI Home. Połącz się ponownie z właściwym urządzeniem.';

  @override
  String get errorApplianceReset =>
      'GI Home został zresetowany. Dokończ jego konfigurację, a potem zaloguj się ponownie.';

  @override
  String get errorCancelled => 'Operacja została przerwana.';

  @override
  String get errorGeneric => 'Coś poszło nie tak. Spróbuj ponownie.';

  @override
  String get errorDeviceEntityNotFound =>
      'Ten element nie należy już do urządzenia. Odśwież widok.';

  @override
  String get errorDeviceNotFound =>
      'Urządzenie zostało usunięte lub zmienione. Odśwież widok.';

  @override
  String get errorHeatingSuspended =>
      'Ogrzewanie jest wstrzymane, więc nie można niczego włączyć. Najpierw wznów ogrzewanie.';

  @override
  String get errorEntityDisabled =>
      'Ten element jest wyłączony w konfiguracji urządzenia.';

  @override
  String get errorEntityNotWritable =>
      'Tym elementem nie można sterować z aplikacji.';

  @override
  String get errorDeviceOffline =>
      'Urządzenie jest niedostępne. Polecenie nie zostało wysłane.';

  @override
  String get errorDeviceUnreachable =>
      'GI Home nie zna adresu sterownika. Polecenie nie zostało wysłane.';

  @override
  String get errorCommandUnconfirmed =>
      'Sterownik nie potwierdził polecenia. Stan jest nieznany – odśwież widok i sprawdź go przed kolejną próbą.';

  @override
  String get errorCommandTimeout =>
      'Sterownik nie odpowiedział na czas. Nie wiadomo, czy polecenie zostało wykonane – odśwież widok przed kolejną próbą.';

  @override
  String get errorDeviceHostForbidden =>
      'Adres sterownika jest poza siecią domową, więc GI Home go zablokował. Sprawdź konfigurację urządzenia w panelu GI Home.';

  @override
  String errorRequestId(String requestId) {
    return 'Identyfikator zgłoszenia: $requestId';
  }

  @override
  String get setupRequiredTitle => 'Dokończ konfigurację';

  @override
  String setupRequiredBody(String host) {
    return 'GI Home pod adresem $host nie jest jeszcze skonfigurowany. Dokończ konfigurację w przeglądarce, w panelu GI Home, a potem wróć do aplikacji.';
  }

  @override
  String get setupRequiredOpenPanel => 'Dokończ konfigurację w przeglądarce';

  @override
  String get setupRequiredOpenFailed => 'Nie udało się otworzyć przeglądarki.';

  @override
  String get setupRequiredCheckAgain => 'Sprawdź ponownie';

  @override
  String get setupRequiredStillNotInitialized =>
      'GI Home nadal nie jest skonfigurowany.';

  @override
  String setupRequiredDevHint(String command) {
    return 'Tryb deweloperski: panel web nie działa ze stosem dev. Zainicjalizuj backend poleceniem $command.';
  }

  @override
  String get restoreConnecting => 'Łączenie z GI Home…';

  @override
  String get restoreFailedTitle => 'Nie udało się połączyć z GI Home';

  @override
  String get restoreVaultUnavailableTitle =>
      'Dane logowania są chwilowo niedostępne';

  @override
  String get restoreVaultUnavailableHint =>
      'Spróbujemy ponownie, gdy wrócisz do aplikacji.';

  @override
  String get loginTitle => 'Zaloguj się';

  @override
  String loginSubtitle(String deviceName) {
    return 'do $deviceName';
  }

  @override
  String get loginEmailLabel => 'E-mail';

  @override
  String get loginEmailInvalid => 'Wpisz poprawny adres e-mail.';

  @override
  String get loginPasswordLabel => 'Hasło';

  @override
  String get loginPasswordRequired => 'Wpisz hasło.';

  @override
  String get loginShowPassword => 'Pokaż hasło';

  @override
  String get loginHidePassword => 'Ukryj hasło';

  @override
  String get loginSubmit => 'Zaloguj';

  @override
  String get loginErrorInvalidCredentials => 'Nieprawidłowy e-mail lub hasło.';

  @override
  String get loginErrorUserDisabled =>
      'To konto jest wyłączone. Skontaktuj się z właścicielem GI Home.';

  @override
  String get loginErrorRateLimited => 'Zbyt wiele prób logowania.';

  @override
  String loginRetryCountdown(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'Spróbuj ponownie za $seconds sekundy.',
      many: 'Spróbuj ponownie za $seconds sekund.',
      few: 'Spróbuj ponownie za $seconds sekundy.',
      one: 'Spróbuj ponownie za 1 sekundę.',
    );
    return '$_temp0';
  }

  @override
  String get sessionLostRevoked =>
      'Sesja wygasła lub została zakończona na innym urządzeniu (np. limit 10 zalogowanych urządzeń).';

  @override
  String get sessionLostReused =>
      'Sesja została zakończona ze względów bezpieczeństwa, ponieważ jej dane logowania zostały użyte dwukrotnie, na przykład po przerwanym połączeniu. Zaloguj się ponownie.';

  @override
  String get sessionLostExpired =>
      'Sesja wygasła po 30 dniach. Zaloguj się ponownie.';

  @override
  String get sessionLostUserDisabled => 'To konto zostało wyłączone.';

  @override
  String get sessionLostProtocol =>
      'Sesja została przerwana. Zaloguj się ponownie.';

  @override
  String get sessionLostVaultWiped =>
      'Nie udało się odczytać zapisanych danych logowania, więc zostały usunięte. Zaloguj się ponownie.';

  @override
  String get changePasswordTitle => 'Zmień hasło';

  @override
  String get changePasswordIntro =>
      'Ze względów bezpieczeństwa ustaw nowe hasło, zanim zaczniesz korzystać z aplikacji.';

  @override
  String get changePasswordCurrentLabel => 'Obecne hasło';

  @override
  String get changePasswordNewLabel => 'Nowe hasło';

  @override
  String get changePasswordRepeatLabel => 'Powtórz nowe hasło';

  @override
  String get changePasswordRules =>
      'Od 8 do 256 znaków, w tym mała i wielka litera oraz cyfra.';

  @override
  String get changePasswordSubmit => 'Zmień hasło i kontynuuj';

  @override
  String get changePasswordCurrentInvalid => 'Obecne hasło jest nieprawidłowe.';

  @override
  String get changePasswordSameAsCurrent =>
      'Nowe hasło musi różnić się od obecnego.';

  @override
  String changePasswordOtherSessionsEnded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hasło zostało zmienione. Wylogowano $count innego urządzenia.',
      many: 'Hasło zostało zmienione. Wylogowano $count innych urządzeń.',
      few: 'Hasło zostało zmienione. Wylogowano $count inne urządzenia.',
      one: 'Hasło zostało zmienione. Wylogowano 1 inne urządzenie.',
      zero: 'Hasło zostało zmienione.',
    );
    return '$_temp0';
  }

  @override
  String get passwordRequired => 'Wpisz hasło.';

  @override
  String get passwordTooShort => 'Hasło musi mieć co najmniej 8 znaków.';

  @override
  String get passwordTooLong => 'Hasło może mieć najwyżej 256 znaków.';

  @override
  String get passwordNeedsLowercase => 'Hasło musi zawierać małą literę.';

  @override
  String get passwordNeedsUppercase => 'Hasło musi zawierać wielką literę.';

  @override
  String get passwordNeedsDigit => 'Hasło musi zawierać cyfrę.';

  @override
  String get passwordMismatch => 'Hasła nie są takie same.';

  @override
  String get settingsTitle => 'Ustawienia';

  @override
  String get settingsApplianceSection => 'Urządzenie GI Home';

  @override
  String get settingsApplianceName => 'Nazwa';

  @override
  String get settingsApplianceAddress => 'Adres';

  @override
  String get settingsCleartext =>
      'HTTP – połączenie nieszyfrowane w sieci lokalnej';

  @override
  String get settingsEncrypted => 'HTTPS – połączenie szyfrowane';

  @override
  String get settingsLanOnly => 'Dostęp tylko w sieci domowej';

  @override
  String get settingsAccountSection => 'Konto';

  @override
  String get settingsUserName => 'Użytkownik';

  @override
  String get settingsUserEmail => 'E-mail';

  @override
  String get settingsUserRole => 'Rola';

  @override
  String settingsSessionValidUntil(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Sesja ważna do $dateString';
  }

  @override
  String get settingsLogout => 'Wyloguj';

  @override
  String get settingsLogoutLocalOnly =>
      'Wylogowano z telefonu. Sesja na urządzeniu wygaśnie w ciągu 30 dni lub możesz ją usunąć w panelu web GI Home (Profil → Sesje).';

  @override
  String get settingsSwitchUser => 'Zmień użytkownika';

  @override
  String get settingsSwitchUserSubtitle =>
      'Wyloguj się i zaloguj na inne konto';

  @override
  String get settingsSwitchUserConfirmTitle => 'Zmienić użytkownika?';

  @override
  String settingsSwitchUserConfirmBody(String email) {
    return 'Konto $email zostanie wylogowane, a jego dane usunięte z tego telefonu. Potem zalogujesz się na inne konto.';
  }

  @override
  String get settingsChangeAppliance => 'Zmień urządzenie';

  @override
  String get settingsChangeApplianceConfirmTitle => 'Zmienić urządzenie?';

  @override
  String settingsChangeApplianceConfirmBody(String name) {
    return 'Spowoduje wylogowanie i usunięcie danych GI Home „$name” z tego telefonu.';
  }

  @override
  String settingsChangeApplianceConfirmBodyNoLogout(String name) {
    return 'Dane GI Home „$name” zostaną usunięte z tego telefonu. Teraz nie da się wylogować na urządzeniu, więc sesja pozostanie tam aktywna, dopóki nie wygaśnie (najpóźniej po 30 dniach).';
  }

  @override
  String get settingsLicenses => 'Licencje open source';

  @override
  String get settingsLicensesSubtitle => 'Biblioteki i fonty użyte w aplikacji';

  @override
  String get settingsDiagnosticReport => 'Wyślij raport diagnostyczny';

  @override
  String get settingsDiagnosticReportSubtitle =>
      'Błędy i liczniki techniczne, bez danych logowania';

  @override
  String get diagnosticReportTitle => 'Raport diagnostyczny';

  @override
  String get diagnosticReportIntro =>
      'Raport to plik JSON, który sam wysyłasz wybraną aplikacją. Nic nie jest wysyłane automatycznie.';

  @override
  String get diagnosticReportContains =>
      'Zawiera wersję aplikacji i systemu, język, liczniki (przyczyny wylogowań, błędy połączenia i odpowiedzi GI Home, czas uruchamiania) oraz ostatnie błędy aplikacji.';

  @override
  String get diagnosticReportExcludes =>
      'Hasła, tokeny, ciasteczka, adresy e-mail, kody odzyskiwania i adresy IP są usuwane przed zapisem. Raport nie zawiera danych z Twoich urządzeń.';

  @override
  String get diagnosticReportShare => 'Udostępnij';

  @override
  String get diagnosticReportSubject => 'Raport diagnostyczny GI Home';

  @override
  String get diagnosticReportFailed =>
      'Nie udało się przygotować raportu. Spróbuj ponownie.';

  @override
  String get settingsAppSection => 'Aplikacja';

  @override
  String get settingsAppVersion => 'Wersja aplikacji';

  @override
  String settingsAppVersionValue(String version, String build) {
    return '$version ($build)';
  }

  @override
  String get roleOwner => 'Właściciel';

  @override
  String get roleAdmin => 'Administrator';

  @override
  String get roleUser => 'Domownik';

  @override
  String get roleService => 'Serwis';

  @override
  String get roleUnknown => 'Nieznana rola';

  @override
  String get homeTitle => 'Dom';

  @override
  String get homeNoRoom => 'Nieprzypisane';

  @override
  String get homeEmptyTitle => 'Brak urządzeń';

  @override
  String get homeEmptyBody =>
      'Dodaj urządzenia w panelu web GI Home, a pojawią się tutaj.';

  @override
  String get homeConditionGood => 'Wszystko w porządku';

  @override
  String get homeConditionNeedsAttention => 'Wymaga uwagi';

  @override
  String get homeConditionActionRequired => 'Wymaga działania';

  @override
  String get homeConditionLimitedData => 'Ograniczone dane';

  @override
  String get homeDevicesSection => 'Urządzenia';

  @override
  String staleDataBanner(String time) {
    return 'Dane mogą być nieaktualne (ostatnia aktualizacja $time)';
  }

  @override
  String lastSeen(String time) {
    return 'Ostatnio widziane $time';
  }

  @override
  String get lastSeenNever => 'Jeszcze nie połączone';

  @override
  String faultsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count usterki',
      many: '$count usterek',
      few: '$count usterki',
      one: '1 usterka',
      zero: 'Brak usterek',
    );
    return '$_temp0';
  }

  @override
  String get badgeHeatingSuspended => 'Ogrzewanie wstrzymane';

  @override
  String get badgeDryRun => 'Tryb testowy';

  @override
  String get dryRunBanner =>
      'Tryb testowy: przekaźniki nie przełączają się fizycznie';

  @override
  String get heatingSuspendedBanner => 'Ogrzewanie jest wstrzymane.';

  @override
  String get connectivityLostLocalControl =>
      'Brak łączności – lokalne sterowanie działa nadal';

  @override
  String get productStatusOnline => 'Działa';

  @override
  String get productStatusOffline => 'Niedostępne';

  @override
  String get productStatusConnecting => 'Łączenie…';

  @override
  String get productStatusNeedsConfiguration => 'Wymaga konfiguracji';

  @override
  String get productStatusError => 'Błąd';

  @override
  String get productStatusUnknown => 'Nieznany stan';

  @override
  String get connectivityOnline => 'Połączone';

  @override
  String get connectivityStale => 'Brak świeżych danych';

  @override
  String get connectivityOffline => 'Brak łączności';

  @override
  String get connectivityProvisioning => 'Konfigurowanie';

  @override
  String get connectivityError => 'Błąd połączenia';

  @override
  String get connectivityUnknown => 'Nieznany stan łączności';

  @override
  String get deviceDetailsTitle => 'Szczegóły urządzenia';

  @override
  String get deviceNotFound => 'Urządzenie zostało usunięte lub zmienione.';

  @override
  String get deviceEntitiesSection => 'Elementy';

  @override
  String get entityStaleValue => 'Brak świeżych danych';

  @override
  String get deviceTechnicalEntitiesSection => 'Dane techniczne urządzenia';

  @override
  String get deviceEntitiesEmpty => 'To urządzenie nie ma jeszcze elementów.';

  @override
  String get deviceDiagnosticsSection => 'Diagnostyka';

  @override
  String get deviceControllerState => 'Stan sterownika';

  @override
  String deviceValueFromList(String time) {
    return 'Z listy urządzeń · $time';
  }

  @override
  String get entityValueOn => 'Wł.';

  @override
  String get entityValueOff => 'Wył.';

  @override
  String get entityUnavailable => 'Niedostępny';

  @override
  String get entityDisabled => 'Wyłączony';

  @override
  String get entityDomainSensor => 'Czujnik';

  @override
  String get entityDomainSwitch => 'Przełącznik';

  @override
  String get entityDomainBinarySensor => 'Czujnik dwustanowy';

  @override
  String get entityDomainNumber => 'Wartość liczbowa';

  @override
  String get entityDomainSelect => 'Wybór';

  @override
  String get entityDomainClimate => 'Termostat';

  @override
  String get entityDomainTextSensor => 'Czujnik tekstowy';

  @override
  String get entityDomainButton => 'Przycisk';

  @override
  String get entityDomainUnknown => 'Inny element';

  @override
  String get timeJustNow => 'przed chwilą';

  @override
  String timeMinutesAgo(int minutes) {
    return '$minutes min temu';
  }

  @override
  String timeHoursAgo(int hours) {
    return '$hours godz. temu';
  }

  @override
  String get commonYes => 'Tak';

  @override
  String get commonNo => 'Nie';

  @override
  String get homeConditionGoodBody =>
      'Wszystkie urządzenia działają prawidłowo.';

  @override
  String homeConditionUpdated(String time) {
    return 'Aktualizacja: $time';
  }

  @override
  String get homeLimitedRefreshFailed =>
      'Nie udało się pobrać aktualnych danych.';

  @override
  String get homeLimitedOutdated => 'Dane są starsze niż 2 minuty.';

  @override
  String get homeLimitedNoDevices =>
      'GI Home nie ma jeszcze włączonych urządzeń.';

  @override
  String get homeAttentionSection => 'Wymaga sprawdzenia';

  @override
  String homeAttentionMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'i $count innej sprawy',
      many: 'i $count innych spraw',
      few: 'i $count inne sprawy',
      one: 'i 1 inna sprawa',
    );
    return '$_temp0';
  }

  @override
  String get attentionFirmwareFault => 'Sterownik zgłasza awarię';

  @override
  String get attentionConnectivityError => 'Błąd połączenia z urządzeniem';

  @override
  String attentionHeatingFaults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count usterki ogrzewania',
      many: '$count usterek ogrzewania',
      few: '$count usterki ogrzewania',
      one: '1 usterka ogrzewania',
    );
    return '$_temp0';
  }

  @override
  String get attentionStale => 'Brak świeżych danych z urządzenia';

  @override
  String get attentionNoData => 'Urządzenie nie przesłało jeszcze danych';

  @override
  String get homeHeatingDevice => 'Urządzenie grzewcze';

  @override
  String get homeDeviceDisabled => 'Wyłączone w panelu';

  @override
  String offlineBannerSince(String time) {
    return 'Brak połączenia z GI Home · dane z $time';
  }

  @override
  String refreshFailedBanner(String time) {
    return 'Nie udało się odświeżyć · dane z $time';
  }

  @override
  String get roomsUnavailableBanner =>
      'Nie udało się pobrać pomieszczeń – urządzenia pokazujemy razem.';

  @override
  String get deviceInfoSection => 'Informacje';

  @override
  String get deviceStatusSection => 'Stan';

  @override
  String get deviceConnectivity => 'Łączność';

  @override
  String get deviceProductStatus => 'Stan urządzenia';

  @override
  String get deviceManufacturer => 'Producent';

  @override
  String get deviceModel => 'Model';

  @override
  String get deviceFirmware => 'Wersja oprogramowania';

  @override
  String get deviceRoom => 'Pomieszczenie';

  @override
  String get deviceFaults => 'Aktywne usterki';

  @override
  String get deviceNeedsAttention =>
      'Wymaga uwagi – sprawdź urządzenie w panelu web.';

  @override
  String deviceValueFromDiagnostics(String time) {
    return 'Z diagnostyki urządzenia · $time';
  }

  @override
  String get deviceFlagsSection => 'Tryby pracy';

  @override
  String get deviceFlagHeatingSuspended => 'Ogrzewanie wstrzymane';

  @override
  String get deviceFlagDryRun => 'Tryb testowy (bez przełączania przekaźników)';

  @override
  String get deviceFlagPvBoost => 'Dogrzewanie z nadwyżki PV';

  @override
  String get deviceDisabledBanner =>
      'To urządzenie jest wyłączone w panelu GI Home.';

  @override
  String get deviceDiagnosticsEmpty =>
      'Urządzenie nie przesłało jeszcze diagnostyki.';

  @override
  String get deviceDiagUptime => 'Czas pracy od uruchomienia';

  @override
  String get deviceDiagWifiRssi => 'Sygnał Wi-Fi';

  @override
  String get deviceDiagBootCount => 'Liczba uruchomień';

  @override
  String get deviceDiagRebootLoop => 'Wykryto pętlę restartów';

  @override
  String get deviceDiagSafetyInterlock => 'Blokada bezpieczeństwa aktywna';

  @override
  String get deviceDiagActiveFaults => 'Usterki w diagnostyce';

  @override
  String signalDbm(int value) {
    return '$value dBm';
  }

  @override
  String durationDaysHours(int days, int hours) {
    return '$days d $hours godz.';
  }

  @override
  String durationHoursMinutes(int hours, int minutes) {
    return '$hours godz. $minutes min';
  }

  @override
  String get entityRoleHeatingRelay => 'Przekaźnik kotła';

  @override
  String get entityRolePumpRelay => 'Przekaźnik pompy';

  @override
  String get entityRoleControlTemperature => 'Temperatura sterująca';

  @override
  String get firmwareStateBoot => 'Uruchamianie';

  @override
  String get firmwareStateSelfTest => 'Autotest';

  @override
  String get firmwareStateReady => 'Gotowy';

  @override
  String get firmwareStateIdle => 'Czuwanie';

  @override
  String get firmwareStateHeatingRequested => 'Żądanie grzania';

  @override
  String get firmwareStateHeatingVerifying => 'Weryfikacja grzania';

  @override
  String get firmwareStateHeating => 'Grzanie';

  @override
  String get firmwareStateStopping => 'Zatrzymywanie';

  @override
  String get firmwareStateFault => 'Awaria';

  @override
  String get firmwareStateSafeMode => 'Tryb awaryjny';

  @override
  String get firmwareStateUnknown => 'Nieznany stan';

  @override
  String heatingCardSubtitle(String room) {
    return 'Urządzenie grzewcze · $room';
  }

  @override
  String get heatingCardBoiler => 'Kocioł';

  @override
  String get heatingCardBoilerOn => 'Grzeje';

  @override
  String get heatingCardBoilerOff => 'Nie grzeje';

  @override
  String get heatingCardPump => 'Pompa';

  @override
  String get heatingCardPumpOn => 'Pracuje';

  @override
  String get heatingCardPumpOff => 'Zatrzymana';

  @override
  String get heatingCardRelayNote =>
      'Stan przekaźników według polecenia sterownika';

  @override
  String get heatingCardControllerUnknown => 'Czekamy na dane ze sterownika';

  @override
  String get heatingCardLoading => 'Pobieranie szczegółów…';

  @override
  String heatingCardDataFrom(String time) {
    return 'Dane z $time';
  }

  @override
  String heatingCardFailedSince(String time) {
    return 'Nie udało się pobrać szczegółów · dane z $time';
  }

  @override
  String get heatingCardFailed => 'Nie udało się pobrać szczegółów ogrzewania';

  @override
  String get attentionNeedsConfiguration =>
      'Wymaga konfiguracji w panelu web GI Home';

  @override
  String get homeLimitedHeatingDetailsFailed =>
      'Nie udało się pobrać szczegółów ogrzewania.';

  @override
  String get experimentalTitle => 'Funkcje eksperymentalne';

  @override
  String get experimentalIntro =>
      'Dla testerów. Zmienione flagi zostają na tym telefonie, dopóki nie przywrócisz wartości domyślnych.';

  @override
  String get experimentalFlagsSection => 'Flagi funkcji';

  @override
  String get experimentalConfigSection => 'Konfiguracja';

  @override
  String get experimentalFlavor => 'Wariant aplikacji';

  @override
  String get experimentalNoDefines =>
      'Zbudowano bez pliku konfiguracji: wszystkie flagi są domyślnie wyłączone.';

  @override
  String get experimentalReset => 'Przywróć domyślne';

  @override
  String get experimentalResetDone => 'Przywrócono domyślne wartości flag.';

  @override
  String get experimentalChanged => 'Zmieniono na tym telefonie';

  @override
  String get experimentalDevOnly => 'Dostępne tylko w wariancie dev';

  @override
  String get flagMockCoreTitle => 'Atrapa GI Core';

  @override
  String get flagMockCoreDescription =>
      'Aplikacja rozmawia z wbudowaną atrapą zamiast z GI Core w sieci. Przełączenie tworzy połączenie od nowa.';

  @override
  String get flagScheduleClockConversionTitle =>
      'Przeliczanie godzin harmonogramów';

  @override
  String get flagScheduleClockConversionDescription =>
      'Godziny harmonogramów można edytować w czasie domu; aplikacja przelicza je na zegar GI Core.';

  @override
  String get flagSwitchControlByIntegrationTitle =>
      'Sterowanie przełącznikami według integracji';

  @override
  String get flagSwitchControlByIntegrationDescription =>
      'Przełącznikami można sterować zależnie od typu integracji urządzenia.';

  @override
  String get flagAndroidLocalNetworkPermissionRequestTitle =>
      'Prośba o dostęp do sieci lokalnej (Android)';

  @override
  String get flagAndroidLocalNetworkPermissionRequestDescription =>
      'Przed połączeniem aplikacja prosi o uprawnienie do urządzeń w pobliżu (ochrona sieci lokalnej).';

  @override
  String get permissionDeniedTitle => 'Brak dostępu';

  @override
  String get permissionDeniedBody =>
      'Twoja rola w GI Home nie pozwala oglądać tych danych. Jeśli to pomyłka, poproś właściciela lub administratora o zmianę roli.';

  @override
  String freshnessUpdated(String time) {
    return 'Zaktualizowano $time';
  }

  @override
  String freshnessUpdatedStale(String time) {
    return 'Zaktualizowano $time, dane mogą być nieaktualne';
  }

  @override
  String get freshnessWaitingForReading => 'Czekamy na pierwszy odczyt';

  @override
  String get schedulesOfflineBanner =>
      'Brak połączenia z GI Home. Widzisz ostatnio pobraną listę – możesz ją odświeżyć.';

  @override
  String get schedulesRefreshFailedBanner =>
      'Nie udało się odświeżyć harmonogramów. Widzisz ostatnio pobraną listę – możesz spróbować ponownie.';

  @override
  String get staleAppTitle => 'Zaktualizuj aplikację';

  @override
  String get staleAppBody =>
      'Ta wersja aplikacji nie rozumie części odpowiedzi GI Home. Zainstaluj najnowszą wersję.';

  @override
  String get staleAppOpenStore => 'Otwórz sklep';

  @override
  String get staleAppDismiss => 'Ukryj komunikat';

  @override
  String get heatingViewOnlyHint =>
      'Zmiany ogrzewania może wprowadzić właściciel.';

  @override
  String get heatingDryRunBanner =>
      'Tryb testowy: polecenia są zapisywane, ale przekaźniki pozostają wyłączone.';

  @override
  String get lockNotOwnerAdmin =>
      'Zmiany ogrzewania może wprowadzić właściciel lub administrator. Poproś go o zmianę.';

  @override
  String get lockHeatingOrPumpRelay =>
      'Przekaźnikiem kotła i pompy steruje sterownik. W aplikacji jest tylko podgląd.';

  @override
  String get lockEntityMissing =>
      'Tego elementu nie ma już w urządzeniu. Odśwież widok.';

  @override
  String get lockNotWritableSwitch =>
      'Tego elementu nie da się przełączać z aplikacji.';

  @override
  String get lockEntityDisabled =>
      'Element jest wyłączony. Włącz go w panelu GI Home, aby nim sterować.';

  @override
  String get lockEntityUnavailable =>
      'Element jest niedostępny. Sprawdź połączenie urządzenia i spróbuj ponownie.';

  @override
  String get lockStaleData =>
      'Dane są nieaktualne, więc sterowanie jest zablokowane. Poczekaj na odświeżenie. Wstrzymanie ogrzewania działa nadal.';

  @override
  String get lockSuspendedOnRequest =>
      'Ogrzewanie jest wstrzymane. Wznów je, aby móc włączać przełączniki.';

  @override
  String get lockFaultLatched =>
      'Sterownik zgłasza usterkę lub tryb bezpieczny. Wymaga to autoryzowanego, ręcznego resetu na urządzeniu – w razie zagrożenia wezwij serwis.';

  @override
  String get consequenceStopsHeating =>
      'GI Home wyłączy ogrzewanie. Możesz je później wznowić.';

  @override
  String get consequenceBoilerMayStartSoon =>
      'Kocioł może się włączyć w ciągu ~30 s.';

  @override
  String get consequenceRestoresBaseOrSchedule =>
      'Wróci ustawienie domyślne lub aktywny harmonogram.';

  @override
  String get consequenceCommandNotPhysicallyVerified =>
      'Polecenie zostanie wysłane, ale aplikacja nie potwierdza fizycznego przełączenia przekaźnika.';

  @override
  String get consequenceLargeTargetRaise =>
      'Temperatura docelowa wzrośnie o ponad 10 °C.';

  @override
  String get consequenceLeavesOffMode =>
      'GI Home znów zacznie sterować kotłem i może go włączyć.';

  @override
  String get consequenceAboveSafeMax =>
      'Temperatura docelowa przekracza bezpieczne maksimum ustawione dla nadwyżki PV.';

  @override
  String get consequenceDryRunOutputsStayOff =>
      'Tryb testowy: polecenie zostanie zapisane, ale przekaźniki pozostaną wyłączone.';

  @override
  String get switchCommandSending => 'Wysyłanie…';

  @override
  String switchCommandLegacyConfirmed(String state, String time) {
    return 'Urządzenie potwierdziło polecenie: $state, $time. Fizyczny stan przekaźnika nie jest weryfikowany.';
  }

  @override
  String get switchCommandAwaitingHeartbeat =>
      'Zlecono · czeka na raport sterownika';

  @override
  String switchCommandHeartbeatObserved(String commanded, String output) {
    return 'Po poleceniu sterownik zgłosił: polecenie $commanded, wyjście $output – to nie potwierdza fizycznego stanu przekaźnika.';
  }

  @override
  String switchCommandDryRunRecorded(String commanded) {
    return 'Zapisano w trybie testowym: polecenie $commanded, wyjście pozostaje wyłączone.';
  }

  @override
  String get switchCommandTimedOut =>
      'Sterownik nie zgłosił się w ciągu 45 s – stan jest nieznany. Odśwież widok przed kolejną próbą.';

  @override
  String get entitySwitchAwaitingReport => 'czeka na raport sterownika';

  @override
  String switchControllerCommanded(String state) {
    return 'Polecenie sterownika: $state';
  }

  @override
  String switchDryRunWouldSet(String state) {
    return 'Sterownik chciałby: $state';
  }

  @override
  String get switchValueAwaitingReport => 'czeka na raport';

  @override
  String switchConfirmOnTitle(String name) {
    return 'Wysłać polecenie włączenia: $name?';
  }

  @override
  String get switchConfirmSend => 'Wyślij polecenie';

  @override
  String get actionRefresh => 'Odśwież';

  @override
  String heatingStrategyTarget(String temperature, String hysteresis) {
    return 'Cel $temperature °C, histereza $hysteresis °C';
  }

  @override
  String get heatingStrategyModeAuto => 'GI Home steruje kotłem';

  @override
  String get heatingStrategyModeOff =>
      'Sterowanie wyłączone – GI Home nie będzie włączać kotła';

  @override
  String get heatingStrategyModeManual => 'GI Home nie steruje automatycznie';

  @override
  String get heatingStrategyModeUnknown => 'Nieznany tryb sterowania';

  @override
  String get heatingStrategyNone =>
      'Brak ustawień sterowania – skonfiguruj je w panelu web GI Home';

  @override
  String get heatingScheduleActive => 'Harmonogram aktywny';

  @override
  String heatingStrategyDefault(String temperature, String hysteresis) {
    return 'Ustawienie domyślne: $temperature °C, histereza $hysteresis °C';
  }

  @override
  String get heatingSuspendedTitle => 'Ogrzewanie wstrzymane';

  @override
  String get heatingSuspendedEffect =>
      'GI Home nie włączy kotła, dopóki ogrzewanie nie zostanie wznowione.';

  @override
  String get heatingSuspendedResumeHint =>
      'Aby wznowić ogrzewanie, otwórz szczegóły urządzenia.';

  @override
  String get heatingSuspendedAskOwner =>
      'Wznowić ogrzewanie może właściciel lub administrator.';

  @override
  String get heatingResumeAction => 'Wznów ogrzewanie';

  @override
  String heatingPvBoost(String temperature) {
    return 'Dogrzewanie z PV: grzanie do $temperature °C';
  }

  @override
  String get heatingPvBoostDerived =>
      'Cel wyliczony z limitu bezpieczeństwa PV';

  @override
  String get heatingPvBoostUnknownTarget =>
      'Dogrzewanie z PV aktywne – cel nieznany';

  @override
  String heatingStrategySource(String time) {
    return 'Według GI Home · dane z $time';
  }

  @override
  String get heatingControlSection => 'Sterowanie ogrzewaniem';

  @override
  String get strategyEditAction => 'Zmień ustawienia sterowania';

  @override
  String get strategyEditorTitle => 'Ustawienia sterowania';

  @override
  String get strategyEditorIntro =>
      'Zmieniasz ustawienie domyślne. Aktywny harmonogram może je czasowo zastąpić.';

  @override
  String get strategyTargetLabel => 'Temperatura docelowa (°C)';

  @override
  String get strategyHysteresisLabel => 'Histereza (°C)';

  @override
  String get strategyModeLabel => 'Tryb sterowania';

  @override
  String get strategyModeAutoShort => 'Auto';

  @override
  String get strategyModeOffShort => 'Wył.';

  @override
  String get strategyModeManualShort => 'Ręczny';

  @override
  String get strategyErrorNotANumber => 'Wpisz liczbę';

  @override
  String strategyErrorRange(String min, String max) {
    return 'Dozwolony zakres: $min–$max °C';
  }

  @override
  String strategyErrorStep(String step) {
    return 'Podaj wartość co $step °C';
  }

  @override
  String strategyAboveSafeMaxWarning(String temperature) {
    return 'To więcej niż bezpieczne maksimum dla nadwyżki PV ($temperature °C).';
  }

  @override
  String get strategySuspendedNote =>
      'Ogrzewanie jest wstrzymane. Zapisane ustawienie zacznie obowiązywać po wznowieniu – do tego czasu obowiązuje tryb Wył.';

  @override
  String get strategySave => 'Zapisz';

  @override
  String get strategyChecking => 'Sprawdzanie aktualnych ustawień…';

  @override
  String get strategySaving => 'Zapisywanie…';

  @override
  String get strategyConflictTitle => 'Ktoś zmienił ustawienia w międzyczasie';

  @override
  String get strategyConflictBody =>
      'Nic nie zostało zapisane. Sprawdź, co się zmieniło, i zdecyduj, co dalej.';

  @override
  String strategyConflictRow(String field, String before, String after) {
    return '$field: $before → $after';
  }

  @override
  String get strategyFieldTarget => 'Temperatura docelowa';

  @override
  String get strategyFieldHysteresis => 'Histereza';

  @override
  String get strategyFieldMode => 'Tryb';

  @override
  String get strategyFieldSuspended => 'Ogrzewanie';

  @override
  String get strategyValueNone => 'brak';

  @override
  String get strategyValueSuspended => 'wstrzymane';

  @override
  String get strategyValueActive => 'aktywne';

  @override
  String get strategyConflictReapply => 'Zapisz moje zmiany mimo to';

  @override
  String get strategyConflictDiscard => 'Odrzuć moje zmiany';

  @override
  String get strategySavedTitle => 'Zapisano w GI Home';

  @override
  String strategySavedBase(String value) {
    return 'Ustawienie domyślne: $value';
  }

  @override
  String strategySavedEffective(String value) {
    return 'Obowiązuje teraz: $value';
  }

  @override
  String get strategySavedSuspended =>
      'Ogrzewanie jest wstrzymane, więc obowiązuje tryb Wył. do czasu wznowienia.';

  @override
  String strategyValue(String target, String hysteresis, String mode) {
    return '$target °C, histereza $hysteresis °C, $mode';
  }

  @override
  String get strategyConfirmTitle => 'Potwierdź zmianę ustawień';

  @override
  String get strategyConfirmSave => 'Zapisz zmiany';

  @override
  String get suspendHoldAction => 'Przytrzymaj, aby wstrzymać ogrzewanie';

  @override
  String get suspendHoldHint =>
      'Przytrzymaj przycisk – zwykłe dotknięcie niczego nie zmienia.';

  @override
  String get suspendA11yHint => 'otwiera potwierdzenie wstrzymania';

  @override
  String get suspendConfirmTitle => 'Wstrzymać ogrzewanie?';

  @override
  String get suspendConfirmAction => 'Wstrzymaj ogrzewanie';

  @override
  String get suspendAwaiting =>
      'Wysłano · czekamy, aż GI Home potwierdzi wstrzymanie';

  @override
  String get resumeAwaiting =>
      'Wysłano · czekamy, aż GI Home potwierdzi wznowienie';

  @override
  String get suspendAppliedAwaitingHeartbeat =>
      'Ogrzewanie wstrzymane. Zlecono wyłączenie przekaźników · czeka na raport sterownika';

  @override
  String suspendAppliedOutputsOff(String time) {
    return 'Ogrzewanie wstrzymane. Raport sterownika z $time: wyjścia przekaźników wyłączone. To nie potwierdza fizycznego stanu przekaźników.';
  }

  @override
  String suspendAppliedOutputOn(String time) {
    return 'Ogrzewanie wstrzymane, ale raport sterownika z $time wciąż pokazuje włączone wyjście. Odśwież za chwilę, a w razie zagrożenia wyłącz kocioł ręcznie.';
  }

  @override
  String get suspendAppliedNotReported =>
      'Ogrzewanie wstrzymane. Zlecono wyłączenie przekaźników, ale sterownik nie raportuje stanu wyjść.';

  @override
  String get suspendAppliedNoHeartbeat =>
      'Ogrzewanie wstrzymane. Zlecono wyłączenie przekaźników, ale sterownik nie zgłosił się w ciągu 45 s – stan przekaźników jest nieznany.';

  @override
  String get suspendAppliedLegacy =>
      'Ogrzewanie wstrzymane. To urządzenie ESPHome nie dostaje poleceń wyłączenia przekaźników – GI Home po prostu nie będzie włączać kotła.';

  @override
  String get resumeApplied =>
      'Ogrzewanie wznowione. Znów obowiązuje ustawienie domyślne lub harmonogram.';

  @override
  String get resumeAppliedPending =>
      'Ogrzewanie wznowione. GI Home nie przywrócił jeszcze trybu sterowania – odśwież za chwilę.';

  @override
  String get suspendTimedOut =>
      'GI Home nie potwierdził wstrzymania w ciągu 30 s. Odśwież widok i sprawdź stan.';

  @override
  String get resumeTimedOut =>
      'GI Home nie potwierdził wznowienia w ciągu 30 s. Odśwież widok i sprawdź stan.';

  @override
  String get resumeSheetTitle => 'Wznowić ogrzewanie?';

  @override
  String resumeSheetWillApply(String value) {
    return 'Zacznie obowiązywać: $value';
  }

  @override
  String resumeSheetTemperature(String value, String time) {
    return 'Temperatura sterująca: $value · dane z $time';
  }

  @override
  String get resumeSheetTemperatureMissing =>
      'Brak aktualnego odczytu temperatury sterującej.';

  @override
  String get settingsLanguage => 'Język';

  @override
  String get settingsLanguageAutomatic => 'Automatycznie';

  @override
  String get settingsLanguageAutomaticSubtitle =>
      'Język z profilu GI Home, a bez niego język telefonu';

  @override
  String get settingsLanguagePolish => 'Polski';

  @override
  String get settingsLanguageEnglish => 'English';

  @override
  String get settingsLanguageDialogTitle => 'Język aplikacji';

  @override
  String languageSelectorLabel(String language) {
    return 'Język: $language';
  }

  @override
  String get settingsCoreVersion => 'Wersja oprogramowania GI Home';

  @override
  String settingsCoreVersionSubtitle(String version) {
    return '$version (według ostatniego sprawdzenia aktualizacji)';
  }

  @override
  String get settingsTimezone => 'Strefa czasowa urządzenia';

  @override
  String settingsSessionRenewSoon(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Za $days dnia trzeba będzie zalogować się ponownie',
      many: 'Za $days dni trzeba będzie zalogować się ponownie',
      few: 'Za $days dni trzeba będzie zalogować się ponownie',
      one: 'Za 1 dzień trzeba będzie zalogować się ponownie',
      zero: 'Sesja wygasła – zaloguj się ponownie',
    );
    return '$_temp0';
  }

  @override
  String get demoEntryTitle => 'Nie masz jeszcze GI Home?';

  @override
  String get demoEntryBody =>
      'Zobacz aplikację na przykładowym domu. Dane są zmyślone i zostają w pamięci telefonu, a polecenia nie trafiają do żadnego urządzenia.';

  @override
  String get demoEnter => 'Wypróbuj wersję demonstracyjną';

  @override
  String get demoStartFailed =>
      'Nie udało się uruchomić wersji demonstracyjnej. Spróbuj ponownie.';

  @override
  String get demoBadge => 'DEMO';

  @override
  String get demoBadgeSemantics => 'Wersja demonstracyjna';

  @override
  String get demoBannerMessage =>
      'Przykładowe dane – nic nie jest naprawdę sterowane.';

  @override
  String get demoExit => 'Zakończ demo';

  @override
  String get schedulesTitle => 'Harmonogramy';

  @override
  String get schedulesEntryTitle => 'Harmonogramy ogrzewania';

  @override
  String get schedulesEntrySubtitle =>
      'Godziny i dni z inną temperaturą docelową';

  @override
  String get schedulesEmptyTitle => 'Brak harmonogramów';

  @override
  String get schedulesEmptyBody =>
      'Ogrzewanie przez cały czas działa według ustawienia domyślnego.';

  @override
  String get schedulesAdd => 'Dodaj harmonogram';

  @override
  String get scheduleActiveNow => 'Aktywny teraz';

  @override
  String get scheduleDisabledChip => 'Wyłączony';

  @override
  String get scheduleWholeDay => 'Cała doba';

  @override
  String scheduleTimeRange(String start, String end) {
    return '$start–$end';
  }

  @override
  String scheduleTimeRangeNextDay(String start, String end) {
    return '$start–$end (następnego dnia)';
  }

  @override
  String scheduleTargetLine(String target, String hysteresis) {
    return '$target °C, histereza $hysteresis °C';
  }

  @override
  String get scheduleClockCoreOnly => 'Godziny według zegara GI Home (UTC).';

  @override
  String scheduleClockDualHome(String core, String local) {
    return 'Godziny według zegara GI Home (UTC). Dziś $core UTC to $local czasu domu.';
  }

  @override
  String scheduleClockDualPhone(String core, String local) {
    return 'Godziny według zegara GI Home (UTC). Dziś $core UTC to $local na tym telefonie.';
  }

  @override
  String scheduleClockConverting(String zone) {
    return 'Godziny w czasie domu ($zone). Przeliczamy je na zegar GI Home (UTC) z dzisiejszym przesunięciem.';
  }

  @override
  String get scheduleDstAhead =>
      'Wkrótce zmiana czasu. Harmonogramy zostaną przy tej samej godzinie UTC, więc w czasie domu przesuną się o godzinę. Nic nie zmieniamy samodzielnie.';

  @override
  String get scheduleOrderHint =>
      'Gdy okna się nakładają, obowiązuje harmonogram dodany wcześniej. Wstrzymanie ogrzewania ma pierwszeństwo przed harmonogramami.';

  @override
  String get scheduleGone =>
      'Tego harmonogramu już nie ma. Lista została odświeżona.';

  @override
  String get scheduleSaved => 'Harmonogram zapisany.';

  @override
  String get scheduleDeleted => 'Harmonogram usunięty.';

  @override
  String get scheduleNotFound => 'Nie znaleziono harmonogramu.';

  @override
  String get scheduleEditorNewTitle => 'Nowy harmonogram';

  @override
  String get scheduleEditorEditTitle => 'Edytuj harmonogram';

  @override
  String get scheduleFieldName => 'Nazwa';

  @override
  String get scheduleFieldDays => 'Dni';

  @override
  String get scheduleFieldStart => 'Od';

  @override
  String get scheduleFieldEnd => 'Do';

  @override
  String get scheduleFieldTarget => 'Temperatura docelowa (°C)';

  @override
  String get scheduleFieldHysteresis => 'Histereza (°C)';

  @override
  String get scheduleFieldEnabled => 'Włączony';

  @override
  String get scheduleErrorName => 'Podaj nazwę, najwyżej 120 znaków.';

  @override
  String get scheduleErrorDays => 'Wybierz co najmniej jeden dzień.';

  @override
  String get scheduleErrorTarget => 'Podaj wartość od 0 do 100 °C.';

  @override
  String get scheduleErrorHysteresis => 'Podaj wartość od 1 do 20 °C.';

  @override
  String get scheduleWarnWholeDay =>
      'Początek i koniec są takie same, więc harmonogram obowiązuje przez całą dobę w wybrane dni.';

  @override
  String scheduleWarnWraps(String end) {
    return 'Okno kończy się następnego dnia o $end.';
  }

  @override
  String scheduleWarnOverlap(String names) {
    return 'Nakłada się na: $names. Obowiązuje harmonogram dodany wcześniej.';
  }

  @override
  String get scheduleSave => 'Zapisz';

  @override
  String get scheduleDelete => 'Usuń harmonogram';

  @override
  String get scheduleDeleteConfirmTitle => 'Usunąć harmonogram?';

  @override
  String scheduleDeleteConfirmBody(String name) {
    return 'Harmonogram „$name” zostanie usunięty. Jeśli był aktywny, ogrzewanie wróci do ustawienia domyślnego.';
  }

  @override
  String get scheduleDeleteConfirm => 'Usuń';

  @override
  String get weatherEntryTitle => 'Pogoda i słońce';

  @override
  String get weatherEntrySubtitle =>
      'Prognoza, wschód i zachód słońca, produkcja PV';

  @override
  String get weatherTitle => 'Pogoda i słońce';

  @override
  String get weatherSection => 'Pogoda';

  @override
  String get weatherHourlySection => 'Najbliższe godziny';

  @override
  String get weatherDailySection => 'Najbliższe dni';

  @override
  String get weatherNoDataTitle => 'Brak danych pogodowych';

  @override
  String get weatherNoDataBody =>
      'GI Home nie ma teraz dostępu do internetu albo jeszcze nie pobrał prognozy. Aplikacja działa – sprawdź połączenie urządzenia z internetem.';

  @override
  String get weatherStaleBanner =>
      'Prognoza może być nieaktualna – GI Home nie mógł jej odświeżyć, bo nie ma dostępu do internetu.';

  @override
  String weatherHumidity(String value) {
    return 'Wilgotność $value%';
  }

  @override
  String weatherWind(String speed) {
    return 'Wiatr $speed m/s';
  }

  @override
  String weatherPressure(String value) {
    return 'Ciśnienie $value hPa';
  }

  @override
  String weatherPrecipitation(String value) {
    return 'Opady $value mm';
  }

  @override
  String weatherTemperature(String value) {
    return '$value °C';
  }

  @override
  String weatherHourSemantics(
    String time,
    String temperature,
    String condition,
  ) {
    return '$time: $temperature, $condition';
  }

  @override
  String weatherDaySemantics(
    String day,
    String min,
    String max,
    String precipitation,
    String condition,
  ) {
    return '$day: od $min do $max, opady $precipitation mm, $condition';
  }

  @override
  String weatherTimesHouseZone(String zone) {
    return 'Godziny w strefie czasowej domu ($zone)';
  }

  @override
  String get weatherTimesPhoneZone => 'Godziny w strefie czasowej telefonu';

  @override
  String get weatherDaysUtc => 'Doby liczone według czasu UTC';

  @override
  String get weatherGlyphClearSky => 'Bezchmurnie';

  @override
  String get weatherGlyphFair => 'Pogodnie';

  @override
  String get weatherGlyphPartlyCloudy => 'Częściowe zachmurzenie';

  @override
  String get weatherGlyphCloudy => 'Pochmurno';

  @override
  String get weatherGlyphFog => 'Mgła';

  @override
  String get weatherGlyphShowers => 'Przelotny deszcz';

  @override
  String get weatherGlyphRain => 'Deszcz';

  @override
  String get weatherGlyphThunder => 'Burza';

  @override
  String get weatherGlyphSleetOrSnowShowers =>
      'Deszcz ze śniegiem lub przelotny śnieg';

  @override
  String get weatherGlyphSnow => 'Śnieg';

  @override
  String get weatherGlyphClearNight => 'Pogodna noc';

  @override
  String get weatherGlyphUnknown => 'Nieznany stan pogody';

  @override
  String get solarSection => 'Słońce';

  @override
  String get solarSunrise => 'Wschód';

  @override
  String get solarSunset => 'Zachód';

  @override
  String get solarDayLength => 'Długość dnia';

  @override
  String solarAboveHorizon(String elevation) {
    return 'Słońce nad horyzontem ($elevation°)';
  }

  @override
  String get solarBelowHorizon => 'Słońce pod horyzontem';

  @override
  String get solarNotConfigured =>
      'Ustaw lokalizację domu w panelu GI Home, aby zobaczyć wschód i zachód słońca.';

  @override
  String get solarNoData => 'Brak danych o słońcu.';

  @override
  String get pvForecastSection => 'Prognoza produkcji PV';

  @override
  String pvForecastPeakPower(String power) {
    return 'Moc instalacji $power kWp';
  }

  @override
  String pvForecastDayEnergy(String energy) {
    return '$energy kWh';
  }

  @override
  String pvForecastDayPeak(String power, String time) {
    return 'szczyt $power kW o $time';
  }

  @override
  String get pvForecastNoDataTitle => 'Brak prognozy PV';

  @override
  String get pvForecastNoDataBody =>
      'GI Home nie mógł pobrać prognozy produkcji – możliwe, że nie ma dostępu do internetu.';

  @override
  String get pvHouseTimeNote => 'Godziny w czasie lokalnym domu';

  @override
  String get pvPlanSection => 'Plan grzania PV';

  @override
  String get pvPlanDisabled => 'Plan PV wyłączony';

  @override
  String get pvPlanDisabledBody =>
      'Ogrzewanie nie korzysta z prognozy produkcji PV.';

  @override
  String get pvPlanNoHours => 'Plan PV bez prognozy';

  @override
  String get pvPlanNoHoursBody =>
      'GI Home nie ma teraz prognozy produkcji, więc nie planuje dogrzewania z PV.';

  @override
  String pvPlanMode(String mode) {
    return 'Tryb: $mode';
  }

  @override
  String get pvModeForecastOnly => 'tylko prognoza';

  @override
  String get pvModeLiveInverterOnly => 'tylko odczyt z falownika';

  @override
  String get pvModeHybrid => 'hybrydowy (prognoza i falownik)';

  @override
  String get pvModeUnknown => 'nieznany';

  @override
  String pvPlanBaseTarget(String temperature) {
    return 'Temperatura bazowa $temperature °C';
  }

  @override
  String pvPlanSafeMax(String temperature) {
    return 'Bezpieczne maksimum $temperature °C';
  }

  @override
  String pvPlanBoost(String temperature) {
    return 'Dogrzewanie do $temperature °C';
  }

  @override
  String pvPlanNoBoost(String temperature) {
    return 'Bez dogrzewania, $temperature °C';
  }

  @override
  String pvPlanProduction(String power) {
    return '$power kW';
  }

  @override
  String pvPlanHourSemantics(String time, String production, String state) {
    return '$time: produkcja $production, $state';
  }

  @override
  String pvPlanShowAll(int count) {
    return 'Pokaż wszystkie godziny ($count)';
  }

  @override
  String get pvPlanShowLess => 'Pokaż mniej';

  @override
  String get pvPlanLoadFailed => 'Nie udało się wczytać planu PV';

  @override
  String get historyTitle => 'Historia';

  @override
  String get historyNightEntryTitle => 'Co działo się w nocy?';

  @override
  String get historyNightEntrySubtitle =>
      'Temperatura sterująca z ostatniej doby';

  @override
  String get historyEntityHint => 'pokaż historię';

  @override
  String get historyWindowLabel => 'Zakres';

  @override
  String get historyWindowHour => '1 h';

  @override
  String get historyWindowSixHours => '6 h';

  @override
  String get historyWindowDay => '24 h';

  @override
  String get historyWindowWeek => '7 dni';

  @override
  String get historyWindowHourLong => 'ostatnia godzina';

  @override
  String get historyWindowSixHoursLong => 'ostatnie 6 godzin';

  @override
  String get historyWindowDayLong => 'ostatnia doba';

  @override
  String get historyWindowWeekLong => 'ostatnie 7 dni';

  @override
  String get historyShowTable => 'Pokaż jako tabelę';

  @override
  String get historyShowChart => 'Pokaż wykres';

  @override
  String get historyEmptyTitle => 'Brak zmian w tym okresie';

  @override
  String get historyEmptyBody =>
      'GI Home zapisuje odczyt tylko wtedy, gdy jego wartość się zmienia. Jeśli była stała, historia jest pusta.';

  @override
  String get historyTruncated =>
      'W tym okresie jest więcej zmian, niż aplikacja wczytuje naraz. Wykres pokazuje tylko ich część; wybierz krótszy zakres.';

  @override
  String get historyTextOnly =>
      'To odczyt tekstowy, więc jego historia jest pokazana jako tabela.';

  @override
  String get historyChartLoading => 'Przygotowywanie wykresu';

  @override
  String get historySummaryMin => 'Najniżej';

  @override
  String get historySummaryMax => 'Najwyżej';

  @override
  String get historySummaryLast => 'Ostatnio';

  @override
  String get historySummaryChanges => 'Zmiany';

  @override
  String historyChartSemantics(
    String name,
    String range,
    String min,
    String max,
    String last,
    String time,
    int count,
  ) {
    return 'Wykres: $name, $range. Najniżej $min, najwyżej $max, ostatnio $last o $time. Zapisanych zmian: $count.';
  }

  @override
  String historySwitchSemantics(
    String name,
    String range,
    String last,
    String time,
    int count,
  ) {
    return 'Wykres: $name, $range. Ostatnio $last o $time. Zapisanych przełączeń: $count.';
  }

  @override
  String get historyTableTime => 'Czas';

  @override
  String get historyTableValue => 'Wartość';

  @override
  String historyTableRowSemantics(String time, String value) {
    return '$time: $value';
  }

  @override
  String historyTablePage(int page, int pages) {
    return 'Strona $page z $pages';
  }

  @override
  String get historyTableNewer => 'Nowsze';

  @override
  String get historyTableOlder => 'Starsze';

  @override
  String get errorHistoryRangeInvalid =>
      'GI Home odrzucił ten zakres czasu. Sprawdź datę i godzinę w telefonie.';

  @override
  String get navAttention => 'Uwaga';

  @override
  String get attentionTitle => 'Uwaga';

  @override
  String attentionBadgeSemantics(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sprawy wymaga uwagi',
      many: '$count spraw wymaga uwagi',
      few: '$count sprawy wymagają uwagi',
      one: '1 sprawa wymaga uwagi',
    );
    return '$_temp0';
  }

  @override
  String get attentionEmptyTitle => 'Nic nie wymaga uwagi';

  @override
  String get attentionEmptyBody =>
      'Urządzenia działają i mają kontakt z GI Home.';

  @override
  String get attentionSectionCritical => 'Krytyczne';

  @override
  String get attentionSectionImportant => 'Ważne';

  @override
  String get attentionSectionNotice => 'Do sprawdzenia';

  @override
  String get attentionSectionResolved => 'Rozwiązane w ciągu 24 h';

  @override
  String get attentionAccountTitle => 'Twoje konto';

  @override
  String get attentionMustChangePassword => 'Wymagana zmiana hasła';

  @override
  String attentionResolvedAt(String what, String time) {
    return '$what · rozwiązane o $time';
  }

  @override
  String get offlineSnapshotReadOnly =>
      'Tylko do odczytu: stan urządzeń z ostatniego połączenia.';

  @override
  String get flagConditionalGetTitle => 'Warunkowe pobieranie urządzeń (ETag)';

  @override
  String get flagConditionalGetDescription =>
      'Lista i szczegóły urządzeń są pobierane z nagłówkiem If-None-Match; odpowiedź 304 oszczędza transfer. Zmiana działa od następnej sesji.';

  @override
  String get flagMdnsFallbackTitle =>
      'Wyszukiwanie urządzenia przez multicast DNS';

  @override
  String get flagMdnsFallbackDescription =>
      'Tylko Android. Gdy system nie rozpoznaje nazwy .local, aplikacja pyta o nią bezpośrednio sieć lokalną. Zmiana działa przy następnym wyszukiwaniu.';

  @override
  String get settingsAccountManage => 'Profil i bezpieczeństwo';

  @override
  String get accountTitle => 'Profil i bezpieczeństwo';

  @override
  String get accountProfileSection => 'Profil';

  @override
  String get accountFirstNameLabel => 'Imię';

  @override
  String get accountLastNameLabel => 'Nazwisko (opcjonalnie)';

  @override
  String get accountFirstNameRequired => 'Podaj imię.';

  @override
  String get accountNameTooLong => 'Maksymalnie 100 znaków.';

  @override
  String get accountSave => 'Zapisz zmiany';

  @override
  String get accountSaved => 'Zapisano profil.';

  @override
  String get accountLanguageSection => 'Język konta';

  @override
  String get accountLanguageHint =>
      'Po zalogowaniu aplikacja i panel web używają tego języka, chyba że w ustawieniach aplikacji wybrano inny.';

  @override
  String get accountLanguagePolish => 'Polski';

  @override
  String get accountLanguageEnglish => 'English';

  @override
  String get accountLanguageSaved => 'Zmieniono język konta.';

  @override
  String get accountSecuritySection => 'Bezpieczeństwo';

  @override
  String get accountChangePassword => 'Zmień hasło';

  @override
  String get accountChangePasswordSubtitle =>
      'Inne urządzenia zostaną wylogowane';

  @override
  String get accountSessions => 'Aktywne sesje';

  @override
  String get accountSessionsSubtitle => 'Urządzenia zalogowane na Twoje konto';

  @override
  String get accountRecoveryCode => 'Kod odzyskiwania';

  @override
  String get accountRecoveryCodeSubtitle =>
      'Pozwala ustawić nowe hasło, gdy zapomnisz obecnego';

  @override
  String get changePasswordVoluntaryIntro =>
      'Po zmianie hasła inne urządzenia zostaną wylogowane. Ten telefon pozostanie zalogowany.';

  @override
  String get changePasswordVoluntarySubmit => 'Zmień hasło';

  @override
  String get sessionsTitle => 'Aktywne sesje';

  @override
  String get sessionsThisPhone => 'Ten telefon';

  @override
  String get sessionsUnknownDevice => 'Nieznane urządzenie';

  @override
  String sessionsSignedIn(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Zalogowano $dateString';
  }

  @override
  String sessionsLastUsed(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Ostatnio aktywna $dateString';
  }

  @override
  String sessionsIpAddress(String ip) {
    return 'Adres IP: $ip';
  }

  @override
  String get sessionsRevokeTooltip => 'Wyloguj tę sesję';

  @override
  String get sessionsRevokeTitle => 'Wylogować to urządzenie?';

  @override
  String get sessionsRevokeBody =>
      'Urządzenie będzie musiało zalogować się ponownie.';

  @override
  String get sessionsRevokeCurrentTitle => 'Wylogować ten telefon?';

  @override
  String get sessionsRevokeCurrentBody =>
      'Sesja tego telefonu zostanie zakończona i wrócisz do ekranu logowania.';

  @override
  String get sessionsRevokeConfirm => 'Wyloguj';

  @override
  String get sessionsRevoked => 'Sesja została zakończona.';

  @override
  String get sessionsLogoutAll => 'Wyloguj wszystkie urządzenia';

  @override
  String get sessionsLogoutAllTitle => 'Wylogować wszystkie urządzenia?';

  @override
  String get sessionsLogoutAllBody =>
      'Wszystkie sesje, również na tym telefonie, zostaną zakończone.';

  @override
  String get sessionsEmpty => 'Brak aktywnych sesji.';

  @override
  String sessionsReviewPrompt(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Na Twoim koncie jest jeszcze $count aktywnej sesji.',
      many: 'Na Twoim koncie jest jeszcze $count aktywnych sesji.',
      few: 'Na Twoim koncie są jeszcze $count aktywne sesje.',
      one: 'Na Twoim koncie jest jeszcze 1 aktywna sesja.',
    );
    return '$_temp0';
  }

  @override
  String get sessionsReviewAction => 'Przejrzyj';

  @override
  String get recoveryCodeTitle => 'Kod odzyskiwania';

  @override
  String get recoveryCodeIntro =>
      'Kod odzyskiwania pozwala ustawić nowe hasło na ekranie logowania, gdy zapomnisz obecnego. Nowy kod unieważnia poprzedni.';

  @override
  String get recoveryCodeGenerate => 'Wygeneruj nowy kod';

  @override
  String get recoveryCodeConfirmTitle => 'Wygenerować nowy kod?';

  @override
  String get recoveryCodeConfirmBody =>
      'Poprzedni kod przestanie działać. Nowy kod zobaczysz tylko raz.';

  @override
  String get recoveryCodeConfirm => 'Wygeneruj';

  @override
  String get recoveryCodeShownOnce =>
      'Ten kod jest pokazywany tylko raz. Zapisz go w bezpiecznym miejscu, np. w menedżerze haseł.';

  @override
  String get recoveryCodeCopy => 'Kopiuj kod';

  @override
  String get recoveryCodeCopied =>
      'Skopiowano. Schowek zostanie wyczyszczony za minutę.';

  @override
  String get recoveryCodeHidden =>
      'Kod jest ukryty, gdy ekran jest nagrywany lub aplikacja działa w tle.';

  @override
  String get recoveryCodeAcknowledge => 'Zapisałem kod w bezpiecznym miejscu';

  @override
  String get recoveryCodeDone => 'Gotowe';

  @override
  String get recoveryCodeLeaveBlocked =>
      'Najpierw potwierdź, że kod został zapisany.';

  @override
  String get recoveryRotatePromptTitle => 'Wygeneruj nowy kod odzyskiwania';

  @override
  String get recoveryRotatePromptBody =>
      'Hasło zostało ustawione kodem odzyskiwania, który nadal działa. Wygeneruj nowy kod, aby poprzedni przestał działać.';

  @override
  String get recoveryRotatePromptLater => 'Później';

  @override
  String get loginForgotPassword => 'Nie pamiętasz hasła?';

  @override
  String get recoveryResetTitle => 'Odzyskiwanie hasła';

  @override
  String get recoveryResetHidden =>
      'Formularz jest ukryty, gdy ekran jest nagrywany lub aplikacja działa w tle.';

  @override
  String get recoveryResetIntro =>
      'Podaj e-mail konta, kod odzyskiwania i nowe hasło. Po zmianie wszystkie urządzenia zostaną wylogowane.';

  @override
  String get recoveryResetCodeLabel => 'Kod odzyskiwania';

  @override
  String get recoveryResetCodeHelper =>
      '8 grup po 4 znaki oddzielonych myślnikami, np. 1A2B-3C4D-…';

  @override
  String get recoveryResetCodeRequired => 'Podaj kod odzyskiwania.';

  @override
  String get recoveryResetCodeMalformed =>
      'Kod ma postać 8 grup po 4 znaki (0–9, A–F) oddzielonych myślnikami.';

  @override
  String get recoveryResetSubmit => 'Ustaw nowe hasło';

  @override
  String get recoveryResetInvalid =>
      'Nie udało się ustawić hasła. Sprawdź e-mail i kod odzyskiwania.';

  @override
  String get recoveryResetRateLimited =>
      'Zbyt wiele prób. Spróbuj za kilka minut.';

  @override
  String get recoveryResetDoneTitle => 'Hasło zostało zmienione';

  @override
  String get recoveryResetDoneBody =>
      'Zaloguj się nowym hasłem. Po zalogowaniu wygeneruj nowy kod odzyskiwania, bo obecny nadal działa.';

  @override
  String get recoveryResetGoToLogin => 'Przejdź do logowania';

  @override
  String get recoveryResetBack => 'Wróć do logowania';

  @override
  String get errorHttpsRequired =>
      'To urządzenie wymaga połączenia szyfrowanego (https://), którego aplikacja jeszcze nie obsługuje. Użyj adresu bez szyfrowania w sieci domowej, np. 192.168.1.20:3000.';

  @override
  String get connectErrorUnreachable =>
      'Nie znaleziono GI Home pod tym adresem. Sprawdź, czy telefon jest w tej samej sieci Wi-Fi co urządzenie (nie w sieci dla gości), i wpisz jego adres IP, np. 192.168.1.20:3000.';

  @override
  String get connectHelpLink => 'Gdzie znajdę adres?';

  @override
  String get connectHelpTitle => 'Gdzie znajdę adres GI Home?';

  @override
  String get connectHelpSameWifi =>
      'Telefon musi być w tej samej sieci Wi-Fi co GI Home. Sieć dla gości i transmisja danych komórkowych nie działają.';

  @override
  String get connectHelpRouter =>
      'Adres IP urządzenia sprawdzisz na liście podłączonych urządzeń w panelu routera, np. 192.168.1.20.';

  @override
  String get connectHelpPort =>
      'Jeśli samo IP nie działa, dopisz port: 192.168.1.20:3000. Aplikacja sama sprawdza porty 80 i 3000.';

  @override
  String get connectHelpLocalName =>
      'W gotowym urządzeniu GI Home zwykle działa też nazwa gi-home.local, ale nie na każdym telefonie. Adres IP zawsze zadziała.';

  @override
  String get connectHelpClose => 'Zamknij';

  @override
  String get automationsTitle => 'Automatyzacje';

  @override
  String get automationsSubtitle =>
      'Reguły reagujące na dane z podłączonych urządzeń.';

  @override
  String get automationsEmpty =>
      'Nie skonfigurowano jeszcze żadnych automatyzacji. Reguły tworzy się w panelu webowym.';

  @override
  String get automationsLoadError => 'Nie udało się wczytać automatyzacji.';

  @override
  String get automationsNoAccess =>
      'Automatyzacjami zarządzają tylko właściciel i administrator.';

  @override
  String get automationsEnabledBadge => 'Włączona';

  @override
  String get automationsDisabledBadge => 'Wyłączona';

  @override
  String automationsSwitchLabel(String name, String state) {
    return 'Automatyzacja $name, $state';
  }

  @override
  String get automationsStateOn => 'włączona';

  @override
  String get automationsStateOff => 'wyłączona';

  @override
  String get automationsSwitchPending => 'Zapisywanie zmiany…';

  @override
  String automationsLastRun(String when) {
    return 'Ostatnie uruchomienie: $when';
  }

  @override
  String get automationsNotRunYet => 'Jeszcze nie uruchomiono';

  @override
  String automationsNeedsAttention(String reason) {
    return 'Wymaga uwagi: $reason';
  }

  @override
  String automationsErrorCode(String code) {
    return 'Kod: $code';
  }

  @override
  String get automationsErrorHeatingSuspended =>
      'Ogrzewanie jest wstrzymane, włączenie zostało zablokowane.';

  @override
  String get automationsErrorEntityNotFound =>
      'Reguła odwołuje się do elementu, którego nie ma na urządzeniu.';

  @override
  String get automationsErrorExecutionFailed =>
      'Nie udało się wykonać akcji reguły.';

  @override
  String get automationsErrorDevice =>
      'Urządzenie nie przyjęło polecenia lub nie odpowiedziało.';

  @override
  String get automationsErrorOther =>
      'Ostatnie uruchomienie zakończyło się błędem.';

  @override
  String get automationsHistory => 'Historia wykonań';

  @override
  String get automationsNoExecutions =>
      'Nie odnotowano jeszcze żadnych wykonań.';

  @override
  String get automationsExecutionSent => 'Polecenie wysłane';

  @override
  String get automationsExecutionRunning => 'W toku';

  @override
  String get automationsExecutionUnknown => 'Nieznany wynik';

  @override
  String automationsExecutionFailed(String reason) {
    return 'Nie wykonano: $reason';
  }

  @override
  String automationsExecutionLine(String when, String result) {
    return '$when: $result';
  }

  @override
  String get automationsToggledOn => 'Automatyzacja włączona';

  @override
  String get automationsToggledOff => 'Automatyzacja wyłączona';

  @override
  String get automationsToggleError =>
      'Nie udało się zaktualizować automatyzacji';

  @override
  String get automationsGone =>
      'Tej automatyzacji nie ma już na urządzeniu. Lista została odświeżona.';

  @override
  String get automationsDeleted => 'Automatyzacja usunięta';

  @override
  String get automationsDeleteError => 'Nie udało się usunąć automatyzacji';

  @override
  String get automationsDeleteAction => 'Usuń';

  @override
  String get automationsDeleteTitle => 'Usunąć tę automatyzację?';

  @override
  String automationsDeleteBody(String name) {
    return '„$name” zostanie trwale usunięta razem z historią wykonań i przestanie reagować na zdarzenia urządzeń. Tej operacji nie można cofnąć.';
  }

  @override
  String get automationsDeleteConfirm => 'Usuń automatyzację';

  @override
  String automationsEnableTitle(String name) {
    return 'Włączyć automatyzację „$name”?';
  }

  @override
  String get automationsEnableConfirm => 'Włącz automatyzację';

  @override
  String get consequenceAutomationSwitchesRelays =>
      'Po włączeniu reguła sama przełącza przekaźniki, także kotła i pompy, gdy zajdą opisane w niej zdarzenia.';

  @override
  String get consequenceAutomationDryRunDiffers =>
      'W trybie testowym urządzenia GI Edge przekaźniki pozostają wyłączone, ale starsze urządzenia ESPHome przełączają się naprawdę.';

  @override
  String get consequenceAutomationSuspendedBlocksOn =>
      'Wstrzymane ogrzewanie blokuje włączanie, ale nie wyłączanie.';

  @override
  String automationDescribeWhenThen(String trigger, String actions) {
    return 'Gdy $trigger, wtedy $actions.';
  }

  @override
  String automationDescribeWhenIfThen(
    String trigger,
    String conditions,
    String actions,
  ) {
    return 'Gdy $trigger, jeśli $conditions, wtedy $actions.';
  }

  @override
  String get automationCustomRule =>
      'Reguła niestandardowa. Jej szczegóły są w panelu webowym.';

  @override
  String automationTriggerChanged(String target) {
    return 'zmieni się wartość: $target';
  }

  @override
  String automationTriggerThreshold(
    String target,
    String operator,
    String value,
  ) {
    return '$target będzie $operator $value';
  }

  @override
  String automationConditionCompare(
    String target,
    String operator,
    String value,
  ) {
    return '$target jest $operator $value';
  }

  @override
  String automationConditionOn(String target) {
    return '$target jest włączone';
  }

  @override
  String automationConditionOff(String target) {
    return '$target jest wyłączone';
  }

  @override
  String automationActionOn(String target) {
    return 'włącz $target';
  }

  @override
  String automationActionOff(String target) {
    return 'wyłącz $target';
  }

  @override
  String get automationOpGt => 'powyżej';

  @override
  String get automationOpGte => 'co najmniej';

  @override
  String get automationOpLt => 'poniżej';

  @override
  String get automationOpLte => 'najwyżej';

  @override
  String get automationOpEq => 'równe';

  @override
  String get automationOpNe => 'inne niż';

  @override
  String get automationTargetUnknown => 'nieznany element';

  @override
  String get automationRoleCirculationPump => 'pompa obiegowa';

  @override
  String get settingsAutomationsSubtitle =>
      'Włączanie, wyłączanie i usuwanie reguł';

  @override
  String get roomsTitle => 'Pomieszczenia';

  @override
  String get settingsRoomsSubtitle =>
      'Nazwy pomieszczeń i przypisanie urządzeń';

  @override
  String get roomsEmptyTitle => 'Utwórz pierwsze pomieszczenie';

  @override
  String get roomsEmptyBody =>
      'Pomieszczenia porządkują urządzenia na ekranie głównym.';

  @override
  String get roomsEmptyReadOnly =>
      'Nie ma jeszcze żadnych pomieszczeń. Dodaje je właściciel lub administrator.';

  @override
  String get roomsLoadError => 'Nie udało się wczytać pomieszczeń.';

  @override
  String get roomsAdd => 'Dodaj pomieszczenie';

  @override
  String roomsEdit(String name) {
    return 'Edytuj $name';
  }

  @override
  String get roomsNoDescription => 'Brak opisu';

  @override
  String get roomsCreateTitle => 'Utwórz pomieszczenie';

  @override
  String get roomsEditTitle => 'Edytuj pomieszczenie';

  @override
  String get roomsNameLabel => 'Nazwa pomieszczenia';

  @override
  String get roomsNameHint => 'Własna nazwa pomieszczenia';

  @override
  String get roomsDescriptionLabel => 'Opis';

  @override
  String get roomsDescriptionHint => 'Opcjonalny opis';

  @override
  String get roomsPresetsLabel => 'Szybki wybór nazwy';

  @override
  String get roomsPresetLivingRoom => 'Salon';

  @override
  String get roomsPresetKitchen => 'Kuchnia';

  @override
  String get roomsPresetBedroom => 'Sypialnia';

  @override
  String get roomsPresetBathroom => 'Łazienka';

  @override
  String get roomsPresetGarage => 'Garaż';

  @override
  String get roomsPresetUtility => 'Pomieszczenie gospodarcze';

  @override
  String get roomsNameRequired => 'Podaj nazwę pomieszczenia';

  @override
  String get roomsNameTooLong => 'Nazwa może mieć najwyżej 120 znaków';

  @override
  String get roomsDescriptionTooLong => 'Opis może mieć najwyżej 500 znaków';

  @override
  String get roomsNameTaken => 'Pomieszczenie o tej nazwie już istnieje';

  @override
  String get roomsFormInvalid =>
      'Serwer odrzucił te dane. Sprawdź nazwę i opis.';

  @override
  String get roomsSave => 'Zapisz';

  @override
  String roomsAdded(String name) {
    return 'Dodano: $name';
  }

  @override
  String get roomsUpdated => 'Pomieszczenie zaktualizowane';

  @override
  String get roomsGone =>
      'To pomieszczenie już nie istnieje. Odświeżyliśmy listę.';

  @override
  String get roomsMoved => 'Zmieniono pomieszczenie urządzenia';

  @override
  String get roomsPickerTitle => 'Pomieszczenie urządzenia';

  @override
  String get roomsPickerNone => 'Brak pomieszczeń do wyboru.';

  @override
  String roomsPickerSemantics(String room) {
    return 'Zmień pomieszczenie, teraz: $room';
  }

  @override
  String get roomsCreateCta => 'Utwórz pomieszczenie';

  @override
  String get updatesTitle => 'Aktualizacje';

  @override
  String get updatesApplianceHeading => 'Appliance (Core/UI)';

  @override
  String get updatesAvailable => 'Dostępna aktualizacja';

  @override
  String get updatesUpToDate => 'Aktualne';

  @override
  String get updatesUnknown => 'Brak danych o aktualizacjach';

  @override
  String get updatesUnknownBody =>
      'Urządzenie nie ma skonfigurowanego sprawdzania aktualizacji albo nie sprawdziło ich jeszcze ani razu.';

  @override
  String updatesServiceVersions(String service, String from, String to) {
    return '$service: wersja $from → $to';
  }

  @override
  String updatesServiceNewVersion(String service, String to) {
    return '$service: nowa wersja $to';
  }

  @override
  String updatesServiceNoVersion(String service) {
    return '$service: dostępna nowa wersja';
  }

  @override
  String updatesLastCheck(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat(
      'd MMM y, HH:mm',
      localeName,
    );
    final String dateString = dateDateFormat.format(date);

    return 'Ostatnie sprawdzenie: $dateString';
  }

  @override
  String updatesLastError(String error) {
    return 'Ostatni błąd sprawdzania: $error';
  }

  @override
  String get updatesInstallInfo =>
      'Instalacja aktualizacji odbywa się w panelu webowym.';

  @override
  String get updatesLoadError => 'Nie udało się sprawdzić aktualizacji';

  @override
  String get updatesRetry => 'Spróbuj ponownie';

  @override
  String get viewOnlyHomeRole =>
      'Twoja rola w tym domu pozwala tu tylko na podgląd.';

  @override
  String get viewOnlyUnconfirmed =>
      'Nie potwierdzono jeszcze Twoich uprawnień w tym domu, więc zmiany są wyłączone.';

  @override
  String get automationsUnavailable =>
      'Ta automatyzacja nie jest dostępna. Lista i uprawnienia zostały odświeżone.';

  @override
  String get errorHomeForbidden =>
      'Twoja rola w tym domu nie pozwala na tę czynność.';

  @override
  String get errorHomeNotFound =>
      'Ten dom nie istnieje albo nie masz już do niego dostępu.';

  @override
  String get errorHomeRequired =>
      'GI Home nie wie, którego domu dotyczy ta czynność. Odśwież ekran i spróbuj ponownie.';

  @override
  String get homesRoleOwner => 'Właściciel domu';

  @override
  String get homesRoleMember => 'Domownik';

  @override
  String get homesRoleViewer => 'Tylko podgląd';

  @override
  String get homesRoleService => 'Dostęp serwisowy';

  @override
  String get homesRoleUnknown => 'Rola nieznana';

  @override
  String homesYourRole(String role) {
    return 'Twoja rola: $role';
  }

  @override
  String get homesSection => 'Dom';

  @override
  String get homesSwitch => 'Zmień dom';

  @override
  String get homesPickTitle => 'Wybierz dom';

  @override
  String get homesPickBody =>
      'Masz dostęp do kilku domów. Wybierz ten, który chcesz teraz obsługiwać. Później możesz go zmienić.';

  @override
  String get homesSwitchBlocked =>
      'Poczekaj na wynik wysłanego polecenia, zanim zmienisz dom.';

  @override
  String get homesNoneTitle => 'Brak dostępu';

  @override
  String get homesNoneBody =>
      'To konto nie ma jeszcze dostępu do żadnego domu w tym urządzeniu GI Home. Dostęp musi nadać właściciel. Gdy to zrobi, odśwież ten ekran.';

  @override
  String get homesRefresh => 'Odśwież';

  @override
  String get homesLeftScreen =>
      'Ten ekran dotyczył innego domu albo domu, do którego nie masz już dostępu.';

  @override
  String get homesCommandAbandoned =>
      'Dom zmienił się, zanim wynik polecenia był znany. Nie zakładaj, że zostało wykonane: sprawdź stan urządzenia w poprzednim domu.';

  @override
  String get homesEnvironmentRequiredTitle =>
      'Nie wiadomo, którego domu dotyczą dane';

  @override
  String get homesEnvironmentRequiredBody =>
      'Odśwież, aby ponownie odczytać swoje domy.';

  @override
  String get homesEnvironmentGoneTitle => 'Ten dom nie jest już dostępny';

  @override
  String get instancesTitle => 'Moje GI Home';

  @override
  String get instancesSettingsSubtitle =>
      'Dodawanie, przełączanie i usuwanie urządzeń';

  @override
  String get instancesActive => 'W użyciu';

  @override
  String get instancesAdd => 'Dodaj GI Home';

  @override
  String instancesOptions(String name) {
    return 'Opcje: $name';
  }

  @override
  String get instancesRename => 'Zmień nazwę';

  @override
  String get instancesRenameTitle => 'Nazwa na tym telefonie';

  @override
  String get instancesRenameLabel => 'Nazwa';

  @override
  String get instancesRenameHelper => 'Puste pole przywraca nazwę urządzenia.';

  @override
  String get instancesRenameSave => 'Zapisz';

  @override
  String get instancesRemove => 'Usuń z telefonu';

  @override
  String get instancesRemoveTitle => 'Usunąć GI Home?';

  @override
  String instancesRemoveBody(String name) {
    return 'Spowoduje wylogowanie i usunięcie danych GI Home „$name” z tego telefonu. Pozostałe urządzenia zostają bez zmian.';
  }

  @override
  String instancesRemoveBodyTry(String name) {
    return 'Dane GI Home „$name” zostaną usunięte z tego telefonu. Aplikacja spróbuje się wylogować; jeśli urządzenie nie odpowie, sesja pozostanie tam aktywna, dopóki nie wygaśnie. Pozostałe urządzenia zostają bez zmian.';
  }

  @override
  String instancesRemoveBodyNoLogout(String name) {
    return 'Dane GI Home „$name” zostaną usunięte z tego telefonu. Teraz nie da się wylogować na urządzeniu, więc sesja pozostanie tam aktywna, dopóki nie wygaśnie (najpóźniej po 30 dniach). Pozostałe urządzenia zostają bez zmian.';
  }

  @override
  String get instancesRemoving => 'Usuwanie urządzenia…';

  @override
  String get instancesBusy => 'Poczekaj na zakończenie polecenia.';

  @override
  String get boilerScreenTitle => 'GI Boiler';

  @override
  String get boilerEntryTitle => 'GI Boiler: podgląd instalacji';

  @override
  String get boilerEntrySubtitle => 'Podgląd, tylko odczyt';

  @override
  String get boilerObservationPill => 'Tryb obserwacji';

  @override
  String get boilerReadOnlyPill => 'Tylko odczyt';

  @override
  String get boilerObservationBanner =>
      'Tryb obserwacji — kotłem steruje dotychczasowy sterownik';

  @override
  String get boilerWarnModeUnknown =>
      'Nie potwierdzono trybu urządzenia. Ekran pozostaje tylko do odczytu.';

  @override
  String get boilerWarnModeNotShadow =>
      'Urządzenie zgłasza tryb inny niż obserwacja. Ekran pozostaje tylko do odczytu, a wartości mogą nie być hipotetyczne.';

  @override
  String get boilerWarnArmed =>
      'Uwaga: sterownik zgłasza uzbrojone wyjścia, więc to nie jest wyłącznie obserwacja i kocioł może być sterowany. Nic tu nie można zmienić.';

  @override
  String get boilerWarnActuator =>
      'Urządzenie podaje stan wyjść, którego ta aplikacja nie pokazuje. Ekran pozostaje tylko do odczytu.';

  @override
  String get boilerNoDataBanner =>
      'Brak aktualnych danych z urządzenia. Wartości pojawią się, gdy nadejdą nowe odczyty.';

  @override
  String get boilerConfigUnavailable =>
      'Konfiguracja urządzenia jest niedostępna. Pokazuję tylko odczyty.';

  @override
  String get boilerTileHome => 'Dom';

  @override
  String get boilerTileOutdoor => 'Na zewnątrz';

  @override
  String get boilerTileForecast => 'Prognoza';

  @override
  String boilerSetpointValue(String value) {
    return 'zadana $value';
  }

  @override
  String get boilerNoValue => '--';

  @override
  String get boilerNoCurrentData => 'brak aktualnych danych';

  @override
  String boilerAgeSeconds(int seconds) {
    return '$seconds s temu';
  }

  @override
  String boilerLastReading(String age) {
    return 'ostatni odczyt $age';
  }

  @override
  String boilerTemperatureValue(String value) {
    return '$value °C';
  }

  @override
  String boilerPercentValue(String value) {
    return '$value%';
  }

  @override
  String boilerEstimateKg(String value) {
    return '~ $value kg szac.';
  }

  @override
  String get boilerMeasurementsSection => 'Pomiary';

  @override
  String get boilerLabelBoiler => 'Kocioł (zasilanie)';

  @override
  String get boilerLabelReturn => 'Powrót';

  @override
  String get boilerLabelValve => 'Za zaworem';

  @override
  String get boilerLabelDhw => 'CWU (zasobnik)';

  @override
  String get boilerLabelRoom => 'Pomieszczenie';

  @override
  String get boilerLabelOutdoor => 'Zewnętrzna';

  @override
  String get boilerLabelFlueSurface => 'Temperatura czopucha';

  @override
  String get boilerLabelFlueGas => 'Temperatura spalin';

  @override
  String get boilerLabelFeeder => 'Temperatura podajnika';

  @override
  String get boilerLabelFuel => 'Paliwo w zasobniku';

  @override
  String get boilerOriginMeasured => 'pomiar';

  @override
  String get boilerOriginSimulated => 'symulacja';

  @override
  String get boilerOriginComputed => 'obliczone, hipotetyczne';

  @override
  String get boilerComputedSection =>
      'Obliczone przez sterownik (hipotetyczne)';

  @override
  String get boilerLabelState => 'Stan regulatora';

  @override
  String get boilerLabelEffectiveSetpoint =>
      'Temperatura zadana kotła (obliczona)';

  @override
  String get boilerLabelPower => 'Zapotrzebowanie mocy';

  @override
  String get boilerLabelFeederCmd => 'Podajnik: polecenie obliczone';

  @override
  String get boilerLabelFanCmd => 'Dmuchawa: polecenie obliczone';

  @override
  String get boilerLabelPumpCoCmd => 'Pompa CO: polecenie obliczone';

  @override
  String get boilerLabelPumpDhwCmd => 'Pompa CWU: polecenie obliczone';

  @override
  String get boilerLabelValveCmd => 'Zawór 4-drogowy: polecenie obliczone';

  @override
  String get boilerLabelWeatherTarget => 'Zasilanie wg pogody';

  @override
  String get boilerCmdRequested => 'tak (hipotet.)';

  @override
  String get boilerCmdNotRequested => 'nie (hipotet.)';

  @override
  String get boilerValveOpen => 'otwieranie (hipotet.)';

  @override
  String get boilerValveClose => 'zamykanie (hipotet.)';

  @override
  String get boilerValveHold => 'bez zmiany (hipotet.)';

  @override
  String get boilerStateOff => 'wyłączony';

  @override
  String get boilerStateIgnition => 'rozpalanie';

  @override
  String get boilerStateWorking => 'praca';

  @override
  String get boilerStateSustain => 'podtrzymanie';

  @override
  String get boilerStateExtinction => 'wygaszanie';

  @override
  String get boilerStateAlarm => 'alarm';

  @override
  String get boilerAlarmsSection => 'Alarmy';

  @override
  String get boilerAlarmsNone => 'Brak alarmów';

  @override
  String get boilerAlarmBoilerSensor => 'Czujnik kotła';

  @override
  String get boilerAlarmOverheat => 'Przegrzanie';

  @override
  String get boilerAlarmFeederOverheat => 'Przegrzanie podajnika';

  @override
  String get boilerAlarmIgnitionFailed => 'Nieudane rozpalanie';

  @override
  String get boilerAlarmHardwareNotApproved => 'Sprzęt niezatwierdzony';

  @override
  String get boilerAlarmValveBlocked => 'Blokada zaworu';

  @override
  String get boilerAlarmNoFuel => 'Brak paliwa';

  @override
  String get boilerAlarmCombustionOutage =>
      'Podejrzenie wygaśnięcia ognia: zatrzymanie nadzorowane, zatrzaśnięte, wymaga potwierdzenia na urządzeniu';

  @override
  String get boilerAlarmHardOverheat => 'Twarde przegrzanie (95 °C)';

  @override
  String boilerAlarmUnknownBit(int bit) {
    return 'Nieznany alarm (bit $bit)';
  }

  @override
  String get boilerDiagnosticsSection => 'Diagnostyka';

  @override
  String get boilerLabelSupervisor => 'Nadzór spalania';

  @override
  String get boilerSupervisorOk => 'w normie';

  @override
  String get boilerSupervisorFeedLimited => 'ograniczone podawanie';

  @override
  String get boilerSupervisorSuspectedOutage => 'podejrzenie wygaśnięcia';

  @override
  String get boilerSupervisorConfirmedOutage => 'potwierdzone wygaśnięcie';

  @override
  String get boilerLabelConfigRevision => 'Rewizja konfiguracji';

  @override
  String get boilerLabelConfigFresh => 'Konfiguracja z urządzenia';

  @override
  String get boilerConfigFresh => 'aktualna';

  @override
  String get boilerConfigNotFresh => 'nieaktualna';

  @override
  String get boilerLabelDeviceMode => 'Tryb urządzenia';

  @override
  String get boilerFooterNote =>
      'Wartości hipotetyczne to wynik obliczeń sterownika w trybie obserwacji. Nie opisują rzeczywistych wyjść ani pracy kotła.';

  @override
  String get boilerReadOnlyNote =>
      'Tylko odczyt: ten ekran niczego nie zmienia.';

  @override
  String get boilerSchemaHopper => 'Zasobnik';

  @override
  String get boilerSchemaFeeder => 'Podajnik';

  @override
  String get boilerSchemaBoiler => 'Kocioł';

  @override
  String get boilerSchemaFan => 'Dmuchawa';

  @override
  String get boilerSchemaValve => 'Zawór 4-dr.';

  @override
  String get boilerSchemaPumpCo => 'Pompa CO';

  @override
  String get boilerSchemaDhw => 'CWU';

  @override
  String get boilerSchemaReturn => 'Powrót';

  @override
  String get boilerSchemaHypothetical => 'hipotet.';

  @override
  String boilerSchemaSemantics(
    String boiler,
    String returnTemp,
    String valve,
    String dhw,
  ) {
    return 'Schemat instalacji. Kocioł $boiler, powrót $returnTemp, za zaworem $valve, CWU $dhw. Polecenia obliczone są hipotetyczne i nie opisują rzeczywistych wyjść.';
  }

  @override
  String get boilerArmedPill => 'Uzbrojone wyjścia';

  @override
  String get boilerOriginComputedArmed => 'obliczone';

  @override
  String get boilerComputedSectionArmed => 'Obliczone przez sterownik';

  @override
  String get boilerCmdRequestedArmed => 'tak';

  @override
  String get boilerCmdNotRequestedArmed => 'nie';

  @override
  String get boilerValveOpenArmed => 'otwieranie';

  @override
  String get boilerValveCloseArmed => 'zamykanie';

  @override
  String get boilerValveHoldArmed => 'bez zmiany';

  @override
  String get boilerFooterNoteArmed =>
      'Polecenia to wynik obliczeń sterownika, który zgłasza uzbrojone wyjścia. Aplikacja nie pokazuje stanu wyjść i nie potwierdza, jak pracuje kocioł.';

  @override
  String get boilerSchemaComputedArmed => 'obl.';

  @override
  String boilerSchemaSemanticsArmed(
    String boiler,
    String returnTemp,
    String valve,
    String dhw,
  ) {
    return 'Schemat instalacji. Kocioł $boiler, powrót $returnTemp, za zaworem $valve, CWU $dhw. Sterownik zgłasza uzbrojone wyjścia; schemat nie pokazuje ich stanu.';
  }

  @override
  String get boilerNotABoiler => 'To urządzenie nie jest GI Boiler.';

  @override
  String get eventsEntryTitle => 'Zdarzenia urządzenia';

  @override
  String get eventsEntrySubtitle => 'Dziennik zgłaszany przez urządzenie';

  @override
  String get eventsScreenTitle => 'Zdarzenia';

  @override
  String get eventsEmptyTitle => 'Brak zapisanych zdarzeń';

  @override
  String get eventsEmptyBody =>
      'GI Core nie otrzymał od tego urządzenia żadnych zdarzeń.';

  @override
  String get eventsUnsupported =>
      'Ta wersja GI Core nie udostępnia zdarzeń urządzeń.';

  @override
  String eventsShowing(int count) {
    return 'Najnowsze zdarzenia: $count, od najnowszego.';
  }

  @override
  String get eventsMayBeMore => 'Mogą istnieć starsze zdarzenia niż pokazane.';

  @override
  String get eventsMore => 'Pokaż więcej zdarzeń';

  @override
  String eventsTruncatedFinal(int count) {
    return 'GI Core nie zwraca starszych zdarzeń niż te $count.';
  }

  @override
  String get eventSeverityTrace => 'Śledzenie';

  @override
  String get eventSeverityDebug => 'Diagnostyka';

  @override
  String get eventSeverityInfo => 'Informacja';

  @override
  String get eventSeverityNotice => 'Uwaga';

  @override
  String get eventSeverityWarning => 'Ostrzeżenie';

  @override
  String get eventSeverityError => 'Błąd';

  @override
  String get eventSeverityCritical => 'Krytyczne';

  @override
  String get eventSeverityFatal => 'Awaria';

  @override
  String get eventSeverityUnknown => 'Nieznany poziom';

  @override
  String get eventModuleNetwork => 'Sieć';

  @override
  String get eventModuleWifi => 'Wi-Fi';

  @override
  String get eventModuleOta => 'Aktualizacja (OTA)';

  @override
  String get eventModuleSafety => 'Bezpieczeństwo pracy';

  @override
  String get eventModuleWatchdog => 'Watchdog';

  @override
  String get eventModuleSensors => 'Czujniki';

  @override
  String get eventModuleRelay => 'Przekaźniki';

  @override
  String get eventModuleModbus => 'Modbus';

  @override
  String get eventModuleConfig => 'Konfiguracja';

  @override
  String get eventModuleSystem => 'System';

  @override
  String get eventModuleHeating => 'Ogrzewanie';

  @override
  String get eventModuleTransport => 'Transport';

  @override
  String get eventModuleStorage => 'Pamięć';

  @override
  String get eventModuleSecurity => 'Zabezpieczenia';

  @override
  String eventEntryId(String id) {
    return 'Wpis $id';
  }

  @override
  String eventReceived(String time) {
    return 'Odebrano $time';
  }

  @override
  String eventSemantics(
    String severity,
    String module,
    String code,
    String time,
  ) {
    return '$severity, $module, $code, odebrano $time';
  }

  @override
  String get homesManageEntryTitle => 'Dom i członkowie';

  @override
  String get homesManageEntrySubtitle => 'Członkowie, role, dołączanie do domu';

  @override
  String get homesManageTitle => 'Dom i członkowie';

  @override
  String get homesManageYourHomes => 'Twoje domy';

  @override
  String get homesManageCurrent => 'Bieżący dom';

  @override
  String membersSection(String home) {
    return 'Członkowie: $home';
  }

  @override
  String membersOwnerOnly(String home) {
    return 'Członków domu $home widzi i zmienia tylko jego właściciel.';
  }

  @override
  String get membersYou => 'Ty';

  @override
  String membersMenu(String name) {
    return 'Działania dla: $name';
  }

  @override
  String membersMakeRole(String role) {
    return 'Zmień rolę na: $role';
  }

  @override
  String get membersRemove => 'Usuń z domu';

  @override
  String membersRemoveTitle(String name) {
    return 'Usunąć: $name?';
  }

  @override
  String get membersRemoveBody =>
      'Ta osoba straci dostęp do tego domu. Wróci tylko z nowym zaproszeniem.';

  @override
  String get membersRemoveConfirm => 'Usuń';

  @override
  String membersPromoteTitle(String name) {
    return 'Nadać rolę właściciela: $name?';
  }

  @override
  String get membersPromoteBody =>
      'Właściciel widzi wszystkich członków domu i może nimi zarządzać.';

  @override
  String get membersPromoteConfirm => 'Nadaj rolę';

  @override
  String get membersLeave => 'Opuść ten dom';

  @override
  String get membersLeaveOnlyOwner =>
      'Jesteś jedynym właścicielem. Najpierw nadaj rolę właściciela komuś innemu.';

  @override
  String membersLeaveTitle(String home) {
    return 'Opuścić dom: $home?';
  }

  @override
  String get membersLeaveBody =>
      'Stracisz dostęp do tego domu. Wrócisz tylko z nowym zaproszeniem.';

  @override
  String get membersLeaveConfirm => 'Opuść';

  @override
  String get membersRoleChanged => 'Rola zmieniona.';

  @override
  String get membersRemoved => 'Członek usunięty z domu.';

  @override
  String get membersLeft => 'Opuszczono dom.';

  @override
  String get membersLastOwner =>
      'Dom musi mieć co najmniej jednego właściciela. Najpierw nadaj rolę właściciela komuś innemu.';

  @override
  String get membersInviteUnavailable =>
      'Zapraszanie osób nie jest jeszcze dostępne w aplikacji.';

  @override
  String get inviteAcceptTitle => 'Przyjmij zaproszenie';

  @override
  String get inviteAcceptSubtitle =>
      'Dołącz do domu za pomocą kodu zaproszenia';

  @override
  String get inviteTokenLabel => 'Kod zaproszenia';

  @override
  String get inviteTokenHelp =>
      'Wklej kod od właściciela domu. Działa jednorazowo i tylko dla konta, do którego został wysłany.';

  @override
  String get inviteAcceptConfirm => 'Dołącz';

  @override
  String get inviteInvalid =>
      'Zaproszenie jest nieprawidłowe, wygasło albo zostało wysłane na inne konto.';

  @override
  String inviteAccepted(String role) {
    return 'Dołączono do domu. Twoja rola: $role.';
  }

  @override
  String homeBoilerSubtitle(String name) {
    return '$name · podgląd, bez sterowania z aplikacji';
  }

  @override
  String homesRenameAction(String home) {
    return 'Zmień nazwę domu $home';
  }

  @override
  String get homesRenameTitle => 'Zmiana nazwy domu';

  @override
  String get homesRenameLabel => 'Nazwa domu';

  @override
  String get homesRenameInvalid => 'Wpisz nazwę od 1 do 80 znaków.';

  @override
  String get homesRenameConfirm => 'Zapisz';

  @override
  String get homesRenamed => 'Zmieniono nazwę domu.';

  @override
  String homesMoveSection(String home) {
    return 'Urządzenia w domu $home';
  }

  @override
  String get homesMoveNoTarget =>
      'Aby przenieść urządzenie, musisz być właścicielem także drugiego domu.';

  @override
  String get homesMoveEmpty => 'W tym domu nie ma urządzeń.';

  @override
  String get homesMoveAction => 'Przenieś do innego domu';

  @override
  String homesMovePick(String device) {
    return 'Dokąd przenieść: $device?';
  }

  @override
  String homesMoveTitle(String device) {
    return 'Przenieść urządzenie $device?';
  }

  @override
  String homesMoveBody(String from, String to) {
    return 'Z domu „$from” do domu „$to”.\n\n• Urządzenie przestanie być przypisane do pomieszczenia.\n• Automatyzacje domu „$from” zostają w nim i przestają reagować na to urządzenie. Automatyzacje domu „$to”, które wybierają encje według roli, mogą zacząć na nim działać.\n• Harmonogramy grzania zostają przy urządzeniu.\n• Dostęp do urządzenia, także do historii i zdarzeń, będzie wynikał z ról w domu „$to”. Kto należy tylko do domu „$from”, straci go.\n• Pogoda i prognoza PV dla urządzenia będą pochodzić z ustawień domu „$to”.\n\nPrzeniesienie z powrotem nie przywróci pomieszczenia.';
  }

  @override
  String get homesMoveConfirm => 'Przenieś';

  @override
  String homesMoved(String device, String home) {
    return 'Przeniesiono urządzenie $device do domu $home.';
  }

  @override
  String get homesChangeUnknown =>
      'Nie wiadomo, czy zmiana została zapisana. Sprawdź listę, zanim spróbujesz ponownie.';

  @override
  String get homesDeviceGone => 'Nie znaleziono urządzenia.';

  @override
  String get homesHomeGone => 'Nie masz już dostępu do tego domu.';

  @override
  String get pairingTitle => 'Dodaj urządzenie';

  @override
  String get pairingSubtitle => 'Sparuj urządzenie GI Home kodem z jego ekranu';

  @override
  String get pairingOpenTitle => 'Parowanie w toku';

  @override
  String get pairingOpenSubtitle => 'Otwórz, aby zobaczyć, na czym stoi';

  @override
  String get pairingDoneTitle => 'Urządzenie sparowane';

  @override
  String get pairingDoneSubtitle => 'Otwórz, aby zobaczyć nowe urządzenie';

  @override
  String get pairingEndedTitle => 'Parowanie zakończone';

  @override
  String get pairingEndedSubtitle => 'Otwórz, aby zobaczyć powód';

  @override
  String get pairingIntro =>
      'Na urządzeniu wybierz Menu → System → Sparuj z GI Home i przepisz kod z jego ekranu.';

  @override
  String get pairingDemoHint =>
      'Tryb demo: działa dowolny pełny kod poza 0000-0000. Potwierdzenie na urządzeniu jest symulowane po kilku sekundach.';

  @override
  String pairingHomeLabel(String home) {
    return 'Dom: $home';
  }

  @override
  String get pairingHomeHint =>
      'Urządzenie trafi do wybranego teraz domu. Inny dom wybierzesz na ekranie Dom.';

  @override
  String get pairingCodeLabel => 'Kod parowania';

  @override
  String get pairingCodeHint =>
      '8 znaków, np. XXXX-XXXX. Litery O, I, L są czytane jako 0, 1, 1.';

  @override
  String get pairingNameLabel => 'Nazwa urządzenia';

  @override
  String get pairingRoomLabel => 'Pomieszczenie (opcjonalnie)';

  @override
  String get pairingNoRoom => 'Bez pomieszczenia';

  @override
  String get pairingSubmit => 'Sparuj urządzenie';

  @override
  String get pairingSubmitting => 'Wysyłanie…';

  @override
  String get pairingConfirmTitle => 'Potwierdź na urządzeniu';

  @override
  String pairingConfirmBody(String home) {
    return 'Sprawdź, czy urządzenie pokazuje dom „$home”, i przytrzymaj na nim przycisk Potwierdź przez około 2 sekundy. Tego nie da się zrobić z telefonu.';
  }

  @override
  String get pairingFinishingTitle => 'Potwierdzono, kończymy';

  @override
  String get pairingFinishingBody =>
      'GI Home zapisuje urządzenie i przekazuje mu dane dostępu. Zostaw urządzenie włączone.';

  @override
  String get pairingExpiryNote =>
      'Kod z urządzenia jest ważny 10 minut. Po tym czasie wygeneruj nowy.';

  @override
  String get pairingKeepOpenNote =>
      'Możesz przejść na inny ekran. Parowanie postępuje tylko wtedy, gdy GI Home jest otwarta i wybrany jest ten dom.';

  @override
  String get pairingPollFailed =>
      'Nie udało się sprawdzić stanu. Próbujemy dalej.';

  @override
  String get pairingCancel => 'Anuluj parowanie';

  @override
  String get pairingCancelFailed =>
      'Nie udało się anulować. Parowanie może nadal trwać.';

  @override
  String get pairingAgain => 'Zacznij od nowa';

  @override
  String get pairingErrorCode =>
      'Kod jest błędny, wygasł lub został już użyty.';

  @override
  String get pairingErrorTooMany =>
      'Zbyt wiele prób. Spróbuj ponownie za kilkanaście minut.';

  @override
  String get pairingErrorNotLinked =>
      'Ta instalacja GI Home nie jest połączona z GI Cloud, więc nie może parować urządzeń.';

  @override
  String get pairingErrorCloud =>
      'GI Home nie może teraz połączyć się z GI Cloud. Sprawdź internet w domu i wyślij kod ponownie.';

  @override
  String get pairingErrorElsewhere =>
      'To urządzenie jest sparowane z innym domem. Najpierw je tam rozparuj.';

  @override
  String get pairingErrorType =>
      'Ta wersja GI Home nie obsługuje tego typu urządzenia.';

  @override
  String get pairingErrorRoom =>
      'Pomieszczenie nie należy do tego domu. Wybierz inne i pobierz nowy kod na urządzeniu.';

  @override
  String get pairingErrorName => 'Podaj nazwę urządzenia (do 80 znaków).';

  @override
  String get pairingErrorForbidden =>
      'Nie masz uprawnień do dodawania urządzeń w tym domu.';

  @override
  String get pairingErrorCoreTooOld =>
      'Ten GI Home nie obsługuje parowania kodem. Zaktualizuj go.';

  @override
  String get pairingErrorUnreachable =>
      'Nie można połączyć się z GI Home. Kod nie został wysłany.';

  @override
  String get pairingErrorUnknown =>
      'Nie przyszła odpowiedź i nie wiadomo, czy kod został przyjęty. Możesz wysłać ten sam kod ponownie: nie utworzy to drugiego parowania.';

  @override
  String get pairingErrorOtherHome =>
      'Ten kod jest już parowany z innym Twoim domem. Przełącz się na tamten dom, aby dokończyć lub anulować.';

  @override
  String get pairingErrorGeneric =>
      'Parowanie nie powiodło się. Spróbuj ponownie z nowym kodem.';

  @override
  String get pairingEndExpired =>
      'Kod wygasł lub sesja parowania już nie istnieje. Pobierz nowy kod na urządzeniu.';

  @override
  String get pairingEndRefused =>
      'Parowanie odrzucono lub przerwano na urządzeniu.';

  @override
  String get pairingEndCancelled => 'Parowanie anulowano.';

  @override
  String get pairingEndGone =>
      'Nie można już śledzić tego parowania. Sprawdź listę urządzeń.';

  @override
  String get deviceAwaitingFirstReport =>
      'Urządzenie jest dodane i czekamy na jego pierwsze dane. Odczyty pojawią się, gdy się połączy.';

  @override
  String get unpairAction => 'Rozparuj urządzenie';

  @override
  String get unpairSubtitle => 'Odbiera urządzeniu dostęp do tego domu';

  @override
  String unpairConfirmTitle(String device) {
    return 'Rozparować urządzenie $device?';
  }

  @override
  String get unpairConfirmBody =>
      '• Dane dostępu urządzenia zostaną unieważnione od razu i przestanie ono łączyć się z tym domem.\n• Wpis urządzenia i jego historia zostają; urządzenie będzie widoczne jako offline.\n• Ten sam sprzęt można potem sparować ponownie, także z innym domem. Powstanie wtedy nowy wpis.\n• Na samym urządzeniu trzeba je rozparować osobno, na jego ekranie.\n\nTej operacji nie można cofnąć z aplikacji.';

  @override
  String get unpairDone =>
      'Urządzenie rozparowane. Rozparuj je też na jego ekranie.';

  @override
  String get unpairDoneCloudPending =>
      'Urządzenie rozparowano w domu, ale GI Cloud nie potwierdził unieważnienia jego tożsamości. Rozparuj je na jego ekranie.';

  @override
  String get unpairUnknown =>
      'Nie wiadomo, czy urządzenie zostało rozparowane. Sprawdź jego stan, zanim spróbujesz ponownie.';

  @override
  String get remoteHomeNotFoundSignIn =>
      'Nie znaleziono GI Home w sieci Wi-Fi. Zaloguj się do GI Cloud, aby połączyć się zdalnie.';

  @override
  String get remoteAccessLabel => 'Dostęp zdalny';

  @override
  String get settingsHomeFirst => 'Sieć domowa, a poza nią GI Cloud';

  @override
  String get settingsCloudSignIn => 'Zaloguj się do GI Cloud';

  @override
  String get settingsAddRemote => 'Dodaj dostęp zdalny (GI Cloud)';

  @override
  String get settingsAddRemoteSubtitle =>
      'W domu aplikacja nadal łączy się najpierw przez Wi-Fi.';

  @override
  String get settingsUseHomeWifi => 'Używaj domowego Wi-Fi';

  @override
  String get settingsUseHomeWifiSubtitle =>
      'Znajdź GI Home w sieci domowej i łącz się najpierw bezpośrednio.';

  @override
  String get remoteSignOutHomeOnlySubtitle =>
      'Aplikacja będzie działać tylko w domowym Wi-Fi.';

  @override
  String get remoteEntry => 'Połącz zdalnie (GI Cloud)';

  @override
  String get remoteTitle => 'Dostęp zdalny (GI Cloud)';

  @override
  String get remoteIntro =>
      'Zaloguj się do konta GI Cloud, tego samego co w konsoli w przeglądarce. Hasło nie jest zapisywane. To dodaje dostęp spoza domu; zapisane urządzenie w sieci domowej nadal jest używane najpierw przez Wi-Fi.';

  @override
  String get remoteAddressLabel => 'Adres konsoli GI Cloud';

  @override
  String get remoteAddressHint => 'np. console.example.com';

  @override
  String get remoteEmailLabel => 'E-mail konta GI Cloud';

  @override
  String get remotePasswordLabel => 'Hasło do GI Cloud';

  @override
  String get remoteSubmit => 'Zaloguj do GI Cloud';

  @override
  String get remoteChooseTitle => 'Wybierz urządzenie';

  @override
  String get remoteRoleOwner => 'Właściciel';

  @override
  String get remoteRoleService => 'Dostęp serwisowy';

  @override
  String get remoteSeparateAccountNote =>
      'Konto GI Home (to z urządzenia) jest osobne od konta GI Cloud. Logujesz się na nie osobno.';

  @override
  String get remoteBadge => 'Połączenie zdalne (GI Cloud)';

  @override
  String get remoteSignInTitle => 'Logowanie do GI Cloud wygasło';

  @override
  String remoteSignInBody(String appliance, String console) {
    return 'Zaloguj się ponownie, aby połączyć się z „$appliance” przez $console. Sesja GI Home zostaje.';
  }

  @override
  String get remoteUseHomeNetwork => 'Połącz w sieci domowej';

  @override
  String get remoteSignOut => 'Wyloguj z GI Cloud';

  @override
  String get remoteSignOutSubtitle => 'Sesja GI Home zostaje na tym telefonie.';

  @override
  String get remoteStateOffline =>
      'GI Home nie odpowiada przez GI Cloud. Sprawdź, czy urządzenie ma prąd, internet i włączony dostęp zdalny.';

  @override
  String get remoteStateAccessDenied =>
      'To konto GI Cloud nie ma dostępu do tego urządzenia.';

  @override
  String get remoteErrorAddress => 'Wpisz adres konsoli GI Cloud (https).';

  @override
  String get remoteErrorCredentials =>
      'Nieprawidłowy e-mail lub hasło do GI Cloud.';

  @override
  String get remoteErrorNoAppliances =>
      'Na tym koncie GI Cloud nie ma aktywnego urządzenia.';

  @override
  String get remoteErrorNotSetUp =>
      'To urządzenie nie jest jeszcze skonfigurowane. Dokończ konfigurację w domu.';

  @override
  String get remoteErrorSignInRequired => 'Zaloguj się ponownie do GI Cloud.';

  @override
  String get remoteErrorCloudUnreachable =>
      'Nie można połączyć się z GI Cloud. Sprawdź internet w telefonie i adres konsoli.';

  @override
  String get remoteErrorUnavailable =>
      'Nie udało się połączyć zdalnie. Sprawdź internet w telefonie i spróbuj ponownie.';

  @override
  String get remoteErrorUnexpected =>
      'Nieoczekiwana odpowiedź GI Cloud. Sprawdź adres konsoli.';

  @override
  String get weatherOldBanner => 'Dane pogodowe mają ponad 2 godziny.';

  @override
  String get weatherNoLocationBody =>
      'Dom nie ma ustawionej lokalizacji. Ustaw ją w panelu GI Home.';

  @override
  String get weatherRefresh => 'Odśwież pogodę';

  @override
  String weatherRefreshFailed(String reason) {
    return 'Nie udało się odświeżyć pogody. $reason';
  }

  @override
  String get weatherRefreshNoLocation =>
      'Nie można odświeżyć pogody: ustaw lokalizację domu w panelu GI Home.';

  @override
  String get weatherAttributionMetNo =>
      'Dane pogodowe: MET Norway (CC BY 4.0). Zestawienia dzienne liczy GI Home.';

  @override
  String get weatherAttributionMetNoLink => 'Licencja danych MET Norway';

  @override
  String get pvAttributionOpenMeteo =>
      'Dane o nasłonecznieniu: Open-Meteo.com (CC BY 4.0). Produkcję szacuje GI Home.';

  @override
  String get pvAttributionOpenMeteoLink => 'Strona Open-Meteo.com';

  @override
  String get solarDawn => 'Świt';

  @override
  String get solarDusk => 'Zmierzch';

  @override
  String solarAzimuth(String degrees) {
    return 'Azymut słońca: $degrees°';
  }

  @override
  String pvToday(String energy) {
    return 'Dziś $energy kWh';
  }

  @override
  String pvTomorrow(String energy) {
    return 'Jutro $energy kWh';
  }

  @override
  String get pvNextHoursTitle => 'Najbliższe 24 godziny';

  @override
  String pvNextHoursSemantics(String power, String time) {
    return 'Prognoza na najbliższe 24 godziny: najwięcej $power kW o $time';
  }

  @override
  String weatherHomeSummary(String temperature, String condition) {
    return '$temperature · $condition';
  }

  @override
  String get notifCenterTitle => 'Powiadomienia';

  @override
  String get notifSettingsTitle => 'Ustawienia powiadomień';

  @override
  String get notifSettingsSubtitle =>
      'Push, historia, priorytety i cisza nocna';

  @override
  String get notifMarkAllRead => 'Oznacz wszystkie jako przeczytane';

  @override
  String get notifMarkRead => 'Oznacz jako przeczytane';

  @override
  String get notifMarkUnread => 'Oznacz jako nieprzeczytane';

  @override
  String get notifDismiss => 'Odrzuć';

  @override
  String get notifLoadMore => 'Załaduj więcej';

  @override
  String get notifEmptyTitle => 'Brak powiadomień';

  @override
  String get notifEmptyBody =>
      'Nowe alarmy i zdarzenia pojawią się w tym miejscu.';

  @override
  String get notifUnsupportedTitle => 'Powiadomienia niedostępne';

  @override
  String get notifUnsupportedBody =>
      'Ta wersja GI Home nie obsługuje jeszcze centrum powiadomień.';

  @override
  String get notifFilterUnread => 'Nieprzeczytane';

  @override
  String get notifFilterResolved => 'Rozwiązane';

  @override
  String get notifResolvedLabel => 'Rozwiązane';

  @override
  String get notifKindAlarm => 'Alarm urządzenia';

  @override
  String get notifKindEvent => 'Zdarzenie urządzenia';

  @override
  String get notifActionOpen => 'Otwórz';

  @override
  String get notifTestPushReceived => 'Otrzymano testowe powiadomienie';

  @override
  String get notifCatDeviceAlarm => 'Alarmy urządzeń';

  @override
  String get notifCatDeviceConnectivity => 'Łączność urządzeń';

  @override
  String get notifCatDeviceLifecycle => 'Cykl życia urządzeń';

  @override
  String get notifCatConsumable => 'Paliwo i zasoby';

  @override
  String get notifCatAutomation => 'Automatyzacje';

  @override
  String get notifCatSystemUpdate => 'Aktualizacje';

  @override
  String get notifCatSystem => 'System';

  @override
  String get notifSeverityInfo => 'Info';

  @override
  String get notifSeverityWarning => 'Ostrzeżenie';

  @override
  String get notifSeverityCritical => 'Krytyczne';

  @override
  String get notifThisPhoneSection => 'Ten telefon';

  @override
  String get notifRegisteredPhonesSection => 'Zarejestrowane telefony';

  @override
  String get notifGlobalSection => 'Globalnie';

  @override
  String get notifCategoriesSection => 'Kategorie i godziny ciszy';

  @override
  String get notifHomesSection => 'Domy';

  @override
  String get notifDevicesSection => 'Urządzenia';

  @override
  String get notifSystemDisabledBanner =>
      'Powiadomienia są wyłączone w ustawieniach systemu. Historia i licznik w aplikacji działają nadal.';

  @override
  String get notifFirebaseNotConfigured =>
      'Brak konfiguracji Firebase w tym buildzie. Dodaj google-services.json / GoogleService-Info.plist.';

  @override
  String get notifRegistrationErrorBanner =>
      'Nie udało się zarejestrować tokenu push. Spróbujemy ponownie po odzyskaniu połączenia.';

  @override
  String get notifEnableOnPhone => 'Powiadomienia push na tym telefonie';

  @override
  String get notifOpenSystemSettings =>
      'Otwórz ustawienia powiadomień w systemie';

  @override
  String get notifSendTest => 'Wyślij testowe powiadomienie';

  @override
  String get notifSendTestSubtitle =>
      'Sprawdza ścieżkę GI Core → GI Cloud → FCM';

  @override
  String get notifTestAccepted =>
      'Dostawca przyjął testowe powiadomienie. Sprawdź ekran blokady lub pasek powiadomień.';

  @override
  String get notifTestTooFrequent =>
      'Odczekaj 10 sekund przed wysłaniem kolejnego testu.';

  @override
  String notifTestRejected(String reason) {
    return 'Nie udało się wysłać testu: $reason';
  }

  @override
  String get notifThisDeviceTag => 'ten telefon';

  @override
  String get notifTokenInvalidated =>
      'Token wygasł — otwórz aplikację, aby zarejestrować nowy.';

  @override
  String get notifSyncRegistered => 'Zarejestrowano w GI Home';

  @override
  String get notifSyncPendingRetry => 'Oczekuje na ponowną rejestrację';

  @override
  String get notifSyncUnregistered => 'Niezarejestrowano';

  @override
  String get notifPushEnabled => 'Powiadomienia push';

  @override
  String get notifInAppEnabled => 'W aplikacji';

  @override
  String get notifMinSeverity => 'Minimalny priorytet';

  @override
  String get notifQuietHours => 'Godziny ciszy';

  @override
  String get notifQuietHoursStart => 'Początek';

  @override
  String get notifQuietHoursEnd => 'Koniec';

  @override
  String get notifUnavailable => 'To powiadomienie nie jest już dostępne.';

  @override
  String notifUnreadSemantics(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nieprzeczytanych powiadomień',
      few: '$count nieprzeczytane powiadomienia',
      one: '1 nieprzeczytane powiadomienie',
    );
    return '$_temp0';
  }

  @override
  String get notifTestErrUnreachable => 'GI Cloud jest teraz nieosiągalne.';

  @override
  String get notifTestErrNotClaimed =>
      'Ten GI Home nie jest powiązany z GI Cloud.';

  @override
  String get notifTestErrNotConfigured =>
      'Powiadomienia push nie są skonfigurowane na serwerze.';

  @override
  String get notifTestErrNotEntitled =>
      'To konto GI Cloud nie ma włączonych powiadomień push.';

  @override
  String get notifTestErrRateLimited =>
      'Wysłano zbyt wiele powiadomień. Spróbuj później.';

  @override
  String get notifTestErrToken =>
      'Token powiadomień wygasł. Spróbuj ponownie za chwilę.';

  @override
  String get notifTestErrNotRegistered =>
      'Ten telefon nie jest zarejestrowany do powiadomień push.';

  @override
  String get notifTestErrProvider => 'Dostawca powiadomień odrzucił wiadomość.';

  @override
  String get notifQuietHoursOff => 'Wyłączone';

  @override
  String get notifQuietHoursCriticalNote =>
      'alarmy krytyczne zawsze przechodzą';

  @override
  String get notifInherit => 'Dziedzicz';

  @override
  String get notifPushOn => 'Włączone';

  @override
  String get notifPushOff => 'Wyłączone';

  @override
  String get notifChannelInfoName => 'Informacje';

  @override
  String get notifChannelInfoDesc =>
      'Komunikaty informacyjne z systemu GI Home';

  @override
  String get notifChannelWarningName => 'Ostrzeżenia';

  @override
  String get notifChannelWarningDesc =>
      'Ostrzeżenia o urządzeniach i połączeniu';

  @override
  String get notifChannelCriticalName => 'Alarmy krytyczne';

  @override
  String get notifChannelCriticalDesc => 'Pilne alarmy kotła i bezpieczeństwa';
}
