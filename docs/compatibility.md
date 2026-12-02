# Deklaracja kompatybilności z GI Core

Aplikacja mobilna mówi do urządzenia GI Home (backend GI Core) przez REST.
Ten dokument mówi, z którą wersją backendu została sprawdzona, co aplikacja
robi, gdy backend jest inny, i jak zmienić przypięcie.

## Wersja objęta testami

Plik [`contract/backend.lock`](../contract/backend.lock) jest jedynym źródłem
prawdy. Stan na dzień tego dokumentu:

| Pole | Wartość |
|---|---|
| Repozytorium | `home-energy-poc` (zob. `repository=` w pliku) |
| Gałąź | `main` |
| `sha` | `8be59cd907df1af964a817331edbcf8e1597d3e2` |
| `shortSha` | `8be59cd` |
| `pinnedAt` | `2026-11-19` |

Test `app/test/tooling/store_docs_test.dart` sprawdza, że ten dokument zawiera
`sha`, `shortSha` i `pinnedAt` z pliku. Zmiana przypięcia bez zmiany tego
dokumentu zatrzymuje testy.

## Dwie generacje GI Core

Aplikacja rozpoznaje generację po zachowaniu, nie po numerze wersji.

| | `8be59cd` (przypięty) | `0690b4f` (nowszy) |
|---|---|---|
| Domy (`GET /homes`) | brak (`HTTP_404`): bez interfejsu domów, `homeId` nigdy nie jest wysyłany | wybór domu, `homeId`, role w domu ([ADR 0022](decisions/0022-home-context-permissions.md)) |
| Sesja | ciasteczko refresh | tryb mobilny, token w treści ([ADR 0020](decisions/0020-mobile-session-mode.md)) |
| Testy kontraktowe na żywo (2026-12-01) | tak | tak, z jednym domem i z kilkoma |
| Fixture'y | `fixtures/core/8be59cd/` | wybrane odpowiedzi w `fixtures/core/0690b4f/` (dane testowe) |
| Snapshot specyfikacji | `contract/openapi/core-8be59cd.json` | brak |

Wyniki z 2026-12-01 (`dart test -t contract -j 1`, własne stosy z
`-Seed -EdgeSim`), jako zaliczone / niezaliczone / pominięte:

| Stos | Wynik |
|---|---|
| `8be59cd` | 97 / 0 / 10 |
| `0690b4f`, jeden dom | 99 / 0 / 8 |
| `0690b4f`, kilka domów (`-MultiHome`) | 105 / 0 / 2 |

Pominięte są testy, które dotyczą drugiego układu (domy albo ich brak), oraz
test dwóch urządzeń jednocześnie, którego w tym przebiegu nie uruchomiono. Żadnej
z generacji nie sprawdzono z obecną aplikacją na fizycznym urządzeniu GI Home, a
testu `integration_test` dla domów nie uruchomiono na emulatorze ani telefonie.
Przypięcie zostaje na `8be59cd`, dopóki właściciel nie zdecyduje inaczej.

## Zakres przypięcia

**Deklarowany zakres:** wersja 1.0 aplikacji jest sprawdzona z GI Core na
commicie z tabeli (testy kontraktowe na żywo, nagrane fixture'y w
`packages/gi_core_api/test/fixtures/core/8be59cd/`, snapshot specyfikacji
`contract/openapi/core-8be59cd.json`). Zakresu „od–do” nie deklarujemy:
wspieramy ten commit, sprawdzony commit `0690b4f` i nowsze wydania, dopóki nocny test kontraktowy na `main`
backendu (kanarek, nie blokuje) i `tools/spec_diff.dart` nie zgłaszają dryfu.
Starsze wersje backendu nie były sprawdzane.

Pełna lista endpointów, których używa aplikacja, z fixture'ami i testami na
żywo: [backend-contract.md](backend-contract.md) (generowany).

## Jak aplikacja reaguje na inny backend

Stan faktyczny w kodzie, bez obietnic:

- **Brak bramki wersji.** Aplikacja nie porównuje wersji GI Core z żadnym
  zakresem i nie pokazuje komunikatu „zaktualizuj urządzenie” ani „zaktualizuj
  aplikację”. To znana luka, nie zachowanie do obiecania w sklepie.
- **Domy i sesja.** Obsługę domów rozstrzyga `GET /homes`, a transport
  tokenu refresh odpowiedź logowania i odświeżenia. Zapisana sesja przechodzi
  między generacjami bez ponownego logowania (sprawdzone testami
  kontraktowymi).
- **Wykrywanie funkcji (feature probing).** Dla opcjonalnych funkcji
  (harmonogramy, plan PV, historia, lista sesji) aplikacja raz na połączenie i
  zalogowanego użytkownika sprawdza tanim GET-em, czy trasa istnieje.
  Tylko potwierdzone `HTTP 404` ukrywa funkcję; brak rozstrzygnięcia zostawia ją
  widoczną. Kod: `packages/gi_core_api/lib/src/probe/capability_probe.dart`,
  `app/lib/src/features/appliance/application/core_capabilities.dart`,
  ADR [0013](decisions/0013-feature-probing.md).
- **Zmiana wersji w trakcie sesji.** Zmiana wersji w
  `GET /appliance/updates/status` powtarza sondy funkcji.
- **Brak trasy przy łączeniu.** Odpowiedź, która nie wygląda jak GI Core
  (`RouteAbsent`, `404`, nieoczekiwana odpowiedź lub kształt), daje na ekranie
  łączenia komunikat „to nie wygląda na urządzenie GI Home”
  (`connect_screen.dart`), a nie crash.
- **Zmieniony kształt odpowiedzi.** W aplikacji dekodowanie jest tolerancyjne
  (`DecodeMode.tolerant`: nieznane wartości wyliczeń mają wariant `unknown`,
  liczby jako tekst są akceptowane); niezgodny kształt to
  `ApiFailure.unexpectedShape` pokazany jako błąd, nigdy wyjątek, który
  wywraca aplikację. Tryb ścisły (nieznane pole to błąd) działa tylko w testach
  kontraktowych, żeby dryf było widać przed wydaniem. Zob. ADR
  [0002](decisions/0002-hand-written-api-client.md).
- **Wykrywanie dryfu przed wydaniem.** `tools/spec_diff.dart` porównuje
  żywą specyfikację ze snapshotem w `contract/openapi/`; `contract.yml`
  uruchamia go co noc. Backend nigdy nie jest tu modyfikowany.

## Co zapisujemy przy wydaniu

Pipeline wydania kopiuje `contract/backend.lock` do artefaktów wydania. Stan
faktyczny (sprawdzony 2026-11-22):

| Pipeline | Kopiuje | Gdzie |
|---|---|---|
| `.github/workflows/build.yml` | tak | `app/build/app/outputs/bundle/prodRelease/backend.lock`, obok AAB, w artefakcie `app-prod-release-aab` |
| `codemagic.yaml` | tak | `release-info/` |
| fastlane | tak | `build/release-info/` |

Ten sam SHA wpisuje się w tabelę wydań w
[release-runbooku](release-runbook.md#2-tag-v-i-zapis-refu-backendu) i w
notatki wydania. Jeśli któryś z pipeline'ów przestanie kopiować plik, to
jest błąd wydania.

## Jak zmienić przypięcie

1. Wybierz nowy commit backendu (kanarek na `main` pokazuje, czy się
   zgadza). Backend jest tylko do odczytu.
2. Zmień `sha`, `shortSha` i `pinnedAt` w `contract/backend.lock`.
3. Podnieś stack kontraktowy (`tools/dev-up.ps1 -Contract -RunId <id> -Seed`),
   nagraj fixture'y (`tools/seed_core.dart --fixtures`, opis w
   [development.md](development.md)) do katalogu nowego `shortSha`, zrób
   snapshot specyfikacji (`tools/spec_diff.dart --write-snapshot`).
4. Uruchom testy kontraktowe (`dart test -t contract -j 1`) i `spec_diff`;
   rozbieżności rozstrzygnij w katalogu endpointów
   (`packages/gi_core_api/lib/src/catalog/`), potem wygeneruj
   [backend-contract.md](backend-contract.md).
5. Zaktualizuj ten dokument (tabela wyżej). Test dryfu to wymusza.
6. Wpis do tabeli wydań przy najbliższym tagu.

Zmianę przypięcia robi się w osobnym PR razem z nagranymi fixture'ami.

## GI Boiler

Ekran GI Boiler korzysta z `GET /devices/{id}/boiler/config` oraz z encji
urządzenia. Trasa istnieje w nowszej generacji GI Core; starsza odpowiada
`HTTP_404`, co aplikacja traktuje jako brak konfiguracji (ekran pokazuje wtedy
same odczyty). Kształt odpowiedzi tej trasy jest odtworzony w fixture'ach testowych
(`fixtures/core/0690b4f/BoilerConfigController_get/`); test kontraktowy na
żywo wymaga stosu z urządzeniem GI Boiler. Aplikacja nie wywołuje
metody zapisu tej trasy.

### Stan względem commitu `8644a96`

Porównanie z kodem backendu, bez uruchomienia; przypięcie się nie zmienia i
testów kontraktowych na tym commicie nie uruchomiono.

- `boiler/config`: `notRemote` to obiekt z listami `SERVICE` i `LOCAL_ONLY`.
  Aplikacja dekoduje ten kształt (inny traktuje jako pusty), a fixture'y,
  tryb demo i `tools/mock_core` go używają. Stosy kontraktowe nie wytwarzają
  urządzenia GI Boiler, więc fixture jest wyprowadzony z kodu usługi.
- Sterownik może zgłaszać `device.mode=SHADOW` także z uzbrojonymi wyjściami.
  Gdy `diag.armed` jest prawdą (także nieświeżą), ekran zamiast informacji o
  obserwacji pokazuje ostrzeżenie.
- Bit 7 maski alarmów to podejrzenie wygaśnięcia ognia (zatrzymanie
  nadzorowane, potwierdzane na urządzeniu). Gdy `shadow.alarm_mask` nie jest
  aktualna, aplikacja czyta `diag.alarm_mask`.
- Dostęp: lokalnie najpierw; zapas przez Relay nie jest zaimplementowany
  ([ADR 0024](decisions/0024-local-first-lan-relay-fallback.md)).
- Powiadomień o alarmach (push, historia) aplikacja nie ma.
- Parowanie kodem i rozparowanie korzystają z tras `device-pairing`. Core bez
  tych tras odpowiada `HTTP_404`, co aplikacja odróżnia od błędnego kodu
  (`PAIRING_CODE_INVALID`) i prosi o aktualizację GI Home. Fixture'y są
  napisane ręcznie z kodu backendu; testy kontraktowe tych tras nie istnieją.

## Zdarzenia urządzeń i członkowie domu

Ekran zdarzeń korzysta z `GET /devices/{id}/events?limit=`, ekran „Dom i
członkowie” z `GET /homes/{homeId}/members`, `POST /homes/invitations/accept`,
`PUT /homes/{homeId}/members/{userId}/role` i
`DELETE /homes/{homeId}/members/{userId}`, a także `PATCH /homes/{homeId}`
(treść odpowiedzi nie jest czytana; aplikacja odczytuje domy od nowa) i
`PUT /homes/devices/{deviceId}/home`. Trasy istnieją w nowszej generacji GI
Core; starsza odpowiada `HTTP_404`, co aplikacja traktuje jako brak funkcji
(ekran zdarzeń pokazuje komunikat, a ekran domów w ogóle się nie otwiera, bo
starszy GI Core nie ma domów).

Odpowiedzi tych tras nie mają nagrań: fixture'y w
`fixtures/core/0690b4f/DeviceEventsController_list/` oraz
`HomesController_*` są pisane ręcznie na podstawie kodu usług, a testy
kontraktowe na żywo są zwolnione z powodem (stosy kontraktowe nie mają
dziennika zdarzeń, dodatkowych członków ani tokenu zaproszenia). Pokrywają je
testy jednostkowe, tryb demo i `tools/mock_core`.
