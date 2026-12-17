import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'data/question_store.dart';
import 'firebase_options.dart';
import 'services/apod_service.dart';
import 'state/app_state.dart';
import 'ui/auth.dart';
import 'ui/home.dart';
import 'ui/shared.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  PaintingBinding.instance.imageCache.maximumSize = 12;
  PaintingBinding.instance.imageCache.maximumSizeBytes = 24 * 1024 * 1024;
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  bool firebaseReady = false;
  String? firebaseError;
  try {
    final options = DefaultFirebaseOptions.currentPlatform;
    if (options.projectId != 'FIREBASE_NOT_CONFIGURED') {
      await Firebase.initializeApp(options: options);
      firebaseReady = true;
    }
  } catch (error) {
    firebaseError = error.toString();
  }
  runApp(KosmoApp(firebaseReady: firebaseReady, firebaseError: firebaseError));
}

class KosmoApp extends StatelessWidget {
  final bool firebaseReady;
  final String? firebaseError;
  const KosmoApp({super.key, required this.firebaseReady, this.firebaseError});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider<AppState>(
    create: (_) => AppState(),
    // Provider musi być PONAD MaterialApp/Navigatorem. Dzięki temu jest też
    // dostępny z ekranów otwieranych przez Navigator.push (quiz i pytania).
    child: MaterialApp(
    title: 'KosmoQuiz',
    debugShowCheckedModeBanner: false,
    locale: const Locale('pl'),
    supportedLocales: const [Locale('pl'), Locale('en')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    theme: ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: SpaceColors.background,
      colorScheme: ColorScheme.fromSeed(
        seedColor: SpaceColors.purple, brightness: Brightness.dark,
      ).copyWith(primary: SpaceColors.purple, surface: SpaceColors.card),
      appBarTheme: const AppBarTheme(backgroundColor: SpaceColors.background, centerTitle: false),
      inputDecorationTheme: InputDecorationTheme(
        filled: true, fillColor: SpaceColors.card,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
      ),
      filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(
        minimumSize: const Size(0, 52), foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      )),
      outlinedButtonTheme: OutlinedButtonThemeData(style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 52), foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      )),
    ),
    home: firebaseReady
        ? const _AuthGate()
        : _FirebaseSetupScreen(error: firebaseError),
    ),
  );
}

/// The Firebase user is observed instead of managing a separate login flag.
/// Signing out disposes the local question store and resets global counters.
class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) => StreamBuilder<User?>(
    stream: FirebaseAuth.instance.authStateChanges(),
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return const Scaffold(body: Center(child: Text('Nie udało się odczytać sesji Firebase.')));
      }
      if (snapshot.connectionState == ConnectionState.waiting) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
      final user = snapshot.data;
      if (user == null) return const AuthScreen();
      return _Bootstrap(userEmail: user.email);
    },
  );
}

class _FirebaseSetupScreen extends StatelessWidget {
  final String? error;
  const _FirebaseSetupScreen({this.error});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Konfiguracja Firebase')),
    body: SpaceBody(child: Center(child: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 520), child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Center(child: Icon(Icons.settings_suggest, size: 72, color: SpaceColors.purple)),
          const SizedBox(height: 22),
          const Text('Brakuje połączenia z Firebase', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          const Text('Kod logowania jest już dodany. Aby z niego korzystać, '
            'połącz aplikację z własnym projektem w Firebase Console.',
            style: TextStyle(height: 1.5)),
          const SizedBox(height: 16),
          const SelectableText('1. W Firebase Console włącz Authentication → Email/Password.\n'
            '2. W terminalu projektu uruchom flutterfire configure --platforms=android.\n'
            '3. Wybierz swój projekt i uruchom aplikację ponownie.'),
          const SizedBox(height: 12),
          const Text('Pełna instrukcja: FIREBASE_START_WINDOWS.md',
            style: TextStyle(color: SpaceColors.muted)),
          if (error != null) ...[
            const SizedBox(height: 20),
            const Text('Informacja diagnostyczna:', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            SelectableText(error!, style: const TextStyle(fontSize: 12, color: SpaceColors.muted)),
          ],
        ],
      )),
    ))),
  );
}

class _Bootstrap extends StatefulWidget {
  final String? userEmail;
  const _Bootstrap({this.userEmail});
  @override
  State<_Bootstrap> createState() => _BootstrapState();
}

class _BootstrapState extends State<_Bootstrap> {
  QuestionStore? store;
  ApodService? service;
  http.Client? client;
  bool failed = false;

  @override
  void initState() {
    super.initState();
    _open();
  }

  Future<void> _open() async {
    setState(() => failed = false);
    QuestionStore? opened;
    try {
      opened = await QuestionStore.open();
      final count = await opened.countOwn();
      final dir = await getApplicationSupportDirectory();
      if (!mounted) {
        await opened.close();
        return;
      }
      context.read<AppState>().setOwnQuestionCount(count);
      client = http.Client();
      setState(() {
        store = opened;
        service = ApodService(client: client!, cache: File(p.join(dir.path, 'apod.json')));
      });
    } catch (_) {
      await opened?.close();
      if (mounted) setState(() => failed = true);
    }
  }

  @override
  void dispose() {
    client?.close();
    store?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (store != null) {
      return HomeScreen(
        store: store!,
        apod: service!,
        userEmail: widget.userEmail,
        onSignOut: () async {
          final appState = context.read<AppState>();
          await FirebaseAuth.instance.signOut();
          appState.resetSession();
        },
      );
    }
    return Scaffold(body: Center(child: Padding(
      padding: const EdgeInsets.all(24),
      child: failed
          ? Column(mainAxisSize: MainAxisSize.min, children: [
              const Text('Nie można otworzyć danych aplikacji.'),
              const SizedBox(height: 16),
              FilledButton(onPressed: _open, child: const Text('Spróbuj ponownie')),
            ])
          : const CircularProgressIndicator(),
    )));
  }
}
