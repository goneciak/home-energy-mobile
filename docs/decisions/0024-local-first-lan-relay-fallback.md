# 0024. Dostęp lokalny najpierw, Relay jako zapas

- **Status:** Przyjęta jako kierunek; w aplikacji działa tylko część lokalna,
  przejście na Relay **nie jest zaimplementowane**. Uzupełnia
  [0004](0004-lan-transport-policy.md) i [0021](0021-saved-instances.md).
- **Zmiana:** dostęp zdalny wybierany ręcznie opisuje
  [0025](0025-remote-access-gi-cloud-gateway.md).
- **Data:** 2026-12-02
- **Plan:** §0 (Zdalny dostęp), §9, D6

## Kontekst

Dokumentacja integracyjna backendu (commit `8644a96`) zapisuje decyzję
produktową: aplikacja mobilna łączy się lokalnie, a przez Relay tylko wtedy,
gdy w sieci domowej nie ma odpowiedzi, żeby nie obciążać serwera.

## Decyzja

- W tej samej sieci aplikacja rozmawia bezpośrednio z GI Core przez HTTP pod
  adresem IP lub nazwą mDNS, w granicach `TransportPolicy` z ADR 0004.
- Relay ma być wyłącznie zapasem po braku odpowiedzi lokalnej w krótkim
  czasie.
- Aplikacja rozmawia zawsze z GI Core, nigdy bezpośrednio ze sterownikiem
  kotła.
- Adres znaleziony w sieci jest wskazówką, nie dowodem tożsamości urządzenia.

## Konsekwencje

- Dzisiejsza aplikacja działa tylko w sieci lokalnej. Poza domem nie ma
  dostępu i nie wolno go obiecywać (sklep, instrukcje, ekrany).
- Przejście na Relay wymaga osobnej decyzji i kontraktu po stronie backendu,
  transportu w aplikacji, testów na żywo i przeglądu zasad z ADR
  [0015](0015-network-change-no-write-replay.md): zmiana drogi nie może
  ponawiać zapisów.
- Potwierdzanie tożsamości urządzenia w LAN pozostaje otwartym tematem (ADR
  [0005](0005-appliance-fingerprint-single-profile.md)).
