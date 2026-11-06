# KosmoQuiz 🚀

Aplikacja edukacyjna na Androida: wybierz odpowiedź dotykiem, a następnie
potrząśnij telefonem, aby przejść dalej. Projekt we Flutterze, zgodny z
makietami dołączonymi w `docs/`.

## Stan tej wersji

Pierwsza wersja została zbudowana na GitHub Actions.
Analiza Fluttera zakończyła się powodzeniem (dwie wskazówki stylu),
wszystkie 22 testy przeszły i powstał instalator APK debug.
[Sprawdzony build](https://github.com/Piesnababy218/temo/actions/runs/42206475905)
udostępnia artefakt **KosmoQuiz-Android**.

APK służy do demonstracji i zaliczenia. Pozostaje ręczne sprawdzenie aplikacji
na fizycznym telefonie, szczególnie czułości potrząśnięcia.
Test interfejsu korzysta z kontrolowanego repozytorium; rzeczywisty SQLite
ma osobne testy CRUD, stronicowania i trwałości danych.

## Co jest w kodzie

- 24 polskie pytania startowe; każda runda losuje 10 różnych pytań.
- Cztery odpowiedzi, 1 punkt za poprawną, informacja po wyborze i podsumowanie.
- Akcelerometr: po odpowiedzi potrząśnięcie kontynuuje; przycisk Dalej działa
  także bez czujnika. Zabezpieczenie przed podwójnym gestem i ruchem w tle.
- SQLite: własne pytania z dodawaniem, listą, edycją i usuwaniem.
- Walidacja formularza oraz potwierdzenia usuwania i porzucania zmian.
- Aktualny publiczny endpoint NASA APOD, opis, obraz lub link do wideo.
- Ostatnia ciekawostka zapisana lokalnie; quiz działa bez internetu.
- Lista pytań pobierana po 20 rekordów, runda po 10 pytań, limit pamięci obrazów.
- Ciemny interfejs po polsku i ikona aplikacji. Treści NASA są po angielsku.
- Testy jednostkowe, testy SQLite i test widżetowy dodawania pytania.
- CI: analiza, testy i APK. CD: publikacja APK w GitHub Releases po tagu `v*`.

## Uruchomienie na Androidzie

Wymagania: Flutter **3.47.9 stable**, JDK 17, Android SDK 36 i narzędzia
Androida. Najłatwiej zainstalować Android Studio i wtyczkę Flutter.
Minimalny system telefonu: Android 7.0 (API 24).

1. Rozpakuj projekt i otwórz folder `kosmoquiz` w Android Studio lub VS Code.
2. W terminalu, w katalogu z `pubspec.yaml`, wykonaj:

```sh
flutter doctor
flutter doctor --android-licenses
flutter pub get
flutter analyze --no-fatal-infos
flutter test
flutter run
```

Podłącz telefon przez USB, włącz opcje programisty i debugowanie USB, a następnie
zaakceptuj komunikat telefonu. `flutter devices` powinno wyświetlić urządzenie.
Na emulatorze można użyć przycisku Dalej; sam gest sprawdź na fizycznym telefonie.
Aplikacja nie prosi o lokalizację, aparat ani mikrofon.

## Instalator APK

```sh
flutter build apk --debug
```

Plik: `build/app/outputs/flutter-apk/app-debug.apk`.
To wersja demonstracyjna podpisana kluczem debug, do testów i zaliczenia,
a nie publikacji w Google Play. Różne maszyny CI mogą użyć różnych kluczy debug;
wtedy przed instalacją nowej paczki trzeba odinstalować poprzednią
(odinstalowanie usuwa lokalne pytania). Dla stałych aktualizacji należy później
skonfigurować własny klucz podpisujący w sekretach GitHub.

## GitHub i CI/CD

Repozytorium: https://github.com/Piesnababy218/temo

Workflow znajduje się w `.github/workflows/android.yml`. Pull requesty
uruchamiają analizę, testy i build. Zmiany na `main` i tagi `v*`
również uruchamiają pipeline. W zakładce **Actions** wybierz udany przebieg
i pobierz artefakt **KosmoQuiz-Android**. Po rozpakowaniu otrzymasz
`app-debug.apk`. Artefakt APK jest przechowywany przez 14 dni.

Tag wersji publikuje APK w GitHub Releases dopiero po udanych testach i buildzie:

```sh
git tag v1.0.0
git push origin v1.0.0
```

Zadanie publikowania wydania ma uprawnienia zapisu do zawartości;
zadanie testów i budowania ma tylko dostęp do odczytu.

## Struktura

- `lib/domain/` - model pytania, stan rundy, detektor potrząśnięcia.
- `lib/data/` - SQLite i pytania startowe.
- `lib/services/` - NASA APOD, normalizacja HTML i cache.
- `lib/ui/` - menu, quiz/wynik, CRUD pytań, ciekawostka, wspólne komponenty.
- `android/` - projekt Androida, manifest, ikona i Gradle Wrapper.
- `test/` - testy logiki, bazy, API i formularza.
- `docs/` - projekt UI, wymagania oraz instrukcja ręcznej weryfikacji.

## API i dane

Źródło: https://science.nasa.gov/wp-json/wp/v2/apod-basic?per_page=1

Używany jest nowy publiczny feed APOD, bez klucza. Stary endpoint
`api.nasa.gov/planetary/apod` jest wycofywany; ta aplikacja go nie używa.
Pobierane są tylko wybrane pola. HTML jest konwertowany na zwykły tekst;
odnośniki otwierane są w przeglądarce. Przy materiale filmowym aplikacja nie
próbuje renderować adresu jako zdjęcia. Zachowany jest autor i link do źródła.
Prawa do fotografii pozostają przy wskazanych autorach.

Dokumentacja: https://api.nasa.gov/ i https://github.com/nasa/apod-api

Baza `kosmoquiz.db` jest lokalna. Własne pytania nie są wysyłane na serwer.
Cache `apod.json` przechowuje jedną ciekawostkę. Obrazy mają ograniczony cache
w pamięci, nie są gwarantowane offline. Nie ma logowania ani analityki.

## Świadomie mały zakres

Brak rankingu online, kont, synchronizacji i historii wyników. CRUD dotyczy
własnych pytań, a nie wbudowanej bazy. Próg potrząśnięcia (2.7 g) i odstępy
czasowe znajdują się w `lib/domain/shake_detector.dart`; wymagają sprawdzenia
na docelowym telefonie. Nie korzystamy z żyroskopu ani przechylania do wyboru odpowiedzi.
