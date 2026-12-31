# Funkcje i zasady działania

# Funkcje M2: sterowanie ogrzewaniem

Sterowanie jest krytyczne dla bezpieczeństwa (plan §12). Zasady: żadnego
optymistycznego UI dla stanu przełącznika, żadnego kolejkowania zapisów
offline, żadnych ponowień zapisów, żaden tekst nie twierdzi, że przekaźnik
fizycznie się przełączył. Mapa reguł → kod → testy:
[`docs/safety-review.md`](safety-review.md); semantyka potwierdzeń:
ADR [0009](decisions/0009-switch-confirmation-semantics.md).

- **Przełączniki** (`PUT /devices/:id/entities/:entityId/state`): ON z
  arkuszem konsekwencji, OFF bez potwierdzenia. LEGACY_ESPHOME: „Urządzenie
  potwierdziło polecenie”; GI_EDGE_V1: „Zlecono · czeka na potwierdzenie”
  do heartbeatu po `confirmedAt` (30 s). Przekaźniki kotła i pompy są tylko
  do odczytu.
- **Wstrzymanie i wznowienie ogrzewania** (`PATCH /devices/:id
  {heatingSuspended}`): wstrzymanie przytrzymaniem (~600 ms, także akcja
  czytnika ekranu), dostępne nawet na nieaktualnych danych; wznowienie z
  arkuszem konsekwencji („Kocioł może się włączyć w ciągu ~30 s”).
- **Nastawa** (`PATCH /devices/:id/control-strategy`): cel 5–80 °C co
  0,5 °C, histereza 1–20, tryb AUTO/OFF/MANUAL; ponowny odczyt i wykrywanie
  konfliktu po wartościach tuż przed zapisem.
- **Blokady** (`SafetyPolicy`): rola, nieaktualne dane (ostrzej niż Core),
  wstrzymanie (tylko ON), zatrzaśnięta usterka FAULT/SAFE_MODE (tylko ON),
  encja wyłączona, niedostępna lub niezapisywalna. Każda blokada ma tekst z
  powodem.
- **Ustawienia:** język aplikacji (Automatycznie / Polski / English; ten sam
  wybór jest też na ekranach połączenia i logowania), informacje o sesji i
  urządzeniu, wylogowanie. Ekran logowania po wylogowaniu używa języka
  ostatniego użytkownika, a przed pierwszym logowaniem języka telefonu.

## Role

Tabela opisuje role w urządzeniu (instancji). Na GI Core z domami liczy się
dodatkowo rola w domu: patrz [Domy](#domy).

| Rola | Podgląd | Przełączniki, wstrzymanie, nastawa |
|---|---|---|
| OWNER, ADMIN | tak | tak |
| USER, SERVICE | tak | nie: kontrolki ukryte, podpowiedź „Zmiany ogrzewania może wprowadzić właściciel.”; serwer i tak zwraca `HTTP_403` |

Role instancji wynikają z katalogu endpointów (`Endpoint.roles`), a z rolą w
domu łączy je `PermissionResolver` (`HeatingPermission.resolve`). Konta testowe ADMIN, USER i SERVICE zakłada
seeder (`tools/seed_accounts.example.json`).

## Testy kontraktowe sterowania

```powershell
$env:PATH = "$env:USERPROFILE\fvm\versions\3.50.0\bin;$env:PATH"
.\tools\dev-up.ps1 -Contract -RunId m2 -Seed     # wypisze GI_CORE_URL i FAKE_ESPHOME_URL
cd packages\gi_core_api
$env:GI_CORE_URL='<z dev-up>'; $env:FAKE_ESPHOME_URL='<z dev-up>'
dart test -t contract -j 1 test/contract/control_contract_test.dart
cd ..\..; .\tools\dev-up.ps1 -Contract -RunId m2 -Down
```

Zakres `control_contract_test.dart` i ścieżki nieosiągalne na urządzeniu
fake opisuje sekcja „Testy kontraktowe” niżej. Limit logowania Core to 5 na
minutę.

## Tryb demo

Na ekranie łączenia przycisk „Wypróbuj wersję demonstracyjną” otwiera
przykładowy dom zalogowany jako właściciel, bez sieci i bez Pi (dane z
`app/assets/demo_fixtures/demo_core.json`, w pamięci). Baner „DEMO” jest na
każdym ekranie; „Zakończ demo” czyści dane. Notatka dla recenzentów sklepów:
[`docs/release-runbook.md`](release-runbook.md) §3.1.

# Funkcje M3: codzienny komfort i konto

Stan, zablokowane punkty i korekty kontraktu: plan §20 „Status M3” i §4.2.
Decyzje: ADR [0010](decisions/0010-schedule-clock-utc.md)–[0014](decisions/0014-recovery-code-secure-display.md).

- **Harmonogramy** (`/devices/:id/schedules`; zapis OWNER/ADMIN): lista,
  włączanie, tworzenie (201), edycja, usuwanie (204). Czasy w UTC, bo tak
  liczy Core, z drugim czasem domu; dni przez `ApiWeekday`; aktywny
  harmonogram wyliczany przez `ScheduleClock` z etykietą „wywnioskowane”;
  ostrzeżenie o nakładaniu się okien tylko po stronie klienta. Edycja w czasie
  domu za flagą `scheduleClockConversion`.
- **Pogoda, słońce, PV, plan grzania PV:** 503 pogody i 400 słońca lub
  prognozy PV to „brak danych / nie skonfigurowano”; 500 prognozy PV
  (awaria Open-Meteo) też. Ikony met.no jak w GI UI. Słońce: świt, zmierzch i
  azymut. PV: suma na dziś i jutro oraz słupki na 24 godziny według czasu domu.
  Ostrzeżenie o danych starszych niż 2 godziny; 503 pogody przy braku
  lokalizacji domu odsyła do panelu GI Home. Przycisk odświeżania
  (`POST /weather/refresh`; OWNER, ADMIN, SERVICE) wysyła żądanie raz, bez
  ponawiania, i czyta pogodę ponownie; potem minuta przerwy. Wejście „Pogoda i
  słońce” na Home pokazuje świeżą temperaturę (jeden odczyt, bez odpytywania).
  Pod danymi źródła z linkami: MET Norway i Open-Meteo (poza trybem demo).
- **Historia encji:** 1 h, 6 h, 24 h, 7 d; wykres schodkowy z LTTB w
  izolacie; „Pokaż jako tabelę” dla czytników ekranu.
- **Uwaga** (wyliczana z `GET /devices`), snapshot offline, ETag za flagą
  `conditionalGet` (domyślnie wyłączony).
- **Konto:** profil i język zapisywany na serwerze (`PATCH /users/me/profile`),
  zmiana hasła, sesje z oznaczeniem „ten telefon”, odwołanie sesji,
  wylogowanie wszędzie (także tu), reset hasła kodem odzyskiwania z ekranu
  logowania, regeneracja kodu z ochroną ekranu i schowka. Po zalogowaniu
  aplikacja proponuje przegląd innych sesji, po resecie nowy kod.
- **Sondowanie funkcji** (§16): funkcja znika tylko po `HTTP_404` trasy.

Tryb demo obsługuje wszystkie ekrany M3: harmonogramy są stanowe (CRUD z
rekoncyliacją `controlStrategy`), historia ma syntetyczny dziennik zmian z 7
dni, a pogoda, słońce, PV, sesje, regeneracja, reset i profil mają dane w
`app/assets/demo_fixtures/demo_core.json`. Zmiana hasła w demo zwraca 200
`{revokedSessions}` jak Core.

## Testy kontraktowe M3

```powershell
$env:PATH = "$env:USERPROFILE\fvm\versions\3.50.0\bin;$env:PATH"
.\tools\dev-up.ps1 -Contract -RunId m3 -Seed
cd packages\gi_core_api
$env:GI_CORE_URL='<z dev-up>'; $env:FAKE_ESPHOME_URL='<z dev-up>'
dart test -t contract -j 1 test/contract/schedules_contract_test.dart test/contract/environment_history_contract_test.dart test/contract/account_contract_test.dart test/contract/capability_probe_contract_test.dart
cd ..\..; .\tools\dev-up.ps1 -Contract -RunId m3 -Down
```

Stos kontraktowy nie ma lokalizacji domu ani PV, więc pogoda (503), słońce i
prognoza PV (400) są testowane tylko ścieżką błędu; kształty 200 pochodzą z
fixture'ów opisanych w `docs/backend-contract.md`.

## Benchmark historii 7 d

```powershell
cd app
flutter test test/features/history/lttb_benchmark_test.dart      # host, w CI
# fizyczny Android, build profile (budżet ≤ 3 s, plan §20 Exit M3):
flutter drive --profile --flavor dev --dart-define-from-file=config/dev.json `
  --driver=test_driver/integration_test.dart `
  --target=integration_test/perf/history_7d_benchmark_test.dart -d <id>
```

Wynik z fizycznego telefonu średniej klasy nie jest jeszcze zebrany.


# Funkcje v1.1: zarządzanie

## Automatyzacje

Ekran **Ustawienia → Automatyzacje** (tylko właściciel i administrator; dla
roli USER kafelek jest ukryty, trasa przekierowuje, a aplikacja nie wysyła
żadnego zapytania do `/automations`). Pokazuje reguły z `GET /automations`:
nazwę, opis słowny zbudowany z JSON-a reguły ("Gdy …, jeśli …, wtedy …";
Core nie zwraca podsumowań), ostatnie uruchomienie, błąd wymagający uwagi
oraz trzy ostatnie wykonania. Reguł nie tworzy się ani nie edytuje w
aplikacji; służy do tego panel webowy.

- **Włączenie** reguły zmienia sterowanie ogrzewaniem, więc przechodzi przez
  `ConfirmationPolicy` (arkusz z konsekwencjami: reguła sama przełącza
  przekaźniki, w tym kotła i pompy; polecenia nie są potwierdzane fizycznie;
  tryb testowy GI Edge zostawia wyjścia wyłączone, a starsze urządzenia
  ESPHome przełączają się naprawdę; wstrzymane ogrzewanie blokuje włączanie,
  ale nie wyłączanie). **Wyłączenie** nie wymaga potwierdzenia.
- Przełącznik zawsze pokazuje stan z serwera. W trakcie zapisu zastępuje go
  wskaźnik postępu; stan zmienia dopiero odpowiedź `PATCH`, a wiersz z
  odpowiedzi zachowuje historię wykonań. Zapisy nie są ponawiane ani
  kolejkowane.
- **Usunięcie** wymaga potwierdzenia (operacja jest nieodwracalna i usuwa
  historię wykonań). `404 AUTOMATION_NOT_FOUND` oznacza, że reguły już nie ma:
  lista jest wczytywana ponownie.
- Wykonanie zakończone sukcesem jest opisane jako "Polecenie wysłane", nigdy
  jako zmiana stanu przekaźnika. Nieznane typy wyzwalaczy, warunków i akcji
  dają opis "Reguła niestandardowa".

## Pomieszczenia

Ekran **Ustawienia → Pomieszczenia** pokazuje pomieszczenia z `GET /rooms`
(nazwa i opis). Czytają go wszystkie role; **tworzyć, zmieniać nazwę i
przenosić urządzenia** mogą tylko właściciel i administrator. Dla roli USER
nie ma żadnej kontrolki edycji i aplikacja nie wysyła `POST` ani `PATCH`.
W aplikacji używamy słowa "pomieszczenie", tak jak panel webowy (plan pisze
"pokoje"). Pomieszczeń nie można usuwać z aplikacji.

- **Formularz** (dodawanie i edycja): nazwa po przycięciu ma 1-120 znaków,
  opis najwyżej 500; podpowiedzi nazw (Salon, Kuchnia, Sypialnia, Łazienka,
  Garaż, Pomieszczenie gospodarcze) są tylko przy tworzeniu. Aplikacja nie
  wysyła `sortOrder`, więc kolejność istniejącego pomieszczenia zostaje.
  `409 ROOM_NAME_EXISTS` (unikalność rozróżnia wielkość liter) pokazuje błąd
  przy polu, inne odrzucenia jeden komunikat w formularzu; zapis jest
  zablokowany do czasu odpowiedzi, więc nie da się go wysłać dwa razy.
  `404 ROOM_NOT_FOUND` zamyka formularz i odświeża listę.
- **Przeniesienie urządzenia**: wiersz "Pomieszczenie" na ekranie urządzenia
  (dla właściciela i administratora) otwiera wybór z opcją "Nieprzypisane".
  Do `PATCH /devices/:id` trafia wyłącznie `{"roomId": …}` (ciało budowane
  ręcznie; serwer odrzuca nieznane pola, a przyjmuje wiele, których stąd nie
  wolno wysłać). Nic nie jest optymistyczne: arkusz zamyka się po odpowiedzi
  2xx, a lista urządzeń i pomieszczeń jest wczytywana z serwera. Zmiana
  pomieszczenia nie wpływa na sterowanie ogrzewaniem, więc nie ma osobnego
  potwierdzenia.
- **Na ekranie głównym**, gdy nie ma żadnych pomieszczeń, właściciel i
  administrator widzą kartę "Utwórz pomieszczenie".
- Zapisy nie są ponawiane ani kolejkowane; błąd zostawia stan bez zmian.

## Plakietka aktualizacji

Karta **Ustawienia → Aktualizacje** (tylko właściciel i administrator; dla
pozostałych ról aplikacja nie wywołuje `GET /appliance/updates/status`)
pokazuje, czy ostatnie sprawdzenie znalazło aktualizację appliance'u, które
usługi jej dotyczą (np. "gi-core: wersja 1.4.0 → 1.5.0") i kiedy sprawdzenie
się odbyło. Stan jest tylko do odczytu: aplikacja nie sprawdza ani nie
instaluje aktualizacji, to robi panel webowy.

- Aktualizacja jest "dostępna" wyłącznie wtedy, gdy `lastCheck.updateAvailable`
  ma wartość `true`. Pole `lastError` to wolny tekst, który może być
  nieaktualny, więc o stanie nie decyduje; jest tylko wyświetlane.
- Core aktualizuje ten status co 15 minut i tylko na urządzeniu ze
  skonfigurowanym właścicielem appliance'u (`configured`). Bez tego, a także
  przed pierwszym sprawdzeniem, karta pokazuje stan "nieznany".
- Status jest wczytywany ponownie przy każdym otwarciu Ustawień. Błąd
  wczytania daje komunikat z przyciskiem ponowienia.

## Role w funkcjach v1.1

| Funkcja | OWNER, ADMIN | USER, SERVICE |
|---|---|---|
| Automatyzacje: lista, włączanie, wyłączanie, usuwanie | tak | kafelek ukryty, trasa przekierowuje, brak zapytań |
| Pomieszczenia: podgląd | tak | tak |
| Pomieszczenia: tworzenie, zmiana nazwy, przenoszenie urządzeń | tak | brak kontrolek, brak zapytań `POST` i `PATCH` |
| Plakietka aktualizacji | tak | brak karty, brak zapytania |

Role wynikają z katalogu endpointów, tak jak w M2.

## Tryb demo w v1.1

Demo obsługuje każdy z nowych ekranów w pamięci: lista automatyzacji ze
stanem (włączanie, wyłączanie i usuwanie działają na kopii danych),
pomieszczenia z tworzeniem i zmianą nazwy oraz przenoszenie urządzeń, a karta
aktualizacji pokazuje stan "nieznany" (z wariantem "dostępna aktualizacja"
dla testów). Nazwy z danych demo są tłumaczone zgodnie z językiem aplikacji.
Dane odświeżają się przy ponownym uruchomieniu demo.

## Testy kontraktowe v1.1

`management_contract_test.dart` działa na stosie kontraktowym jako
właściciel: tworzy pomieszczenie o unikalnej nazwie, zmienia ją, przenosi do
niego urządzenie i z powrotem, po czym usuwa pomieszczenie. Dla automatyzacji
zakłada wyłączoną regułę z nieistniejącym kodem roli i akcją wyłączającą,
która nie może się wykonać, sprawdza listę, włączanie, wyłączanie i
usuwanie, a na końcu sprząta. Aplikacja nie ma wywołań tworzenia automatyzacji
ani usuwania pomieszczeń; te wywołania istnieją tylko w teście.
Stos kontraktowy nie ma skonfigurowanego appliance'u, więc status
aktualizacji sprawdza się na żywo tylko w postaci "niekonfigurowany", a
wariant "dostępna aktualizacja" pokrywają testy jednostkowe, demo i mock.

```powershell
.\tools\dev-up.ps1 -Contract -RunId m5 -Seed
cd packages\gi_core_api
$env:GI_CORE_URL='<z dev-up>'; $env:FAKE_ESPHOME_URL='<z dev-up>'
dart test -t contract -j 1 test/contract/management_contract_test.dart
cd ..\..; .\tools\dev-up.ps1 -Contract -RunId m5 -Down
```

# Domy, sesja i kilka urządzeń

## Domy

Dotyczy nowszego GI Core; na starszym aplikacja nie pokazuje niczego z tej
sekcji. Decyzje: ADR [0022](decisions/0022-home-context-permissions.md) i
[0023](decisions/0023-data-scoping.md).

- **Wybór domu** jest pamiętany per urządzenie i konto. Przy jednym domu
  aplikacja nie pyta; przełącznik pojawia się przy kilku. Aktywny dom z rolą
  widać na ekranie głównym i w ustawieniach.
- **Brak dostępu:** konto bez żadnego domu widzi ekran z informacją, że dostęp
  nadaje właściciel, i przyciskiem odświeżenia.
- **Role:** potrzebne są jednocześnie rola w urządzeniu i rola w domu.
  Właściciel domu może wszystko, na co pozwala rola w urządzeniu; domownik
  steruje przełącznikami i harmonogramami, ale nie zmienia wstrzymania, nastawy,
  pomieszczeń ani automatyzacji; „tylko podgląd” i dostęp serwisowy niczego nie
  zmieniają.
- **Zmiana domu** czyści widoki poprzedniego domu i zamyka jego ekrany. Jest
  zablokowana, dopóki polecenie czeka na wynik.
- **Odebranie dostępu** w trakcie pracy aplikacja wykrywa po odmowie serwera, po
  powrocie na pierwszy plan lub po odświeżeniu.

## Sesja

Aplikacja prosi o tryb mobilny (token refresh w treści odpowiedzi) i działa
też z ciasteczkiem starszego GI Core; aktualizacja nie wylogowuje (ADR
[0020](decisions/0020-mobile-session-mode.md)). Po odświeżeniu tokenu
ponawiane są tylko odczyty. Zapis, który trafił na wygasły token, kończy się
prośbą o powtórzenie czynności.

## Kilka urządzeń GI Home

**Ustawienia → Moje GI Home**: dodawanie, przełączanie, własna nazwa i
usuwanie urządzeń w sieci lokalnej. Każde ma osobną sesję i dane (ADR
[0021](decisions/0021-saved-instances.md)).

# GI Boiler: podgląd w trybie obserwacji

Ekran „GI Boiler” pokazuje kocioł pracujący w trybie obserwacji (SHADOW),
w którym dotychczasowy sterownik nadal steruje kotłem, a GI Boiler jedynie
oblicza i raportuje swoje decyzje. Ekran jest **wyłącznie do odczytu**: nie ma
na nim żadnego przełącznika, pola ani przycisku wysyłającego dane, niezależnie
od roli użytkownika. Otwiera się z szczegółów urządzenia (wiersz „GI Boiler:
podgląd instalacji”, widoczny dla urządzeń rozpoznanych po nazwach encji).

## Zawartość

- tytuł z plakietką „Tryb obserwacji” i stały, niezamykalny baner „Tryb
  obserwacji — kotłem steruje dotychczasowy sterownik”;
- trzy kafle: temperatura w domu z nastawą potwierdzoną przez urządzenie,
  temperatura zewnętrzna i prognoza (lub „--”);
- uproszczony schemat instalacji (zasobnik paliwa, podajnik, kocioł z płomieniem,
  dmuchawa, zbiornik CWU, zawór 4-drogowy, pompa CO, powrót). Elementy
  obliczane przez sterownik są rysowane linią przerywaną i opisane „hipotet.”;
- lista „Pomiary” z wartością, pochodzeniem (pomiar, symulacja, obliczone)
  i wiekiem odczytu („12 s temu”);
- sekcja „Obliczone przez sterownik (hipotetyczne)”: stan regulatora, nastawa,
  zapotrzebowanie mocy i polecenia dla podajnika, dmuchawy, pomp i zaworu;
- alarmy odczytane z maski bitowej, diagnostyka i uwaga, że wartości
  hipotetyczne nie opisują rzeczywistych wyjść.

## Zasady

- Wartość starsza niż 2 minuty (według `lastSeenAt` encji) lub brakująca jest
  pokazywana jako „--” z napisem „brak aktualnych danych”, nigdy jako zero.
- Szacunki (np. ilość paliwa) mają dopisek „szac.”.
- Wartości obliczane nie są przedstawiane jako stan rzeczywistych wyjść; ekran
  nie pokazuje stanu wyjść w ogóle.
- Tryb urządzenia jest sprawdzany osobno. Gdy nie jest potwierdzony jako
  SHADOW, albo urządzenie zgłasza uzbrojone wyjścia, ekran pokazuje
  ostrzeżenie i nadal niczego nie pozwala zmienić.
- Wejście na ekran w szczegółach urządzenia nie twierdzi nic o trybie pracy.
- Przy uzbrojonych wyjściach (`diag.armed`, także nieświeżym albo z
  wyłączonej encji) mocne
  ostrzeżenie zastępuje baner i znacznik obserwacji, a polecenia, schemat i
  przypis nie są opisywane jako hipotetyczne. Na
  schemacie polecenia i stan regulatora mają dopisek „obl.” (obliczone). Ekran nadal nie pokazuje stanu
  wyjść.
- Odczyt obejmuje encje urządzenia (odświeżane co 5 s) oraz konfigurację
  urządzenia (co 30 s). Starszy GI Core bez tej trasy pokazuje same odczyty.
- Ekran działa w trybie demo (urządzenie „GI Boiler (obserwacja)”) oraz wobec
  `tools/mock_core --shadow-boiler`.
- Dostępność: tekst do 200%, schemat jest czytany jako jedno zdanie, a wartości
  i pochodzenie nie są oznaczane samym kolorem.

Zapis nastaw z aplikacji nie jest zaimplementowany.

# Zdarzenia urządzenia

Ekran „Zdarzenia” pokazuje dziennik, który zgłasza urządzenie: od najnowszego
wpisu, tak jak zwraca go GI Core. Otwiera się z szczegółów urządzenia (wiersz
„Zdarzenia urządzenia”) i jest wyłącznie do odczytu. Każdy użytkownik, który
może czytać dane domu urządzenia, widzi go niezależnie od roli w instancji.

## Zawartość

- liczba pokazanych wpisów i informacja o kolejności (od najnowszego);
- wpis: poziom ważności (słowem i ikoną, nie samym kolorem), moduł, surowy kod
  zdarzenia, czas odebrania przez GI Core i numer wpisu w dzienniku urządzenia;
- poziom lub moduł, którego aplikacja nie zna, jest pokazywany tak, jak go
  przysłano (poziom jako „Nieznany poziom”).

## Zasady

- GI Core zwraca najnowsze N wpisów i nie ma kursora ani sumy. Odpowiedź
  liczona dokładnie N wpisów może więc pomijać starsze. Aplikacja zaczyna od
  100, na żądanie prosi o 250, potem o 500 (najwięcej, na ile pozwala GI Core).
  Przy pełnej stronie ekran mówi, że mogą istnieć starsze zdarzenia; przy
  maksimum, że starszych nie da się odczytać.
- Pokazywany jest czas odebrania przez GI Core. Zegar urządzenia nie jest
  zamieniany na datę, bo zgłoszony czas nie jest czasem zegarowym.
- Zawartość zdarzenia (ładunek) nie jest interpretowana ani pokazywana.
- Dziennik jest odczytywany co 60 s, gdy ekran jest widoczny, i po
  przeciągnięciu w dół. Brak łączności zachowuje wpisy i pokazuje, od kiedy
  dane pochodzą. Starszy GI Core bez tej trasy dostaje komunikat zamiast listy.
- Dane są ograniczone do aktywnego domu i instancji: po zmianie domu lista jest
  czytana od nowa.
- Dziennika całego domu GI Core nie udostępnia, więc aplikacja go nie pokazuje.
- Ekran działa w trybie demo (GI Boiler ma ponad stronę wpisów) oraz wobec
  `tools/mock_core`.

# Dom i członkowie

**Ustawienia → Dom i członkowie** (na GI Core z domami) pokazuje domy
użytkownika z rolą w każdym, członków bieżącego domu oraz przyjmowanie
zaproszenia. Właściciel zmienia tu też nazwę domu i przenosi urządzenia do
innego domu. Ten sam przycisk „Przyjmij zaproszenie” jest na ekranie braku
dostępu do domu.

## Co można zrobić

| Czynność | Kto |
|---|---|
| zobaczyć członków domu | właściciel domu |
| zmienić rolę członka (właściciel, domownik, tylko podgląd) | właściciel domu |
| usunąć członka z domu | właściciel domu |
| opuścić dom | każdy członek (właściciel dopiero, gdy jest drugi) |
| przyjąć zaproszenie kodem | każdy zalogowany |
| zmienić nazwę domu (1–80 znaków) | właściciel domu |
| przenieść urządzenie z bieżącego domu do innego | właściciel obu domów |

## Przeniesienie urządzenia

Przed wysłaniem aplikacja pokazuje potwierdzenie z nazwami obu domów i
skutkami: urządzenie przestaje być przypisane do pomieszczenia, automatyzacje
dotychczasowego domu przestają na nie reagować (a automatyzacje nowego domu
wybierające encje według roli mogą zacząć), harmonogramy zostają przy
urządzeniu, dostęp do niego, historii i zdarzeń wynika z ról w nowym domu, a
pogoda i prognoza PV pochodzą z jego ustawień. Po przeniesieniu aplikacja
zapomina odczytane listy urządzeń i pomieszczeń i czyta je od nowa. Żaden zapis
nie jest powtarzany; gdy wynik nie jest znany, aplikacja to mówi i odświeża
dane.

Czynności niedostępne dla roli nie są oferowane, a przy członku, który nie może
zobaczyć listy, ekran wyjaśnia dlaczego. Ukrycie przycisku nie zastępuje
autoryzacji: każda czynność jest sprawdzana przez GI Core, a odmowa jest
pokazywana użytkownikowi. Usunięcie członka i opuszczenie domu wymagają
potwierdzenia, podobnie nadanie roli właściciela.

## Zasady

- Dom musi mieć co najmniej jednego właściciela. Aplikacja nie pozwala opuścić
  domu jedynemu właścicielowi i tłumaczy, co zrobić najpierw; odmowę serwera
  też pokazuje.
- Kod zaproszenia jest wpisywany w polu, które nie podpowiada ani nie uczy się
  treści. Nie jest zapisywany, logowany ani pokazywany w komunikatach, a pole
  znika razem z oknem. Zaproszenie działa jednorazowo i tylko dla konta, do
  którego zostało wysłane.
- Dane członków (adresy e-mail, imiona) są pokazywane tylko właścicielowi,
  wyłącznie na ekranie i nie są zapisywane na urządzeniu.
- Po przyjęciu zaproszenia lub opuszczeniu domu aplikacja odczytuje domy od
  nowa; zmiana domu jest wstrzymana, gdy czynność czeka na wynik.
- Dostęp serwisowy (czasowy) nie jest członkostwem, więc nie można go opuścić.

## Czego aplikacja nie robi

Zapraszanie osób, cofanie zaproszeń, lista i odrzucanie otrzymanych zaproszeń,
dostęp serwisowy, usuwanie domu i dziennik zmian domu nie są
zaimplementowane. Pierwsze cztery
czekają na ustalenia po stronie GI Core.

Ekran działa w trybie demo (zaproszenie `DEMO-INVITATION` dołącza do kolejnego
domu, a pusty dom „Warsztat” pozwala wypróbować przenoszenie) oraz wobec
`tools/mock_core`.

# Dodawanie urządzenia kodem i rozparowanie

Na GI Core z domami i trasami parowania właściciel dodaje urządzenie GI Home
kodem z jego ekranu. Wejście **Dodaj urządzenie** jest w **Ustawieniach** i na
ekranie **Dom**. Widzi je tylko konto z rolą OWNER lub ADMIN w instancji, które
jest zarazem właścicielem bieżącego domu.

## Przebieg

1. Na urządzeniu: Menu, System, Sparuj z GI Home. Urządzenie pokazuje kod.
2. W aplikacji: kod (wielkość liter i myślnik nie mają znaczenia; O, I, L są
   czytane jako 0, 1, 1), nazwa (1–80 znaków), bieżący dom i opcjonalnie jego
   pomieszczenie.
3. Na urządzeniu: przytrzymanie przycisku Potwierdź. Aplikacja sprawdza stan co
   około 2 s, tylko na pierwszym planie i tylko przy wybranym domu parowania.
   GI Home kończy swoją część parowania właśnie przy tych odczytach.
4. Po sukcesie można otworzyć nowe urządzenie. Dopóki nie prześle pierwszych
   danych, ekran szczegółów mówi, że na nie czeka.

Kod jest ważny 10 minut. Parowanie można anulować. Żadne wysłanie nie jest
powtarzane samoczynnie; po niepewnym wyniku ten sam kod można wysłać ponownie,
a GI Home zwróci to samo parowanie (z nazwą i pomieszczeniem z pierwszego
wysłania). Aplikacja zapamiętuje identyfikator otwartego parowania (nie kod),
osobno dla konta i domu, przez godzinę.

## Rozparowanie

Na ekranie szczegółów urządzenia GI Edge właściciel może je rozparować po
potwierdzeniu: dane dostępu urządzenia są unieważniane, wpis i historia
zostają, urządzenie jest widoczne jako offline, a ponowne parowanie tworzy nowy
wpis. Urządzenie trzeba rozparować także na jego ekranie. Gdy GI Cloud nie
potwierdzi unieważnienia tożsamości, aplikacja to mówi.

## Czego aplikacja nie robi

Nie skanuje kodów QR, nie potwierdza parowania za urządzenie i nie ma
przełącznika dostępu urządzeń przez Relay. W trybie demo działa dowolny pełny
kod poza `0000-0000`, a potwierdzenie jest symulowane. `tools/mock_core`
obsługuje te same trasy. Parowania nie sprawdzono z prawdziwym GI Core,
urządzeniem ani GI Cloud.

# Skrót do GI Boiler na ekranie Dom

Gdy w bieżącym domu jest urządzenie rozpoznane jako GI Boiler, ekran **Dom**
pokazuje dla każdego takiego urządzenia skrót do ekranu GI Boiler. Skrót
zawiera tylko nazwę i informację, że to podgląd bez sterowania z aplikacji: bez
odczytów, bez żadnego sterowania i bez twierdzeń o trybie pracy urządzenia
(tryb i ewentualne uzbrojenie wyjść pokazuje ekran GI Boiler). Lista urządzeń nie mówi, czym jest
urządzenie, więc aplikacja raz odczytuje szczegóły każdego urządzenia GI Edge
(zob. [load-budget.md](load-budget.md)).

# Połączenie: najpierw sieć domowa, potem GI Cloud

Zapisane urządzenie może mieć dwie drogi: adres w sieci domowej i dostęp
przez GI Cloud. Aplikacja sama wybiera jedną dla każdego żądania, bez
ponownego logowania do GI Home i bez przeładowania ekranów.

## Zasady

- Najpierw sieć domowa (do 4 s), a dopiero po nieudanej próbie GI Cloud. Na
  samych danych komórkowych najpierw GI Cloud, a sieć domowa dopiero, gdy on
  zawiedzie. Sprawdzony adres domowy obowiązuje
  60 s, potem jest sprawdzany ponownie.
- Na GI Cloud aplikacja co minutę, na pierwszym planie, próbuje wrócić do
  sieci domowej. Robi to też po powrocie na pierwszy plan, po zmianie sieci i
  po błędzie transportu.
- Droga jest używana dopiero, gdy pod nią odpowiada to samo urządzenie (ten
  sam odcisk). Sprawdzenie nie niesie haseł, tokenów ani ciasteczek. Token GI
  Cloud trafia tylko do konsoli GI Cloud.
- Żadne polecenie nie jest wysyłane drugi raz ani drugą drogą. Tylko odczyty
  mogą być ponowione.
- W domu GI Cloud nie jest potrzebny, nawet gdy logowanie do niego wygasło.
  Poza domem pasek „Nie znaleziono GI Home w sieci Wi-Fi” prowadzi do
  logowania.
- Przez GI Cloud nie działa strumień powiadomień na żywo; licznik odświeża się
  co 30 s.

## Jak włączyć

W **Ustawieniach** urządzenia z siecią domową: **Dodaj dostęp zdalny (GI
Cloud)**. Urządzenie dodane przez GI Cloud po komunikacie, że połączenie w
domu nie jest szyfrowane, samo szuka adresu w sieci domowej: przy dodawaniu,
po starcie, po powrocie na pierwszy plan i po zmianie sieci. Urządzenie
zapisane tak wcześniej ma w Ustawieniach **Używaj domowego Wi-Fi** i wymaga
jednego potwierdzenia znalezionego adresu.

Po wygaśnięciu logowania do GI Cloud Ustawienia pokazują **Zaloguj się do GI
Cloud**, także w domu.

Sprawdzone wyłącznie na atrapach w testach, nie z prawdziwym GI Cloud ani
urządzeniem. Decyzja: [ADR 0027](decisions/0027-lan-first-with-cloud-fallback.md).
