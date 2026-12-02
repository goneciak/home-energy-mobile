# 0021. Wiele zapisanych instancji GI Home i InstanceConnectionManager

- **Status:** Przyjęta. Zastępuje część [0005](0005-appliance-fingerprint-single-profile.md)
  o jednym profilu (D1 = A); odcisk `initializedAt` z 0005 obowiązuje dalej.
- **Data:** 2026-12-01
- **Plan:** §7.1, §7.8, §9.2, §9.3, D1

## Kontekst

Użytkownik może mieć więcej niż jedno urządzenie GI Home w sieci lokalnej
(np. dom i działka). Dotąd wybór innego urządzenia zastępował profil i kasował
sesję. `ApplianceProfile` łączył tożsamość urządzenia ze sposobem połączenia.

## Decyzja

- **Tożsamość i ścieżka są rozdzielone.** `InstanceIdentity` to stały
  `profileId`, odcisk `initializedAt`, nazwy (w tym własna nazwa na telefonie)
  i zapamiętany użytkownik; wybrany dom jest zapisany pod tym samym
  `profileId`. `ConnectionPath` ma jeden rodzaj, `LanPath`: aktywny adres,
  znane adresy i potwierdzenie braku szyfrowania. `ApplianceProfile` pozostaje
  widokiem obu części.
- **Jeden wersjonowany klucz** `instances.v2` (lista i aktywny identyfikator),
  więc każda zmiana to jeden zapis. Profil `appliance_profile.v1` staje się
  jedyną instancją z tym samym `profileId`, dzięki czemu sesja, wybór domu i
  migawka urządzeń zostają. Nowa wartość jest zapisywana przed usunięciem
  starej; powtórzenie migracji niczego nie zmienia. Wpisy, których nie da się
  odczytać, są pomijane pojedynczo. Obecność któregokolwiek klucza oznacza dla
  znacznika reinstalacji, że to nie jest świeża instalacja.
- **`InstanceConnectionManager`** utrzymuje jeden aktywny kontekst: profil,
  vault, klienta i sesję. Przełączenie zamyka poprzedniego klienta (żądania i
  pollery), a providery danych zaczynają od zera. Dziennik żądań w
  diagnostyce jest czyszczony, więc raport nie miesza urządzeń.
- **Trwający refresh nie jest przerywany.** Zapisuje token tylko do vaultu
  swojej instancji, a następny klient tej samej instancji czyta vault dopiero
  po jego zakończeniu (`InstanceVaults`). Token nie jest więc wysyłany dwa
  razy. Po usunięciu instancji zapisy do jej vaultu są odrzucane.
- **Polecenia nie są ponawiane**, a przełączenie i usunięcie aktywnej
  instancji czekają, aż polecenie w toku się zakończy.
- **Spóźnione odpowiedzi** (zmiana nazwy, rebinding, reset, logowanie) są
  przypisane do `profileId`, z którego pochodzą.
- **Dopasowanie:** znany odcisk aktualizuje ścieżkę istniejącej instancji
  zamiast tworzyć drugą; profil bez odcisku pasuje po znanym adresie.
  `GET /setup/status` nie może nadać instancji odcisku innej zapisanej.
  Rebinding wymaga zgodnego odcisku.
- **Dane logowania tylko do zgodnego odcisku:** sprawdzenie obejmuje refresh,
  zapisany access token, a teraz także logowanie i odzyskiwanie hasła.
- **Sesje są trwałe per instancja.** Refresh wykonuje tylko aktywna;
  przełączenie nie wymaga ponownego logowania. Usunięcie (po potwierdzeniu)
  próbuje wylogować, a potem kasuje token, migawki, domy, licznik błędów
  vaultu i zapamiętany język tej instancji. Reset urządzenia dotyczy tylko
  jego instancji.
- **Interfejs:** „Moje GI Home” (`/instances`) w ustawieniach i na ekranach
  przed powłoką: przełączanie, dodawanie, własna nazwa, usuwanie. Ekran
  `/restore` nie ma animacji przejścia, bo przełączenie może wrócić do powłoki,
  zanim poprzednia by zniknęła.
- **Tryb demo** pozostaje odizolowany i nie zmienia listy.

## Konsekwencje

- Pozytywne: dwa urządzenia bez ponownego logowania; starsze i nowsze GI Core
  obok siebie (obsługa domów jest pamiętana per instancja).
- Negatywne: odcisk nadal służy poprawności, nie bezpieczeństwu (L13).
  W obrębie ważności access tokenu zmiana urządzenia pod tym samym adresem jest
  wykrywana dopiero przy następnym sprawdzeniu, jak w 0005.
- Zapamiętany język profilu jest przechowywany tylko dla jednej instancji
  naraz; po przełączeniu zimny start może na chwilę pokazać język telefonu.
- Powrót do starszej wersji aplikacji po migracji wymaga ponownego dodania
  urządzenia.
