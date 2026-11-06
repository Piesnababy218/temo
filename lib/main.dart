import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'data/question_store.dart';
import 'services/apod_service.dart';
import 'ui/home.dart';
import 'ui/shared.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  PaintingBinding.instance.imageCache.maximumSize = 12;
  PaintingBinding.instance.imageCache.maximumSizeBytes = 24*1024*1024;
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const KosmoApp());
}

class KosmoApp extends StatelessWidget {
  const KosmoApp({super.key});
  @override Widget build(BuildContext context) => MaterialApp(
    title:'KosmoQuiz', debugShowCheckedModeBanner:false,
    locale:const Locale('pl'),
    supportedLocales:const [Locale('pl'), Locale('en')],
    localizationsDelegates:GlobalMaterialLocalizations.delegates,
    theme:ThemeData(
      useMaterial3:true, brightness:Brightness.dark,
      scaffoldBackgroundColor:SpaceColors.background,
      colorScheme:ColorScheme.fromSeed(seedColor:SpaceColors.purple,brightness:Brightness.dark)
        .copyWith(primary:SpaceColors.purple,surface:SpaceColors.card),
      appBarTheme:const AppBarTheme(backgroundColor:SpaceColors.background,centerTitle:false),
      inputDecorationTheme:InputDecorationTheme(filled:true,fillColor:SpaceColors.card,
        border:OutlineInputBorder(borderRadius:BorderRadius.circular(16),borderSide:BorderSide.none)),
      filledButtonTheme:FilledButtonThemeData(style:FilledButton.styleFrom(
        minimumSize:const Size(0,52),foregroundColor:Colors.white,
        shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(16)))),
      outlinedButtonTheme:OutlinedButtonThemeData(style:OutlinedButton.styleFrom(
        minimumSize:const Size(0,52),foregroundColor:Colors.white,
        shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(16)))),
    ),home:const _Bootstrap(),
  );
}
class _Bootstrap extends StatefulWidget {
  const _Bootstrap();
  @override State<_Bootstrap> createState()=>_BootstrapState();
}
class _BootstrapState extends State<_Bootstrap> {
  QuestionStore? store;
  ApodService? service;
  http.Client? client;
  bool failed=false;
  @override void initState(){super.initState();_open();}
  Future<void> _open() async {
    setState(()=>failed=false);
    QuestionStore? opened;
    try {
      opened=await QuestionStore.open();
      final dir=await getApplicationSupportDirectory();
      if(!mounted){await opened.close();return;}
      client=http.Client();
      setState((){store=opened;service=ApodService(client:client!,cache:File(p.join(dir.path,'apod.json')));});
    } catch (_) {
      await opened?.close();
      if(mounted)setState(()=>failed=true);
    }
  }
  @override void dispose(){client?.close();store?.close();super.dispose();}
  @override Widget build(BuildContext context){
    if(store!=null)return HomeScreen(store:store!,apod:service!);
    return Scaffold(body:Center(child:Padding(padding:const EdgeInsets.all(24),child:failed
      ? Column(mainAxisSize:MainAxisSize.min,children:[const Text('Nie można otworzyć danych aplikacji.'),
        const SizedBox(height:16),FilledButton(onPressed:_open,child:const Text('Spróbuj ponownie'))])
      :const CircularProgressIndicator())));
  }
}
