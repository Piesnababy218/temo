@echo off
setlocal
chcp 65001 >nul
cd /d "%~dp0"
echo.
echo === KosmoQuiz: polaczenie Firebase z Twoim kontem ===
echo Najpierw wlacz Email/Password w Firebase Console.
echo.
where flutter >nul 2>nul
if errorlevel 1 (
  echo BLAD: Flutter nie jest dostepny w PATH.
  goto :failed
)
where dart >nul 2>nul
if errorlevel 1 (
  echo BLAD: Dart nie jest dostepny w PATH.
  goto :failed
)
where firebase >nul 2>nul
if errorlevel 1 (
  echo Firebase CLI nie znaleziono. Probuje zainstalowac...
  where npm >nul 2>nul
  if errorlevel 1 (
    echo BLAD: Brak Node.js / npm. Pobierz Node.js z https://nodejs.org/
    goto :failed
  )
  call npm install -g firebase-tools
  if errorlevel 1 goto :failed
)
echo.
echo === 1. Logowanie Google ===
call firebase login
if errorlevel 1 goto :failed
echo.
echo === 2. Instalowanie FlutterFire CLI ===
call dart pub global activate flutterfire_cli
if errorlevel 1 goto :failed
echo.
echo === 3. Konfiguracja Androida: pl.edu.kosmoquiz ===
echo Wybierz swoj projekt Firebase. Zgadzaj sie na nadpisanie firebase_options.dart.
call dart pub global run flutterfire_cli:flutterfire configure --platforms=android --android-package-name=pl.edu.kosmoquiz
if errorlevel 1 goto :failed
echo.
echo === 4. Pobieranie zaleznosci ===
call flutter pub get
if errorlevel 1 goto :failed
echo.
echo GOTOWE! W Android Studio wykonaj flutter run (pelny restart).
pause
exit /b 0
:failed
echo.
echo Konfiguracja nie zostala zakonczona. Otworz FIREBASE_START_WINDOWS.md.
pause
exit /b 1
