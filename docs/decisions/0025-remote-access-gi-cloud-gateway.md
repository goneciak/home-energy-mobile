# 0025. Dostęp zdalny przez bramkę HTTP GI Cloud

- **Status:** Przyjęta; zaimplementowana i sprawdzona na lokalnych atrapach.
  Niesprawdzona jeszcze z prawdziwym GI Cloud i urządzeniem. Zmienia
  [0024](0024-local-first-lan-relay-fallback.md) w części o dostępie zdalnym,
  uzupełnia [0004](0004-lan-transport-policy.md) i
  [0021](0021-saved-instances.md).
- **Zmiana:** ręczny wybór drogi zastępuje
  [0027](0027-lan-first-with-cloud-fallback.md).
- **Data:** 2026-12-03
- **Plan:** §0 (Zdalny dostęp), §9, D6

## Kontekst

Właściciel ma łączyć się z urządzeniem spoza domu tak jak przez przeglądarkę:
logowanie w konsoli GI Cloud, potem adres urządzenia w domenie dostępu
zdalnego, który serwuje to samo `/api/v1`.

## Decyzja

- Aplikacja jest zwykłym klientem HTTPS tej bramki: logowanie w GI Cloud,
  lista urządzeń, jednorazowo otwierany odnośnik i ciasteczko `gi_remote`.
  Bez WebView, bez własnego klienta WebSocket GI Relay i bez zmian w backendzie.
- Ścieżka połączenia zapisanego urządzenia to `lan` albo `remote` (adres
  konsoli, identyfikator urządzenia, adres zdalny). Adres zdalny musi należeć
  do tego urządzenia w domenie konsoli, inaczej wpis jest odrzucany.
- Hasło do GI Cloud nie jest zapisywane. Token GI Cloud leży w bezpiecznym
  magazynie (`p/<profil>/cloud`) i znika przy usunięciu urządzenia,
  wylogowaniu z GI Cloud, resecie i reinstalacji. Ciasteczko `gi_remote` jest
  tylko w pamięci.
- Sesja GI Home (konto urządzenia) jest osobna i przeżywa ponowne logowanie
  do GI Cloud.
- Ciasteczko jest odnawiane dopiero przy żądaniu, które go potrzebuje (po
  25 min), nigdy z zegara. Po odmowie bramki ponawiany jest tylko `GET`; zapis
  kończy się jako niewysłany ([0015](0015-network-change-no-write-replay.md)).
- Błędy certyfikatu nie są omijane, a `TransportPolicy` bez zmian.
- Przełączenie z sieci domowej na zdalną robi użytkownik; nie ma
  automatycznej drabinki lokalnie, potem Relay z 0024.

## Konsekwencje

- Sesja GI Cloud trwa 24 godziny i nie ma odświeżania: raz na dobę trzeba
  ponownie wpisać hasło do GI Cloud.
- Brak powiadomień, strumieni zdarzeń i informacji o stanie łącza urządzenia
  innej niż odpowiedź na żądanie. Operacje dłuższe niż limit bramki (około
  25 s) nie powiodą się.
- Odpytywanie działa jak w domu (ten sam budżet żądań i backoff).
- Powrót do sieci domowej: „Połącz w sieci domowej” albo wyszukiwanie
  urządzenia; zapisane urządzenie o tym samym odcisku zachowuje swój wpis.
- `tools/lib/src/mock_core/mock_cloud.dart` odtwarza konsolę i bramkę na
  potrzeby testów; nie zastępuje próby z prawdziwą usługą.
