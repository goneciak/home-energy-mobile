# 0023. Zakres danych: instancja, konto i dom

- **Status:** Przyjęta. Uzupełnia [0021](0021-saved-instances.md) i
  [0022](0022-home-context-permissions.md).
- **Data:** 2026-12-01
- **Plan:** §8.3, §11, §12

## Kontekst

Telefon może znać kilka urządzeń GI Home, kilka kont i kilka domów. Dane
jednego zakresu nie mogą pojawić się w innym: ani z pamięci podręcznej, ani ze
spóźnionej odpowiedzi.

## Decyzja

- **`ScopeKey`** (`core/data/scope_key.dart`) buduje klucze danych użytkownika:
  `profileId`, konto i opcjonalnie dom. Klucze w secure storage zostają pod
  prefiksem `p/<profileId>/`, więc usunięcie instancji i czyszczenie po
  reinstalacji je obejmują.
- **Migawka urządzeń** ma osobny wpis dla każdego domu. Wpis sprzed domów jest
  czytany tylko jako zakres bez domu. Migawki domów, do których konto straciło
  dostęp, są usuwane po potwierdzonej odpowiedzi `GET /homes`.
- **`DataScope`** mówi providerom, czyje dane wolno pokazać i czy wolno już
  pytać. Dopóki dom nie jest znany, ekrany czekają albo pokazują błąd, nigdy
  dane innego domu.
- **Zmiana domu** przebudowuje providery danych, anuluje trwające odczyty
  (`CancelToken`), czyści pamięć ETag i zamyka ekrany, arkusze i dialogi
  poprzedniego domu (`HomeBound`).
- **Polecenia nie są anulowane, przenoszone ani ponawiane.** Przełączenie domu
  lub instancji czeka na polecenie w toku (`CommandGuard`). Gdy dom zmieni się
  mimo to (np. odebrany dostęp) przed poznaniem wyniku, użytkownik dostaje
  trwały komunikat, żeby sprawdził stan urządzenia.

## Konsekwencje

- Pozytywne: izolacja wynika z kluczy i z przebudowy providerów, nie z
  czyszczenia pamiętanego w każdym ekranie.
- Negatywne: pierwsze wejście do domu zaczyna się od pustego widoku. Nowy
  provider danych zależnych od domu musi obserwować `DataScope`; pilnują tego
  tylko testy.
