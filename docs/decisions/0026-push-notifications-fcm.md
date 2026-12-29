# 0026. Powiadomienia push przez FCM (Android i iOS)

- **Status:** Przyjęta; zaimplementowana po stronie aplikacji i klienta API.
  Wymaga plików konfiguracyjnych Firebase (`google-services.json`,
  `GoogleService-Info.plist`) i testów na fizycznych telefonach po wdrożeniu
  backendu.
- **Data:** 2026-12-28

## Kontekst

GI Core i GI Cloud wdrożyły kontrakt powiadomień push (`POST/GET/DELETE /api/v1/push/installations`, `GET /api/v1/notifications`, `/unread-count`, `/stream`, `/preferences`, `/overrides`). Aplikacja komunikuje się wyłącznie z GI Core (zarówno w LAN, jak i zdalnie przez bramkę GI Cloud).

## Decyzja

- Obie platformy (Android i iOS) używają Firebase Cloud Messaging (`provider: "FCM"`).
- Aplikacja nie zmienia identyfikatorów (`pl.gihome.gi_home` z sufiksami `.dev`/`.beta` na Androidzie oraz `pl.gihome.giHome` na iOS).
- Plugin Gradle `com.google.gms.google-services` jest nakładany warunkowo tylko wtedy, gdy `google-services.json` istnieje lokalnie, a inicjalizacja `Firebase.initializeApp()` działa z łagodnym fallbackiem (`PushBridgeStatus.notConfigured`), żeby CI i buildy bez plików Firebase nie przestawały działać.
- Android tworzy trzy wymagane kanały: `gi_info`, `gi_warning`, `gi_critical`.
- Przed wylogowaniem (`logout`, `logoutAll`, odwołanie bieżącej sesji, usunięcie aktywnej instancji) aplikacja zawsze próbuje wywołać `DELETE /api/v1/push/installations/:appInstallId` z ważnym tokenem Bearer.
- W LAN licznik i lista aktualizują się przez SSE (`GET /notifications/stream`) z fallbackiem do odpytywania co 30 s; zdalnie wyłącznie przez odpytywanie co 30 s.
- Na pierwszym planie systemowy baner nie jest pokazywany; dla `CRITICAL` i `push.test` pokazywany jest baner wewnątrz aplikacji.

## Konsekwencje

- Pliki `google-services.json` i `GoogleService-Info.plist` są ignorowane przez git.
- Żadne prywatne klucze (`.p8`, konto usługi JSON) nie trafiają do repozytorium mobilnego.
- Testy końcowe na fizycznych telefonach z Androidem i iOS pozostają wymagane przed wydaniem.
