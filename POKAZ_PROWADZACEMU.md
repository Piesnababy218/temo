# Krótka ściąga: co pokazuje KosmoQuiz

## Moduły

| Wymaganie | Realizacja | Miejsce |
|---|---|---|
| Interfejs Flutter | Ciemny motyw, ekran quizu, formularze | `lib/ui/` |
| Model danych | Pytanie oraz logika wyniku | `lib/domain/` |
| REST API | NASA APOD (HTTP, JSON), obsługa błędu i cache | `lib/services/apod_service.dart` |
| Baza SQLite | `questions`, CRUD własnych pytań | `lib/data/question_store.dart` |
| Globalny stan | Provider + ChangeNotifier + notifyListeners | `lib/state/app_state.dart`, `lib/ui/home.dart` |
| Logowanie Firebase | Firebase Authentication: e-mail + hasło | `lib/ui/auth.dart`, `lib/main.dart` |
| Sensory | Akcelerometr do przejścia po odpowiedzi | `lib/domain/shake_detector.dart` |
| Offline | Pytania w SQLite; ostatnia ciekawostka z cache | `lib/data/`, `lib/services/` |

## Co uruchomić na zaliczeniu

1. Pokaż rejestrację, zalogowanie i wylogowanie Firebase (po konfiguracji usługi).
2. W Firebase Console pokaż użytkownika w Authentication → Users.
3. Zaloguj się, zrób 10 pytań i pokaż liczbę ukończonych quizów w menu.
4. Dodaj własne pytanie i pokaż zmianę licznika w menu — to `notifyListeners()`.
5. Pokaż `QuestionStore.round()` z `ORDER BY RANDOM() LIMIT 10` oraz CRUD.
6. Pokaż NASA APOD i komunikat przy problemie z siecią.
7. Wyjaśnij działanie akcelerometru; na emulatorze użyj przycisku Dalej.

## Odpowiedzi na trzy ważne pytania

**Dlaczego Provider?** Jeden obiekt `AppState` jest udostępniony wielu ekranom. Po
`notifyListeners` nasłuchujący przez `context.watch` widżet menu odświeża statystyki.

**Dlaczego i Firebase, i SQLite?** Firebase Authentication zarządza tożsamością i
hasłem; SQLite lokalnie przechowuje pytania. To dwie różne odpowiedzialności.

**Czy wszystko jest zsynchronizowane online?** Nie. W Firebase są konta, a
SQLite pozostaje lokalne dla urządzenia. Statystyki Providera są w pamięci
bieżącej sesji i zerują się po ponownym uruchomieniu/wylogowaniu.
