import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:kosmoquiz/data/question_store.dart';
import 'package:kosmoquiz/domain/question.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
void main(){
  sqfliteFfiInit();
  test('pełny CRUD i trwałość po ponownym otwarciu',()async{
    final dir=await Directory.systemTemp.createTemp('kosmo-db-');
    final path='${dir.path}/test.db';
    var store=await QuestionStore.open(factory:databaseFactoryFfi,path:path);
    try{
      expect(await store.countOwn(),0);
      final id=await store.save(Question(text:'Test kosmosu?',answers:['a','b','c','d'],correctIndex:2));
      expect(await store.countOwn(),1);
      expect((await store.listOwn()).single.correctIndex,2);
      await store.save(Question(id:id,text:'Zmienione pytanie?',answers:['e','f','g','h'],correctIndex:0));
      await store.close();store=await QuestionStore.open(factory:databaseFactoryFfi,path:path);
      expect((await store.listOwn()).single.text,'Zmienione pytanie?');
      await store.delete(id);expect(await store.countOwn(),0);
      final round=await store.round();expect(round.length,10);
      expect(round.map((q)=>q.id).toSet().length,10);
      await expectLater(store.delete(round.first.id!),throwsStateError);
    }finally{await store.close();await dir.delete(recursive:true);}
  });
  test('stronicowanie nie powtarza rekordów',()async{
    final store=await QuestionStore.open(factory:databaseFactoryFfi,path:inMemoryDatabasePath);
    try{
      for(var i=0;i<25;i++){await store.save(Question(text:'Pytanie $i?',answers:['a','b','c','d'],correctIndex:0));}
      final first=await store.listOwn();final next=await store.listOwn(offset:20);
      expect(first.length,20);expect(next.length,5);
      expect({...first.map((q)=>q.id),...next.map((q)=>q.id)}.length,25);
    }finally{await store.close();}
  });
}
