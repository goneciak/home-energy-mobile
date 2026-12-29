# Konfiguracja powiadomień push (Firebase + Apple)

Aplikacja jest już gotowa na powiadomienia push przez FCM na Androidzie i iOS.
Żadne pliki konfiguracyjne ani klucze prywatne nie są commitowane do repozytorium.

## Identyfikatory aplikacji

- **Android (`prod`):** `pl.gihome.gi_home`
- **Android (`dev`):** `pl.gihome.gi_home.dev`
- **Android (`beta`):** `pl.gihome.gi_home.beta`
- **iOS (`Runner`):** `pl.gihome.giHome`

## Gdzie umieścić pobrane pliki lokalnie

1. **Android:** `app/android/app/google-services.json`
2. **iOS:** `app/ios/Runner/GoogleService-Info.plist`

Oba pliki są w `.gitignore`. Plugin `com.google.gms.google-services` na Androidzie
włącza się automatycznie po wykryciu pliku `google-services.json`.

## Apple Developer

1. Dla Bundle ID `pl.gihome.giHome` włącz capability **Push Notifications**
   (opcjonalnie **Time Sensitive Notifications** dla `CRITICAL`).
2. Utwórz klucz APNs (`.p8`) i wgraj go w Firebase Console →
   *Ustawienia projektu → Cloud Messaging → Konfiguracja aplikacji Apple*
   razem z Key ID i Team ID.
