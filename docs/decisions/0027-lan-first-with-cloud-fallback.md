# 0027. Sieć domowa najpierw, GI Cloud automatycznie jako zapas

- **Status:** Przyjęta; zaimplementowana i sprawdzona na atrapach.
  Niesprawdzona z prawdziwym GI Cloud i urządzeniem. Realizuje zapas z
  [0024](0024-local-first-lan-relay-fallback.md) i zastępuje ręczny wybór
  drogi z [0025](0025-remote-access-gi-cloud-gateway.md).
- **Data:** 2026-12-30
- **Plan:** §0 (Zdalny dostęp), §9, D6

## Kontekst

Zapisane urządzenie miało dokładnie jedną drogę, więc po połączeniu przez GI
Cloud aplikacja nie korzystała z Wi-Fi w domu.

## Decyzja

- Urządzenie z obiema drogami ma jednego klienta na cały czas życia.
  `RoutedAdapter` wybiera drogę dla każdego żądania według `ConnectionRouter`,
  więc sesja GI Home i ekrany zostają przy zmianie drogi.
- Kolejność: sieć domowa, potem bramka GI Cloud. Gdy system zgłasza same
  dane komórkowe, najpierw bramka, a sieć domowa po jej niepowodzeniu.
- Urządzenie znane tylko przez GI Cloud dostaje adres domowy samo (nazwy
  `.local`, ten sam odcisk), jeśli przy dodawaniu pokazano komunikat o
  nieszyfrowanym połączeniu w domu.
- Droga jest wydawana dopiero po `/health/live` i `/setup/status` ze zgodnym
  odciskiem, bez danych uwierzytelniających. Inne urządzenie lub reset pod
  adresem domowym znaczą tylko „nie ma go tutaj”; reset przyjmuje się
  wyłącznie z odpowiedzi przez GI Cloud.
- Adapter nigdy nie wysyła żądania drugi raz (ADR
  [0015](0015-network-change-no-write-replay.md)).
- Format zapisu pozostaje w wersji 2; droga zdalna jest dopisywana jako
  `path.relay`. Starsza wersja aplikacji ją pomija.

## Konsekwencje

- Zmiana Wi-Fi na inne Wi-Fi bez powrotu na pierwszy plan jest zauważana
  dopiero po błędzie lub po 60 s.
- Zimny start poza domem trwa o 1,5–4 s dłużej.
- Instalacje zapisane tylko przez GI Cloud przed tą zmianą nie odzyskują
  adresu domowego same (byłoby to ciche przejście z `https` na `http`).
