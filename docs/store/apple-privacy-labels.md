# App Store: etykieta prywatności, eksport szyfrowania i manifest prywatności

Szkic odpowiedzi do App Store Connect (App Privacy) oraz opis plików iOS, które
je wspierają. Spójne z [polityką prywatności](../../site/privacy.md) i z
[arkuszem Data safety](data-safety.md). Decyzje i wypełnienie formularzy należą
do właściciela projektu.

## Etykieta „App Privacy”

**Do decyzji właściciela przed wysłaniem.** Wcześniejsza propozycja „Data Not
Collected” zakładała, że dane trafiają tylko do urządzenia w sieci domowej. To
już nie jest prawda: dostęp zdalny przechodzi przez GI Cloud, a powiadomienia
korzystają z Firebase.

Proponowana odpowiedź: **Data Linked to You**, cel App Functionality, bez
śledzenia:

- Contact Info → Email Address (logowanie; przy dostępie zdalnym przez GI
  Cloud),
- Identifiers → User ID, Device ID (identyfikator instalacji i token
  powiadomień).

Czy dane przechodzące przez GI Cloud są „zbierane”, zależy od tego, kto
prowadzi tę usługę i co zapisuje; tego nie da się ustalić z kodu aplikacji.
Biblioteki Firebase mają własne manifesty prywatności, które trzeba porównać z
raportem z Xcode. Raport diagnostyczny opuszcza telefon tylko wtedy, gdy
użytkownik sam go wyśle.

- **Tracking:** nie. Brak `NSUserTrackingUsageDescription`, brak domen
  śledzących.
- **Privacy Policy URL:** adres strony `site/privacy.md` po publikacji
  (hosting nie jest włączony).

## Eksport szyfrowania (`ITSAppUsesNonExemptEncryption`)

`app/ios/Runner/Info.plist` ma `ITSAppUsesNonExemptEncryption = false`.

Uzasadnienie. Aplikacja używa wyłącznie szyfrowania z systemu iOS: HTTPS/TLS
przez stos sieciowy systemu (adres `https://` jest opcjonalny) oraz Pęku kluczy
(`flutter_secure_storage`). Nie ma własnych ani niestandardowych algorytmów
kryptograficznych. Do tego przypadku odnosi się wyłączenie dla szyfrowania
dostarczanego przez system operacyjny. Plan wymagał potwierdzenia „tylko
standardowy TLS systemu”: wykonano przegląd zależności z `pubspec.lock`
(kod aplikacji i pakietu `gi_core_api` nie importuje żadnej biblioteki kryptograficznej).
Odpowiedź w pytaniach o eksport w App Store Connect musi pozostać zgodna z tym
kluczem.

## Manifest prywatności (`app/ios/Runner/PrivacyInfo.xcprivacy`)

| Klucz | Wartość | Uzasadnienie |
|---|---|---|
| `NSPrivacyTracking` | `false` | Brak śledzenia |
| `NSPrivacyTrackingDomains` | puste | Brak domen śledzących |
| `NSPrivacyCollectedDataTypes` | puste | **Niespójne z propozycją etykiety wyżej**; uzupełnić po decyzji właściciela (manifest i jego test) |
| `NSPrivacyAccessedAPITypes` | `UserDefaults`, powód `CA92.1` | `shared_preferences` zapisuje ustawienia aplikacji (adresy urządzeń i konsoli GI Cloud, e-mail i identyfikator ostatniego użytkownika, identyfikator instalacji, język, nadpisania flag funkcji i liczniki błędów; bez haseł i tokenów) w `UserDefaults`, a dostęp służy wyłącznie samej aplikacji |

Plik jest zarejestrowany w `Runner.xcodeproj/project.pbxproj` (grupa Runner i
faza Resources celu Runner). Test `app/test/tooling/store_manifests_test.dart`
sprawdza jego strukturę i wpisy w projekcie.

### Pozostałe API wymagające podania powodu

| Kategoria | Użycie w aplikacji | Decyzja |
|---|---|---|
| File timestamp | Kod aplikacji (`app/lib`) nie czyta czasów plików (`lastModified`, `stat`); zapisuje tylko pliki dziennika | Nie deklarujemy w manifeście aplikacji. Silnik Fluttera i wtyczki (`path_provider`, `share_plus`) mają własne manifesty |
| System boot time | Nie używane w kodzie aplikacji | Nie deklarujemy |
| Disk space | Nie używane | Nie deklarujemy |
| Active keyboard | Nie używane | Nie deklarujemy |

Wtyczki z natywnym kodem iOS: `shared_preferences`, `flutter_secure_storage`,
`path_provider`, `package_info_plus`, `device_info_plus`, `share_plus`,
`url_launcher`, `connectivity_plus`, `multicast_dns` (czysty Dart, bez kodu
natywnego). Każda dostarcza własny manifest; Xcode scala je w raporcie.

## Co jest zablokowane poza tym komputerem

- **Xcode „Generate Privacy Report”** na archiwum: wymaga macOS (albo CI na
  macOS). Dopóki raport nie powstanie, tabela wyżej opiera się na przeglądzie
  kodu, nie na pomiarze. Jeśli raport pokaże inne kategorie dla samej
  aplikacji, trzeba dopisać je do manifestu i do testu.
- Wypełnienie formularzy w App Store Connect.
