# 0019. Automatyzacje: włączenie z potwierdzeniem, wyłączenie bez, tekst budowany po stronie aplikacji

- **Status:** Przyjęta (v1.1)
- **Data:** 2026-11-23
- **Plan:** §4.3, backlog v1.1+ (pkt 1), rozszerza [ADR 0009](0009-switch-confirmation-semantics.md)

## Kontekst

Reguła automatyzacji GI Core (`/automations`) po zdarzeniu wartości encji
może wykonać akcje `set_switch` na dowolnym zapisywalnym przełączniku
urządzenia wyzwalającego, w tym na przekaźnikach kotła i pompy. Silnik reguł
działa niezależnie od strategii sterowania ogrzewaniem. Zachowanie zależy od
urządzenia: wstrzymane ogrzewanie blokuje każde włączenie (`HEATING_SUSPENDED`,
wyłączenie nadal przechodzi), tryb testowy GI Edge zostawia wyjścia
wyłączone, a starsze urządzenia ESPHome ignorują dry-run i przełączają się
naprawdę. Sukces wykonania na GI Edge znaczy "polecenie wysłane", nie stan
przekaźnika. `GET /automations` zwraca surowe wiersze (trigger, conditions i
actions jako JSON), bez opisów słownych.

## Decyzja

1. **Włączenie reguły przechodzi przez `ConfirmationPolicy`** jako arkusz
   (`ConfirmationKind.sheet`) z konsekwencjami: reguła sama przełącza
   przekaźniki, polecenia nie są potwierdzane fizycznie, tryb testowy różni
   się między GI Edge a ESPHome, wstrzymane ogrzewanie blokuje włączanie.
   **Wyłączenie** jest kierunkiem bezpiecznym i nie wymaga potwierdzenia
   (tak jak wyłączenie przełącznika). **Usunięcie** wymaga okna
   potwierdzenia, bo jest nieodwracalne i kasuje historię wykonań.
2. **Bez optymistycznego UI.** Przełącznik pokazuje stan z serwera; w trakcie
   zapisu zastępuje go wskaźnik postępu, a stan zmienia dopiero odpowiedź
   `PATCH`. Zapisy nie są kolejkowane ani ponawiane (ADR 0015).
3. **Opis reguły buduje aplikacja** z JSON-a ("Gdy …, jeśli …, wtedy …"),
   z nazwami encji z listy urządzeń, a w razie braku z kodem roli. Nieznane
   typy dają opis "Reguła niestandardowa", więc nowe typy reguł w Core nie
   psują ekranu. Model jest pisany ręcznie, bo backend nie publikuje schematu
   odpowiedzi.
4. **Wykonanie z sukcesem to "Polecenie wysłane"**, nigdy zmiana stanu
   przekaźnika.
5. **Role:** wyłącznie OWNER i ADMIN; dla pozostałych ról trasa przekierowuje
   i aplikacja nie wysyła żadnych zapytań do `/automations`.

## Konsekwencje

- Użytkownik widzi skutek włączenia reguły, zanim ją włączy; kosztem jest
  jedno dodatkowe stuknięcie.
- Edytora ani tworzenia reguł nie ma w aplikacji (poza zakresem); reguły
  tworzy panel webowy.
- Opis tekstowy może odbiegać od panelu webowego w drobnych sformułowaniach
  i wymaga aktualizacji, gdy Core doda nowe typy reguł.
