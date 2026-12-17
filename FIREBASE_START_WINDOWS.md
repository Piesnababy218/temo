# KosmoQuiz – ostatnia konfiguracja Firebase na Windows

**Kod logowania i rejestracji jest w ZIP-ie.** Jedyną rzeczą, której autor
paczki nie może wykonać za użytkownika, jest utworzenie / wybranie projektu
Firebase na **Twoim koncie Google**. Dopóki tego nie zrobisz, aplikacja
pokaże ekran „Brakuje połączenia z Firebase”. To celowy komunikat, a nie
zepsuty login. Żadna demonstracyjna baza kont ani fikcyjne hasła nie są używane.

## 1. Konsola Google

1. Otwórz https://console.firebase.google.com/ i zaloguj się.
2. Utwórz projekt o dowolnej nazwie, np. `KosmoQuiz` (Google Analytics nie jest wymagane).
3. Wejdź w **Build / Authentication / Get started / Sign-in method**.
4. Wybierz **Email/Password**, włącz **Email/Password** i zapisz.
   Nie musisz włączać linków e-mail ani Firestore.

## 2. Narzędzia do powiązania projektu

Użyj PowerShella w Windowsie (wymagany już działający Flutter i Android Studio).

- Jeżeli nie masz Node.js i polecenia `npm`, zainstaluj Node.js ze strony https://nodejs.org/.
- Następnie możesz uruchomić dołączony plik `USTAW_FIREBASE_WINDOWS.bat`.
  Otwórz go z rozpakowanego folderu `kosmoquiz` — **nie** bezpośrednio z ZIP-a.
- Skrypt sprawdza narzędzia, instaluje Firebase CLI i FlutterFire CLI,
  uruchamia logowanie Google i konfigurację aplikacji.
- Wybierz swój projekt Firebase. Jeżeli narzędzie spyta, czy nadpisać
  `lib/firebase_options.dart`, odpowiedz **tak**: obecny plik jest tylko
  celową konfiguracją zastępczą.

Zamiast skryptu możesz ręcznie uruchomić **w folderze z `pubspec.yaml`**:

```powershell
npm install -g firebase-tools
firebase login
dart pub global activate flutterfire_cli
dart pub global run flutterfire_cli:flutterfire configure --platforms=android --android-package-name=pl.edu.kosmoquiz
flutter pub get
flutter run
```

Wybierz ten sam projekt, w którym włączyłeś Email/Password.
Identyfikator pakietu Android w źródłach to **`pl.edu.kosmoquiz`**.

Komenda `flutterfire configure` generuje prawdziwy `lib/firebase_options.dart`
i może utworzyć plik `android/app/google-services.json` / potrzebną konfigurację
Androida. Te pliki zależą od Twojego projektu Firebase; nie da się ich
uczciwie uzupełnić z pustego ZIP-a.

## 3. Uruchom i pokaż prowadzącemu

```powershell
flutter clean
flutter pub get
flutter analyze
flutter test
flutter run
```

1. Na emulatorze otwórz aplikację.
2. Wybierz **Zarejestruj się**; wpisz nowy e-mail i hasło (min. 6 znaków).
3. Po rejestracji pojawi się menu KosmoQuiz.
4. Zrób quiz. W menu zmieni się najlepszy wynik i liczba ukończonych rund.
5. Dodaj własne pytanie. W menu zmieni się licznik pytań.
6. Kliknij ikonę wylogowania w prawym górnym rogu, a potem zaloguj się ponownie.
7. Sprawdź Firebase Console → Authentication → Users — zarejestrowane konto
   powinno pojawić się na liście użytkowników.

## Gdzie znaleźć kod

- `lib/ui/auth.dart` — rejestracja, logowanie i błędy FirebaseAuthException.
- `lib/main.dart` — Firebase.initializeApp, authStateChanges, bramka logowania.
- `lib/state/app_state.dart` — globalny stan ChangeNotifier.
- `lib/ui/home.dart` — Provider / context.watch, statystyki, wylogowanie.
- `lib/ui/quiz.dart` — zapis wyniku po ukończeniu rundy.
- `lib/ui/questions.dart` — odświeżanie licznika własnych pytań.
- `lib/data/question_store.dart` — lokalna relacyjna baza SQLite.

## Co jest online, a co offline

Firebase Authentication sprawdza konta zdalnie. Pierwsze logowanie oraz
rejestracja wymagają internetu; Firebase może zachowywać sesję pomiędzy
uruchomieniami, ale nie obiecujemy pełnej obsługi logowania offline.
Po zalogowaniu quiz i własne pytania działają lokalnie w SQLite.
Dane z bazy pytań są współdzielone **na jednym urządzeniu** między kontami,
nie są synchronizowane przez Firebase. Jeśli wymagane są oddzielne zestawy
pytań dla każdego konta, trzeba dodatkowo rozbudować model danych.

**Providerowe statystyki najlepszego wyniku i ukończonych quizów dotyczą
bieżącej zalogowanej sesji aplikacji.** Po restarcie/wylogowaniu się resetują;
nie są przechowywane w Firebase ani SQLite. Same pytania w SQLite pozostają.

## Rozwiązywanie problemów

- `flutterfire: not recognized` — użyj komendy `dart pub global run flutterfire_cli:flutterfire ...`
  z instrukcji powyżej albo dodaj katalog `Pub/Cache/bin` do Windows PATH.
- `firebase: not recognized` — sprawdź `npm --version`, zainstaluj `firebase-tools`
  przez `npm install -g firebase-tools` i uruchom nowy terminal.
- `operation-not-allowed` — w konsoli Firebase włącz **Email/Password**.
- `FirebaseOptions ...` / ekran konfiguracji — ponownie uruchom
  `flutterfire configure`, sprawdź wybrany projekt i zrób pełny restart aplikacji.
- Jeśli Gradle nie startuje, skopiuj projekt z OneDrive do prostego folderu,
  np. `C:\Projekty\kosmoquiz`, i otwórz go ponownie w Android Studio.

Oficjalne informacje: https://firebase.google.com/docs/flutter/setup
oraz https://firebase.google.com/docs/auth/flutter/start
