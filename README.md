# KosmoQuiz 🚀 — Firebase Auth + Provider + SQLite

Aplikacja edukacyjna na Androida: wybierz odpowiedź dotykiem, a następnie
potrząśnij telefonem, aby przejść dalej. Projekt we Flutterze, zgodny z
makietami dołączonymi w `docs/`.

## Stan tej wersji

Wersja źródłowa z dodanym **Firebase Authentication (e-mail i hasło)** oraz
**Provider + ChangeNotifier**. Kod rejestracji, logowania, wylogowania, stan
zalogowania i ekran błędów są przygotowane. **NIE połączono jeszcze z konkretnym
projektem Firebase na koncie Google użytkownika** — to wymaga jednorazowego
uruchomienia `flutterfire configure` i włączenia Email/Password w Firebase Console.

**Na Windowsie zacznij od `FIREBASE_START_WINDOWS.md`** albo uruchom
`USTAW_FIREBASE_WINDOWS.bat`. W ZIP-ie jest tymczasowy `lib/firebase_options.dart`;
narzędzie FlutterFire nadpisze go prawdziwymi ustawieniami.
Do czasu konfiguracji pojawia się ekran informujący o braku Firebase (nie jest to
symulacja działającego logowania).

Kod został sprawdzony pod kątem struktury plików, ale **nie uruchomiono w tym
środowisku `flutter pub get`, `flutter analyze`, `flutter test` ani kompilacji
APK po zmianach**. Zweryfikuj je na swoim komputerze z Flutterem.

## Co jest w kodzie

- 24 polskie pytania startowe; każda runda losuje 10 różnych pytań.
- Cztery odpowiedzi, 1 punkt za poprawną, informacja po wyborze i podsumowanie.
- Akcelerometr: po odpowiedzi potrząśnięcie kontynuuje; przycisk Dalej działa
  także bez czujnika. Zabezpieczenie przed podwójnym gestem i ruchem w tle.
- SQLite: własne pytania z dodawaniem, listą, edycją i usuwaniem.
- Firebase Authentication: ekran logowania i rejestracji, wylogowanie, trwała sesja konta.
- Provider/ChangeNotifier: najlepszy wynik, liczba ukończonych rund, licznik własnych pytań.
- Walidacja formularza oraz potwierdzenia usuwania i porzucania zmian.
- Aktualny publiczny endpoint NASA APOD, opis, obraz lub link do wideo.
- Ostatnia ciekawostka zapisana lokalnie; quiz działa bez internetu.
- Lista pytań pobierana po 20 rekordów, runda po 10 pytań, limit pamięci obrazów.
- Ciemny interfejs po polsku i ikona aplikacji. Treści NASA są po angielsku.
- Testy jednostkowe, testy SQLite i test widżetowy dodawania pytania.
- CI: analiza, testy i APK. CD: publikacja APK w GitHub Releases po tagu `v*`.

## Uruchomienie na Androidzie

**Najpierw skonfiguruj Firebase:** `FIREBASE_START_WINDOWS.md`.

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
Rejestracja/ pierwsze logowanie wymagają internetu. Quiz i SQLite pozostają lokalne.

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

Repozytorium zdalne nie zostało jeszcze utworzone. Zawartość tego folderu
powinna trafić do głównego katalogu repozytorium (bez dodatkowego folderu nadrzędnego).
Workflow znajduje się w `.github/workflows/android.yml`.

Po połączeniu GitHuba można opublikować kod i uruchomić workflow.
Ręcznie: utwórz puste repozytorium i w katalogu projektu wykonaj:

```sh
git init
git add .
git commit -m "Pierwsza wersja KosmoQuiz"
git branch -M main
git remote add origin ADRES_TWOJEGO_REPOZYTORIUM
git push -u origin main
```

W zakładce **Actions** poczekaj na zielony wynik i pobierz artefakt
**KosmoQuiz-Android**. Można też uruchomić workflow ręcznie przez **Run workflow**.
Wysyłanie tagu tworzy wydanie dopiero po udanych testach i buildzie:

```sh
git tag v1.0.0
git push origin v1.0.0
```

GitHub Actions potrzebuje uprawnień zapisu do zawartości tylko w zadaniu
publikowania wydania; pozostałe zadanie ma dostęp wyłącznie do odczytu.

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
w pamięci, nie są gwarantowane offline. Firebase Authentication obsługuje konta e-mail/hasło. Aplikacja nie używa Firestore ani analityki.

## Świadomie mały zakres

Brak rankingu online, synchronizacji pytań i historii wyników. Konta Firebase służą wyłącznie do uwierzytelniania. Statystyki Providera są w pamięci bieżącej sesji i resetują się po jej zakończeniu. CRUD dotyczy
własnych pytań, a nie wbudowanej bazy. Próg potrząśnięcia (2.7 g) i odstępy
czasowe znajdują się w `lib/domain/shake_detector.dart`; wymagają sprawdzenia
na docelowym telefonie. Nie korzystamy z żyroskopu ani przechylania do wyboru odpowiedzi.

## Dodane pliki

- `lib/firebase_options.dart` — plik zastępczy, generowany ponownie przez FlutterFire CLI.
- `lib/ui/auth.dart` — formularze rejestracji / logowania Firebase.
- `lib/state/app_state.dart` — globalny ChangeNotifier.
- `FIREBASE_START_WINDOWS.md` — krok po kroku dla Windowsa.
- `USTAW_FIREBASE_WINDOWS.bat` — skrypt uruchamiający CLI.
- `POKAZ_PROWADZACEMU.md` — mapa wymagań na zaliczenie.
- `test/app_state_test.dart` — testy stanu globalnego.

**Ważne:** bez wygenerowanej konfiguracji Firebase APK z CI uruchomi się
jedynie na ekranie konfiguracji — nie może wtedy służyć jako dowód działania logowania.
