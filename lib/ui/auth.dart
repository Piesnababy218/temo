import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'shared.dart';

/// Email/password account screen: Firebase Authentication owns all passwords.
/// No passwords are saved in SQLite or application preferences.
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _register = false;
  bool _busy = false;
  bool _showPassword = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  String _errorText(FirebaseAuthException e) {
    switch (e.code) {
      case 'email-already-in-use':
        return 'Takie konto już istnieje. Zaloguj się.';
      case 'invalid-email':
        return 'Nieprawidłowy adres e-mail.';
      case 'weak-password':
        return 'Hasło jest zbyt słabe. Użyj co najmniej 6 znaków.';
      case 'wrong-password':
      case 'invalid-credential':
      case 'user-not-found':
        return 'Nieprawidłowy e-mail lub hasło.';
      case 'too-many-requests':
        return 'Zbyt wiele prób. Spróbuj ponownie później.';
      case 'network-request-failed':
        return 'Brak internetu. Połącz się z siecią i spróbuj ponownie.';
      case 'operation-not-allowed':
        return 'Włącz metodę Email/Password w Firebase Console → Authentication.';
      default:
        return 'Nie udało się zalogować (${e.code}). Spróbuj ponownie.';
    }
  }

  Future<void> _submit() async {
    if (_busy || !_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _busy = true);
    try {
      final email = _email.text.trim();
      final password = _password.text;
      if (_register) {
        await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: email, password: password,
        );
      } else {
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: email, password: password,
        );
      }
      // AuthGate reacts to authStateChanges and opens the quiz automatically.
    } on FirebaseAuthException catch (e) {
      if (mounted) showError(context, _errorText(e));
    } catch (_) {
      if (mounted) showError(context, 'Nie udało się połączyć z Firebase.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('KosmoQuiz – konto')),
    body: SpaceBody(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Center(child: Planet(size:130)),
                  const SizedBox(height:18),
                  Text(_register ? 'Utwórz konto' : 'Witaj w KosmoQuiz',
                    style: const TextStyle(fontSize:29,fontWeight:FontWeight.w800),
                    textAlign: TextAlign.center),
                  const SizedBox(height:8),
                  const Text('Logowanie przez Firebase Authentication',
                    style:TextStyle(color:SpaceColors.muted),textAlign:TextAlign.center),
                  const SizedBox(height:26),
                  TextFormField(
                    controller:_email,
                    enabled:!_busy,
                    keyboardType:TextInputType.emailAddress,
                    textInputAction:TextInputAction.next,
                    autocorrect:false,
                    decoration:const InputDecoration(labelText:'E-mail',prefixIcon:Icon(Icons.email_outlined)),
                    validator:(v) {
                      final email = (v??'').trim();
                      if(email.isEmpty || !email.contains('@') || !email.split('@').last.contains('.')) {
                        return 'Wpisz poprawny adres e-mail.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height:14),
                  TextFormField(
                    controller:_password,
                    enabled:!_busy,
                    obscureText:!_showPassword,
                    textInputAction:TextInputAction.done,
                    onFieldSubmitted:(_)=>_submit(),
                    decoration:InputDecoration(labelText:'Hasło',prefixIcon:const Icon(Icons.lock_outline),
                      suffixIcon:IconButton(
                        tooltip:_showPassword?'Ukryj hasło':'Pokaż hasło',
                        onPressed:()=>setState(()=>_showPassword=!_showPassword),
                        icon:Icon(_showPassword?Icons.visibility_off:Icons.visibility),
                      )),
                    validator:(v) => (v??'').length<6 ? 'Hasło musi mieć co najmniej 6 znaków.' : null,
                  ),
                  const SizedBox(height:24),
                  FilledButton(
                    onPressed:_busy?null:_submit,
                    child:_busy
                      ? const SizedBox(width:22,height:22,child:CircularProgressIndicator(strokeWidth:2))
                      : Text(_register?'Zarejestruj się':'Zaloguj się'),
                  ),
                  const SizedBox(height:12),
                  TextButton(
                    onPressed:_busy?null:()=>setState((){
                      _register=!_register;
                      _formKey.currentState?.reset();
                      _password.clear();
                    }),
                    child:Text(_register?'Masz konto? Zaloguj się':'Nie masz konta? Zarejestruj się'),
                  ),
                  const SizedBox(height:10),
                  const Text('Konto wymaga internetu przy rejestracji i pierwszym logowaniu. '
                    'Pytania są zapisywane lokalnie w SQLite.',
                    style:TextStyle(fontSize:12,color:SpaceColors.muted),textAlign:TextAlign.center),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
