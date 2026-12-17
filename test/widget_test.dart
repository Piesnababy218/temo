import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:http/http.dart' as http;
import 'package:kosmoquiz/data/question_store.dart';
import 'package:kosmoquiz/services/apod_service.dart';
import 'package:kosmoquiz/ui/home.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:provider/provider.dart';
import 'package:kosmoquiz/state/app_state.dart';
void main(){
  sqfliteFfiInit();
  testWidgets('menu, pusta lista i zapis własnego pytania',(tester)async{
    final store=await QuestionStore.open(factory:databaseFactoryFfi,path:inMemoryDatabasePath);
    final client=MockClient((_)async=>http.Response('',503));
    final dir=await Directory.systemTemp.createTemp('kosmo-widget-');
    try{
      await tester.pumpWidget(ChangeNotifierProvider(
        create: (_) => AppState(),
        child: MaterialApp(theme:ThemeData.dark(),home:HomeScreen(store:store,
          apod:ApodService(client:client,cache:File('${dir.path}/apod.json')))),
      ));
      expect(find.text('KosmoQuiz'),findsOneWidget);
      await tester.ensureVisible(find.text('Moje pytania'));
      await tester.tap(find.text('Moje pytania'));await tester.pumpAndSettle();
      expect(find.textContaining('Jeszcze tu pusto'),findsOneWidget);
      await tester.tap(find.text('Dodaj pytanie'));await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).at(0),'Czym jest Mars?');
      for(var i=0;i<4;i++){
        final field=find.byType(TextFormField).at(i+1);
        await tester.ensureVisible(field);
        await tester.enterText(field,['Planetą','Gwiazdą','Kometą','Galaktyką'][i]);
      }
      await tester.ensureVisible(find.byType(ChoiceChip).first);
      await tester.tap(find.byType(ChoiceChip).first);
      await tester.ensureVisible(find.text('Zapisz pytanie'));
      await tester.tap(find.text('Zapisz pytanie'));await tester.pumpAndSettle();
      expect(find.text('Czym jest Mars?'),findsOneWidget);
      expect(await store.countOwn(),1);
      expect(tester.takeException(),isNull);
    }finally{
      await tester.pumpWidget(const SizedBox.shrink());
      client.close();await store.close();await dir.delete(recursive:true);
    }
  });
}
