# 0022. Kontekst domu, wykrywanie możliwości i PermissionResolver

- **Status:** Przyjęta. Rozszerza [0013](0013-feature-probing.md).
- **Data:** 2026-12-01
- **Plan:** §2, §6.2, §12.8, §16

## Kontekst

Nowsza wersja GI Core dzieli dane na domy: `GET /homes` zwraca domy konta z
rolą w każdym (`OWNER`, `MEMBER`, `VIEWER`, dostęp serwisowy), a część
endpointów przyjmuje `homeId`. Starsza wersja nie ma domów i odrzuca nieznane
pola. Aplikacja ma działać z obiema i nie wie z góry, która odpowiada.

## Decyzja

- **Wykrywanie możliwości** ma trzy wyniki (`HomeSupport`). Odpowiedź 200 z
  `GET /homes` (także pusta lista) to `supported`, tylko `HTTP_404` to
  `unsupported`, każdy inny wynik to `unknown` i nie zmienia wcześniejszego
  potwierdzenia. `homeId` wysyłamy wyłącznie przy `supported` i tylko tam,
  gdzie katalog endpointów go deklaruje.
- **`HomeContext`** (`features/homes`) opisuje stan: Core bez domów,
  ładowanie, brak dostępu, wymagany wybór, aktywny dom, domy niedostępne.
  Wybór jest pamiętany per instancja i konto. Jeden dostępny dom jest
  wybierany sam; bez zapamiętanego wyboru przy kilku domach aplikacja pyta.
- **Odświeżanie** następuje po logowaniu i przywróceniu sesji, po powrocie na
  pierwszy plan, przy pull-to-refresh i po odmowie, która może oznaczać zmianę
  dostępu (`HOME_FORBIDDEN`, `HOME_NOT_FOUND`, `HTTP_403`, `DEVICE_NOT_FOUND`
  otwartego urządzenia) oraz po pustej liście urządzeń aktywnego domu. Działa
  jedno żądanie naraz, a ta sama odmowa i pusta lista pytają ponownie najwyżej
  raz na 30 s.
- **Niepotwierdzony wynik `unsupported`.** Dopóki zapamiętany stan „Core bez
  domów” nie zostanie potwierdzony w tej sesji, aplikacja pyta o listy bez
  `homeId`, jak starszy Core, a zapisy zależą wyłącznie od roli w instancji
  (decyzja bez zmian). Na ekranie widać w tym czasie tylko dane, które da się
  pokazać jako dane jednego domu: lista obejmująca kilka domów (także zapisana
  wcześniej na telefonie przez starszą wersję aplikacji) nie jest pokazywana,
  a ekran urządzeń pokazuje błąd z możliwością ponowienia, dopóki domy nie
  zostaną odczytane i nie zostanie wybrany jeden z nich. Nazwy encji w
  automatyzacjach są w tym czasie puste (bez błędu).
- **Nieudany odczyt** zostawia ostatnio potwierdzone domy, chyba że dostęp był
  podważony. Lista z pamięci podręcznej służy tylko do wyświetlania i nie
  daje uprawnień. Dopóki domy są niedostępne, aplikacja na pierwszym planie
  ponawia odczyt sama, z rosnącymi odstępami (5, 10, 30, 60 s). Tak samo
  ponawia, gdy stan „Core bez domów” jest tylko zapamiętany i w tej sesji
  jeszcze niepotwierdzony. Lista pobrana bez `homeId`, która obejmuje kilka
  domów (urządzenia, pomieszczenia, automatyzacje), jest odrzucana.
- **`PermissionResolver`** jest jedynym miejscem decyzji. Operacja wymaga roli
  w instancji (z katalogu endpointów) **oraz** uprawnienia z roli w domu
  zasobu:

  | Rola w domu | Odczyt | Diagnostyka | Sterowanie (przełączniki, harmonogramy) | Zarządzanie (ogrzewanie, nastawa, pomieszczenia, automatyzacje) |
  |---|---|---|---|---|
  | OWNER | tak | tak | tak | tak |
  | MEMBER | tak | tak | tak | nie |
  | VIEWER | tak | nie | nie | nie |
  | dostęp serwisowy | tak | tak | nie | nie |
  | nieznana lub brak | nie | nie | nie | nie |

  Gdy Core nie ma domów, decydują same role z katalogu, jak dotąd. Gdy nie
  wiadomo, czy ma domy, albo jaka jest rola w domu, zapisy są zablokowane.
- **Interfejs nie zastępuje autoryzacji.** Każde żądanie sprawdza GI Core;
  odmowa jest obsługiwana także wtedy, gdy aplikacja uznała operację za
  dozwoloną.

## Konsekwencje

- Pozytywne: jedna aplikacja dla obu wersji; starsza nie dostaje nowych pól i
  nie pokazuje interfejsu domów; macierz ról jest testowana w całości.
- Negatywne: bez odpowiedzi z `GET /homes` na GI Core z domami zapisy czekają
  na potwierdzenie. Zmiana dostępu jest widoczna dopiero po jednym z
  wymienionych zdarzeń, nie natychmiast.
