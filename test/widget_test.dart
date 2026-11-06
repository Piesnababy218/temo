import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:http/http.dart' as http;
import 'package:kosmoquiz/data/question_store.dart';
import 'package:kosmoquiz/domain/question.dart';
import 'package:kosmoquiz/services/apod_service.dart';
import 'package:kosmoquiz/ui/home.dart';

// SQLite IO is tested separately in database_test.dart. Widget tests use
// a deterministic repository so external IO cannot deadlock the fake clock.
class _WidgetStore implements QuestionStore {
  final List<Question> rows = [];
  @override Future<int> countOwn() async => rows.length;
  @override Future<List<Question>> listOwn({int offset=0,int limit=20}) async => rows.skip(offset).take(limit).toList();
  @override Future<int> save(Question q) async {
    rows.add(Question(id:rows.length+1,text:q.text,answers:q.answers,correctIndex:q.correctIndex));
    return rows.last.id!;
  }
  @override dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
void main(){
  testWidgets('menu, pusta lista i zapis własnego pytania',(tester)async{
    final store=_WidgetStore();
    final client=MockClient((_)async=>http.Response('',503));
    addTearDown(client.close);
    await tester.pumpWidget(MaterialApp(theme:ThemeData.dark(),home:HomeScreen(store:store,
      apod:ApodService(client:client,cache:File('unused-widget-cache.json')))));
    expect(find.text('KosmoQuiz'),findsOneWidget);
    await tester.ensureVisible(find.text('Moje pytania'));
    await tester.tap(find.text('Moje pytania'));await tester.pumpAndSettle();
    expect(find.textContaining('Jeszcze tu pusto'),findsOneWidget);
    await tester.tap(find.text('Dodaj pytanie'));await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0),'Czym jest Mars?');
    for(var i=0;i<4;i++){
      final label = 'Odpowiedź ${String.fromCharCode(65+i)}';
      final field=find.byWidgetPredicate((w) => w is TextField && w.decoration?.labelText == label);
      await tester.scrollUntilVisible(field, 180, scrollable: find.byType(Scrollable).first);
      await tester.enterText(field,['Planetą','Gwiazdą','Kometą','Galaktyką'][i]);
    }
    tester.testTextInput.hide();
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.byType(ChoiceChip).first, 180, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.byType(ChoiceChip).first);
    await tester.scrollUntilVisible(find.text('Zapisz pytanie'), 180, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('Zapisz pytanie'));await tester.pumpAndSettle();
    expect(find.text('Czym jest Mars?'),findsOneWidget);
    expect(await store.countOwn(),1);
    expect(tester.takeException(),isNull);
  }, timeout: const Timeout(Duration(minutes: 2)));
}
