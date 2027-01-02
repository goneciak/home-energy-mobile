---
title: Polityka prywatności aplikacji GI Home
---

> **SZKIC (DRAFT). Nie publikować.** Treść czeka na zatwierdzenie przez
> operatora i weryfikację prawną. Zastępniki `[[…]]` trzeba uzupełnić.

# Polityka prywatności aplikacji GI Home

Obowiązuje od: [[DATA_WEJSCIA_W_ZYCIE]]

Aplikację GI Home („aplikacja”) wydaje [[NAZWA_OPERATORA]],
[[ADRES_OPERATORA]] („my”). W sprawach prywatności pisz na
[[EMAIL_KONTAKTOWY]].

## W skrócie

- Aplikacja łączy się z **Twoim urządzeniem GI Home**: najpierw bezpośrednio w
  sieci domowej (LAN), a jeśli włączysz dostęp zdalny i sieć domowa jest
  niedostępna, przez usługę **GI Cloud**.
- Powiadomienia push korzystają z usługi **Firebase Cloud Messaging** (Google),
  a na iPhonie także z usługi powiadomień Apple.
- Aplikacja nie zawiera analityki, reklam, śledzenia ani automatycznego
  raportowania awarii.
- **Hasła nie są zapisywane.** Tokeny logowania są w bezpiecznym magazynie
  systemu (Pęk kluczy w iOS, Android Keystore).
- **Raport diagnostyczny trafia do kogokolwiek tylko wtedy, gdy sam go
  wyślesz** przyciskiem w aplikacji.
- Połączenie w sieci domowej **zwykle nie jest szyfrowane** (HTTP). Używaj
  aplikacji tylko w zaufanej sieci Wi-Fi.

## Z kim łączy się aplikacja

### Urządzenie GI Home w sieci domowej

Nazwa `gi-home.local` (i kolejne `gi-home-2.local` … `gi-home-5.local`),
adres zapamiętany wcześniej albo adres wpisany ręcznie. Aplikacja szuka
urządzenia na ekranie łączenia, a później także sama (np. po zmianie sieci
albo po utracie połączenia). Połączenia bez szyfrowania (`http://`) są możliwe
wyłącznie z adresami sieci lokalnej (adresy prywatne, nazwy `.local`); każdy
inny adres wymaga `https://`.

### GI Cloud (dostęp spoza domu, opcjonalny)

Jeśli zalogujesz się do GI Cloud, aplikacja łączy się po HTTPS z konsolą pod
adresem, który podasz, oraz z bramką Twojego urządzenia w domenie tej konsoli.
Usługę GI Cloud prowadzi [[OPERATOR_GI_CLOUD]].

- Do konsoli trafiają: e-mail i hasło konta GI Cloud (przy logowaniu), token
  sesji oraz nagłówek opisujący aplikację i telefon.
- Przez bramkę przechodzi cała komunikacja z urządzeniem GI Home, w tym
  logowanie do urządzenia (e-mail i hasło), tokeny sesji, dane domu i
  polecenia. Szyfrowanie HTTPS kończy się na serwerach GI Cloud, więc operator
  tej usługi ma techniczny dostęp do przesyłanych danych.

Konto i dostęp zdalny obsługuje GI Cloud. Bez logowania do GI Cloud aplikacja
nie łączy się z tą usługą.

### Powiadomienia push (Google, Apple)

Po zalogowaniu na iPhonie i Androidzie 13 lub nowszym aplikacja prosi o zgodę
na powiadomienia. Na starszym Androidzie powiadomienia są domyślnie włączone i
aplikacja nie pyta o zgodę. Gdy powiadomienia są włączone, aplikacja rejestruje
na Twoim urządzeniu GI Home: token powiadomień Firebase, losowy identyfikator
instalacji aplikacji, system (iOS albo Android), wersję aplikacji i język.
Treść powiadomień (np. alarm urządzenia) przygotowuje urządzenie GI Home lub
powiązana z nim usługa i dostarcza ją przez Firebase Cloud Messaging oraz, na
iPhonie, usługę powiadomień Apple. Biblioteka Firebase może łączyć się z
serwerami Google od uruchomienia aplikacji. Zasady tych firm:
[Google](https://firebase.google.com/support/privacy),
[Apple](https://www.apple.com/legal/privacy/).

Powiadomienia możesz wyłączyć w aplikacji albo w ustawieniach systemu.

Urządzenie GI Home należy do Ciebie (albo do właściciela domu). Konta
użytkowników urządzenia, sesje logowania, ustawienia i dane domu są
przechowywane **na tym urządzeniu**. Zarządza nimi właściciel urządzenia (zob.
[Pomoc dotycząca kont](account-help.md)).

## Co aplikacja wysyła do Twojego urządzenia GI Home

- e-mail i hasło przy logowaniu oraz polecenia, które wydajesz w aplikacji
  (np. zmiana temperatury, wstrzymanie ogrzewania);
- nagłówek identyfikujący aplikację: wersję aplikacji, system i jego wersję
  oraz model telefonu (np. `GIHome-Mobile/1.0.0 (Linux; Android 15; Pixel 8)`).
  Urządzenie pokazuje go na liście zalogowanych sesji, żeby można było
  rozpoznać ten telefon;
- techniczny identyfikator każdego żądania (losowy), pomocny przy
  diagnozowaniu błędów.

## Co aplikacja przechowuje na telefonie

| Dane | Gdzie | Kiedy są usuwane |
|---|---|---|
| Token GI Cloud | Bezpieczny magazyn systemu | Po wylogowaniu z GI Cloud, po usunięciu urządzenia z aplikacji, po ponownej instalacji albo gdy aplikacja zauważy, że wygasł. Wylogowanie z konta urządzenia go nie usuwa |
| Ostatnio wpisany adres konsoli GI Cloud | Ustawienia aplikacji | Przy odinstalowaniu |
| Lista urządzeń i domów (do pokazania ostatniego stanu) | Bezpieczny magazyn systemu | Przy wylogowaniu, usunięciu urządzenia z aplikacji albo ponownej instalacji |
| Identyfikator instalacji i ustawienia powiadomień | Ustawienia aplikacji | Przy odinstalowaniu |
| Dane sesji (token odświeżania i token dostępu) | Bezpieczny magazyn systemu; w iOS dostępny po pierwszym odblokowaniu, bez synchronizacji z iCloud; wyłączony z kopii zapasowych | Przy wylogowaniu, usunięciu urządzenia z aplikacji, wygaśnięciu sesji (najpóźniej po 30 dniach) albo po ponownej instalacji aplikacji |
| Adres, nazwa i czas konfiguracji urządzenia GI Home oraz dane dostępu zdalnego (adres konsoli, identyfikator i adres zdalny urządzenia) | Ustawienia aplikacji | Przy usunięciu urządzenia z aplikacji albo odinstalowaniu |
| E-mail ostatnio zalogowanej osoby (do podpowiedzi przy logowaniu) i jej identyfikator | Ustawienia aplikacji | Po wybraniu „Zmień użytkownika”, usunięciu urządzenia z aplikacji albo odinstalowaniu |
| Wybrany dom (z identyfikatorem użytkownika) | Ustawienia aplikacji | Przy usunięciu urządzenia z aplikacji albo odinstalowaniu |
| Stan rozpoczętego parowania sprzętu | Ustawienia aplikacji | Po zakończeniu parowania albo przy odinstalowaniu |
| Wybór języka | Ustawienia aplikacji | Najpóźniej przy odinstalowaniu |
| Dziennik diagnostyczny: liczniki i opisy błędów, techniczny dziennik połączeń | Pliki aplikacji wyłączone z kopii zapasowych | Przy wylogowaniu, zmianie użytkownika albo odinstalowaniu |

Przełączenie na inne zapisane urządzenie niczego nie usuwa.

**Hasło nigdy nie jest zapisywane.** Dziennik diagnostyczny jest
oczyszczany przed zapisem: usuwane są tokeny, ciasteczka, hasła, adresy
e-mail, kody odzyskiwania, nazwy hostów i adresy IP.

## Raport diagnostyczny

W Ustawieniach możesz wybrać „Wyślij raport diagnostyczny”. Aplikacja
tworzy wtedy plik z wersją aplikacji, systemem i językiem telefonu,
licznikami błędów i oczyszczonym dziennikiem (bez danych wymienionych
wyżej) i otwiera systemowe okno udostępniania. **To Ty wybierasz, czy i
komu go wysłać** (np. e-mailem). Bez tego kroku raport nigdzie nie trafia.

Jeśli wyślesz raport do nas, użyjemy go wyłącznie do diagnozy problemu i
przechowamy przez [[OKRES_PRZECHOWYWANIA_RAPORTOW]].

## Uprawnienia

- **iOS: Sieć lokalna** – potrzebna do połączenia z urządzeniem GI Home w
  sieci domowej.
- **iOS i Android: Powiadomienia** – opcjonalne, do powiadomień push.
- **Android: Internet i stan sieci** – połączenie z urządzeniem GI Home, GI
  Cloud i Firebase, wykrywanie braku sieci i zmiany sieci.
- **Android: Urządzenia w pobliżu (Wi-Fi)** – zadeklarowane na potrzeby
  ochrony sieci lokalnej w nowszych wersjach Androida, z oznaczeniem, że
  **nie służy do ustalania lokalizacji**. Aplikacja prosi o tę zgodę tylko
  wtedy, gdy odpowiednia opcja jest włączona; w wydaniu domyślnym jest
  wyłączona.
- **Android: Zmiana stanu multicastu Wi-Fi** – zadeklarowane dla opcjonalnego,
  domyślnie wyłączonego zapasowego wyszukiwania urządzenia po nazwie `.local`
  (multicast DNS). Zapytanie trafia tylko do Twojej sieci lokalnej i służy
  wyłącznie do znalezienia adresu urządzenia GI Home; nie wysyła danych poza
  sieć domową.

Aplikacja nie używa lokalizacji, aparatu, mikrofonu ani kontaktów.

## Bezpieczeństwo połączenia

Urządzenie GI Home w sieci domowej udostępnia połączenie bez szyfrowania
(HTTP). Osoba z dostępem do tej samej sieci mogłaby podsłuchać dane, w tym
dane logowania. Aplikacja informuje o tym przy pierwszym połączeniu. Korzystaj
z niej wyłącznie w zaufanej sieci Wi-Fi.

## Twoje prawa

W sprawie danych, które otrzymujemy (raport diagnostyczny, który sam nam
wyślesz), oraz w sprawach prywatności związanych z aplikacją pisz na
[[EMAIL_KONTAKTOWY]]. W sprawie danych w GI Cloud zwróć się do operatora tej
usługi. Dane przechowywane na urządzeniu GI Home (konto, sesje) usuwa
właściciel urządzenia. Dane na telefonie usuniesz, usuwając urządzenie w
aplikacji (Ustawienia → Moje GI Home), a potem ją odinstalowując. Na iPhonie
samo odinstalowanie może zostawić wpisy w Pęku kluczy; aplikacja kasuje je przy
pierwszym uruchomieniu po ponownej instalacji.

## Zmiany polityki

O zmianach informujemy na tej stronie, z nową datą obowiązywania.
