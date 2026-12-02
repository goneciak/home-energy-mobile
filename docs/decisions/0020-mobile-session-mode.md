# 0020. Tryb mobilny sesji: token refresh w body, zgodność z ciasteczkiem

- **Status:** Przyjęta. Zastępuje [0001](0001-cookie-refresh.md) w części o
  przenoszeniu tokenu refresh; doprecyzowuje
  [0015](0015-network-change-no-write-replay.md) w części o replayu po 401.
- **Data:** 2026-11-30

## Kontekst

Nowsza wersja GI Core ma tryb mobilny: z nagłówkiem `X-GI-Client: mobile`
login i refresh zwracają token refresh w body, a refresh przyjmuje go w body
`{refreshToken}`. Starsza wersja ignoruje nagłówek, wydaje i czyta wyłącznie
ciasteczko. Aplikacja nie wie z góry, która wersja działa, a urządzenie może
zostać zaktualizowane lub cofnięte przy zapisanej sesji.

## Decyzja

- Login i refresh zawsze wysyłają `X-GI-Client: mobile`.
- Zapisany token to `RefreshCredential` z transportem `cookie` albo `body`,
  pod dotychczasowym kluczem `p/<profileId>/rt`. Wpis bez pola `transport`
  (starsza aplikacja) to ciasteczko, więc aktualizacja nie wylogowuje.
- Każdy refresh wysyła token jednocześnie jako `Cookie` i w body. Jedno
  żądanie działa w obu wersjach, przenosi sesję cookie do trybu mobilnego i
  z powrotem. Sprawdzają to testy kontraktowe na obu wersjach.
- Odpowiedź: `refreshToken` z body ma pierwszeństwo, potem `Set-Cookie`;
  brak obu kończy sesję (`protocol`) i starego tokenu nie wysyła się drugi
  raz. Przy loginie brak obu to `REFRESH_COOKIE_MISSING`.
- Koniec sesji liczy się z `refreshExpiresIn` (lub z `Max-Age` ciasteczka);
  rotacja go nie przedłuża.
- Bez zmian: pojedynczy lot, zapis przed użyciem, bramka `GET /health/live`
  po niejednoznacznym wyniku, sprawdzenie odcisku urządzenia, zachowanie
  tokenu offline i przy niedostępnym secure storage. `REUSED` ma własny
  komunikat.
- Po 401 ponawiany jest wyłącznie `GET`. `POST`, `PUT`, `PATCH` i `DELETE`
  odświeżają sesję i kończą się kodem
  `SESSION_RENEWED_ACTION_NOT_REPEATED`; użytkownik powtarza czynność sam.
  Wyjątek: wylogowanie jest ponawiane jawnie, bo zakończenie sesji jest
  idempotentne.

## Konsekwencje

- Pozytywne: jedna ścieżka kodu dla obu wersji, bez wykrywania trybu i bez
  ponownego logowania po aktualizacji; żadne polecenie nie jest wysyłane
  dwa razy.
- Negatywne: token jest w żądaniu refresh w dwóch miejscach (to samo
  połączenie i ten sam adres co dotąd). Użytkownik może raz zobaczyć prośbę
  o powtórzenie czynności, gdy token wygasł w drodze.
