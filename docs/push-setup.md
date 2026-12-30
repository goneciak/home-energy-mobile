# Konfiguracja powiadomień push (Firebase i Apple)

Aplikacja obsługuje powiadomienia push przez FCM na Androidzie i iOS. Pliki
konfiguracyjne Firebase i klucze prywatne nie są commitowane do repozytorium.
Bez nich aplikacja buduje się i działa, tylko bez push.

## Identyfikatory aplikacji

| Platforma | Wariant | Identyfikator |
| --- | --- | --- |
| Android | `prod` | `pl.gihome.gi_home` |
| Android | `dev` | `pl.gihome.gi_home.dev` |
| Android | `beta` | `pl.gihome.gi_home.beta` |
| iOS | `Runner` | `pl.gihome.giHome` |

## Firebase

1. W Firebase Console utwórz projekt (lub użyj istniejącego).
2. Dodaj do niego **trzy aplikacje Android**, po jednej na każdy identyfikator z
   tabeli, oraz **jedną aplikację Apple** z Bundle ID `pl.gihome.giHome`.
3. Dopiero po dodaniu wszystkich trzech aplikacji Android pobierz
   `google-services.json`. To jeden plik, który zawiera wszystkie trzy nazwy
   pakietów.
4. Pobierz `GoogleService-Info.plist` aplikacji Apple.

Jeśli w `google-services.json` brakuje nazwy pakietu budowanego wariantu, build
Androida kończy się błędem `No matching client found for package name`.

## Gdzie umieścić pliki

| Plik | Miejsce |
| --- | --- |
| `google-services.json` | `app/android/app/google-services.json` |
| `GoogleService-Info.plist` | `app/ios/Runner/GoogleService-Info.plist` |

Oba pliki są w `.gitignore`.

- **Android:** plugin `com.google.gms.google-services` włącza się sam, gdy plik
  istnieje.
- **iOS:** faza budowania „Copy GoogleService-Info.plist” kopiuje plik do
  aplikacji, gdy istnieje. Nie dodawaj go ręcznie do projektu w Xcode.

## Apple

Push wymaga płatnego członkostwa w **Apple Developer Program**. Darmowy zespół
(Personal Team) nie może podpisać uprawnień push, więc podpisanie aplikacji z
obecnym `Runner.entitlements` się nie powiedzie.

1. Certificates, Identifiers & Profiles → **Identifiers** → App ID
   `pl.gihome.giHome`: włącz capabilities **Push Notifications** i **Time
   Sensitive Notifications**. Obie są wymagane: odpowiadające im wpisy są w
   `app/ios/Runner/Runner.entitlements`, a bez drugiej alarmy krytyczne nie
   przebijają trybów skupienia.
2. **Keys** → nowy klucz z usługą **Apple Push Notifications service (APNs)**,
   dla środowisk Sandbox i Production. Pobierz plik `.p8` (można to zrobić
   tylko raz) i zanotuj **Key ID** oraz **Team ID**. Klucza nie dodawaj do
   repozytorium.
3. Firebase Console → *Ustawienia projektu → Cloud Messaging → Konfiguracja
   aplikacji Apple → Klucz uwierzytelniania APNs*: wgraj `.p8` i podaj Key ID
   oraz Team ID.
4. Po zmianie capabilities odśwież profil provisioningowy (przy podpisie
   automatycznym robi to Xcode).

Tryb tła `remote-notification` jest już zadeklarowany w `Info.plist`. Części iOS
nie da się zbudować ani sprawdzić bez macOS.

## Sprawdzenie

1. Zbuduj aplikację z plikami na miejscu i zainstaluj ją na telefonie.
2. Zaloguj się i zezwól na powiadomienia.
3. W ustawieniach powiadomień wyślij powiadomienie testowe.

## Linki `gihome://`

Dotknięcie powiadomienia push działa na obu platformach. Otwieranie linków
`gihome://` spoza aplikacji (przeglądarka, inna aplikacja) obsługuje tylko
Android; na iOS schemat nie jest zarejestrowany.
