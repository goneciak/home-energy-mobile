# Google Play: formularz Data safety (arkusz odpowiedzi)

Szkic odpowiedzi do wklejenia w Play Console (Zasady aplikacji → Bezpieczeństwo
danych). Odpowiedzi wynikają z kodu i manifestu (`app/android/app/src/main/`),
z [polityki prywatności](../../site/privacy.md). Aplikacja łączy się z
urządzeniem GI Home użytkownika (w sieci domowej albo przez GI Cloud) i
korzysta z Firebase Cloud Messaging do powiadomień. Test
`app/test/tooling/store_manifests_test.dart` pilnuje manifestu, do którego ten
arkusz się odwołuje. Wypełnienie formularza i ostateczne decyzje należą do
właściciela projektu.

Zakres: wersja 1.0, bez analityki, reklam i raportowania awarii. Jedyne SDK
usługi zewnętrznej to `firebase_core` i `firebase_messaging`
(`app/pubspec.yaml`).

## Co aplikacja robi z danymi

| Dane | Dokąd trafiają | Kto je widzi |
|---|---|---|
| E-mail i hasło przy logowaniu | Do urządzenia GI Home (w LAN albo przez bramkę GI Cloud). Hasła aplikacja nie zapisuje. | Właściciel urządzenia; przy dostępie zdalnym operator GI Cloud ma techniczny dostęp |
| E-mail i hasło GI Cloud | Konsola GI Cloud (HTTPS) | Operator GI Cloud |
| Token FCM, identyfikator instalacji, system, wersja, język | Urządzenie GI Home; powiadomienia przechodzą przez Google (i Apple) | Właściciel urządzenia, dostawcy powiadomień |
| Tokeny sesji | Bezpieczny magazyn telefonu; wysyłane do urządzenia GI Home (także przez GI Cloud), token GI Cloud do konsoli GI Cloud | Właściciel urządzenia; przy dostępie zdalnym operator GI Cloud |
| Etykieta telefonu w nagłówku `User-Agent` (wersja aplikacji, system, model) | Urządzenie GI Home i konsola GI Cloud | Właściciel urządzenia, operator GI Cloud |
| Raport diagnostyczny | Nigdzie, dopóki użytkownik sam go nie wyśle systemowym oknem udostępniania | Odbiorca wybrany przez użytkownika |

**Do ustalenia przed wysłaniem formularza:** kto prowadzi GI Cloud. Jeśli
wydawca aplikacji, to ma on serwer, przez który przechodzą dane użytkownika.

## Odpowiedzi

### 1. Data collection and security: „Does your app collect or share any of the required user data types?”

Proponowana odpowiedź: **Tak, zbiera; nie udostępnia.**

Uzasadnienie. Google liczy jako „collect” każde przesłanie danych poza telefon.
Logowanie wysyła e-mail poza telefon (do urządzenia GI Home, a przy dostępie
zdalnym przez GI Cloud), a powiadomienia rejestrują identyfikator instalacji i
token. Google i Apple działają tu jako dostawcy usługi, co w rozumieniu
formularza nie jest „udostępnianiem”.

### 2. Is all of the user data collected by your app encrypted in transit?

Odpowiedź: **No.**

Uzasadnienie. GI Cloud i Firebase używają HTTPS, ale urządzenie GI Home w sieci domowej
domyślnie wystawia zwykłe HTTP
(`http://gi-home.local`, adresy prywatne). Aplikacja dopuszcza `http://` tylko
dla adresów sieci lokalnej (zasada `TransportPolicy`, ADR
[0004](../decisions/0004-lan-transport-policy.md)), a każdy inny adres wymaga
`https://`. Użytkownik, który skonfiguruje HTTPS na urządzeniu, ma szyfrowanie,
ale formularz pyta o dane „w ogóle”, a nie o najlepszy przypadek. Uczciwa
odpowiedź to „No”, i tak mówi też polityka prywatności.

### 3. Do you provide a way for users to request that their data be deleted?

Odpowiedź: **Tak.** Dane w aplikacji użytkownik usuwa sam (wylogowanie, usunięcie
urządzenia z aplikacji, odinstalowanie). Dane konta istnieją tylko na urządzeniu GI Home;
usuwa je jego właściciel w panelu web (Użytkownicy). Opis dla użytkownika:
[account-help.md](../../site/account-help.md). Adres URL do pola „Delete
account URL”: strona pomocy po publikacji (hosting nie jest włączony, zob.
[site/README.md](../../site/README.md)).

**Decyzja właściciela:** czy takie samoobsługowe usunięcie konta „przez
właściciela urządzenia” wystarcza w polu „Data deletion”; w razie wątpliwości
zob. także [review-notes.md](review-notes.md), sekcja o kontach.

### 4. Typy danych (jeśli odpowiedź w pkt 1 brzmi „Tak”)

| Kategoria → typ | Zbierane | Udostępniane | Przetwarzane tylko ulotnie | Wymagane | Cel |
|---|---|---|---|---|---|
| Personal info → Email address | Tak | Nie | Nie (przechowuje je urządzenie GI Home) | Tak | App functionality; Account management |
| Personal info → User IDs | Tak (identyfikator konta na urządzeniu) | Nie | Nie | Tak | App functionality; Account management |
| App info and performance → Crash logs, Diagnostics | **Nie**: raport powstaje lokalnie i nie jest wysyłany przez aplikację | – | – | – | – |
| Location, Financial info, Health, Messages, Photos, Audio, Files, Calendar, Contacts, Web browsing | Nie | – | – | – | – |
| Device or other IDs | Tak (identyfikator instalacji i token FCM) | Nie | Nie | Tak (biblioteka Firebase może utworzyć identyfikator przy starcie; rejestracja na urządzeniu GI Home tylko przy włączonych powiadomieniach) | App functionality |

Hasło nie ma osobnej kategorii w formularzu; jest wysyłane tylko do
urządzenia użytkownika przy logowaniu i nigdzie zapisywane. Jeśli właściciel
uzna, że model telefonu w nagłówku trzeba zadeklarować, obejmuje go wiersz
„Device or other IDs”.

### 5. Security practices

- Dane w tranzycie szyfrowane: **No** (pkt 2).
- Użytkownik może poprosić o usunięcie danych: **Tak** (pkt 3).
- Commitment to Play Families Policy: **nie dotyczy** (aplikacja nie jest
  skierowana do dzieci).
- Independent security review: **nie** (nie wykonano).

## Uprawnienia Androida zadeklarowane w manifeście

Lista musi się zgadzać z `AndroidManifest.xml` (pilnuje tego test).

| Uprawnienie | Po co | Dane osobowe |
|---|---|---|
| `INTERNET` | Połączenie z urządzeniem GI Home, GI Cloud i Firebase | Nie |
| `ACCESS_NETWORK_STATE` | Wykrycie braku sieci i zmiany sieci (odświeżenie po zmianie Wi-Fi) | Nie |
| `NEARBY_WIFI_DEVICES` z `neverForLocation` | Ochrona sieci lokalnej w nowszych Androidach; prośba o zgodę pojawia się tylko przy włączonej fladze `androidLocalNetworkPermissionRequest` (domyślnie wyłączona). Nie służy do ustalania lokalizacji | Nie |
| `CHANGE_WIFI_MULTICAST_STATE` | Blokada multicastu na czas jednego zapytania w zapasowym wyszukiwaniu `.local` (flaga `mdnsFallback`, domyślnie wyłączona) | Nie |
| `POST_NOTIFICATIONS` | Powiadomienia push o alarmach i stanie urządzeń GI Home (Android 13+, zgoda opcjonalna) | Nie |

Aplikacja nie prosi o lokalizację, aparat, mikrofon ani kontakty. Kopie
zapasowe są wyłączone (`allowBackup="false"`).

## Pozostałe deklaracje w Play Console, które wynikają z kodu

- **App access:** tryb demo (tekst w [review-notes.md](review-notes.md)).
- **Ads:** nie zawiera reklam.
- **Target audience:** dorośli; nie dla dzieci.
- **Financial features, Health, Government apps, News:** nie dotyczy.
- **Target API level:** 36 (`app/android/app/build.gradle.kts`); 16 KB, zob.
  [listing-checklist.md](listing-checklist.md).
