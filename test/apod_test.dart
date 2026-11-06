import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kosmoquiz/services/apod_service.dart';
void main(){
  final json={'title':'Saturn &amp; pierścienie','explanation':'<b>Opis</b> zdjęcia',
    'date':'2026-01-01','media_type':'image','hdurl':'https://example.org/photo.jpg',
    'permalink':'https://science.nasa.gov/example','credit':'<a>NASA</a>'};
  test('usuwa HTML i rozpoznaje obraz',(){
    final a=Apod.fromJson(json);expect(a.title,'Saturn & pierścienie');expect(a.explanation,'Opis zdjęcia');expect(a.image,isNotNull);
    expect(Apod.fromJson(a.toJson()).title,a.title);
  });
  test('wideo nie jest renderowane jako obraz',(){
    final a=Apod.fromJson({...json,'media_type':'video'});expect(a.image,isNull);
  });
  test('niepoprawne URL i niepełne dane są odrzucane',(){
    expect(safeUrl('javascript:alert(1)'),isNull);expect(()=>Apod.fromJson({}),throwsFormatException);
  });
  test('sukces zapisuje cache, awaria odczytuje kopię',()async{
    final dir=await Directory.systemTemp.createTemp('kosmo-apod-');
    final cache=File('${dir.path}/apod.json');
    final online=MockClient((_)async=>http.Response(jsonEncode([json]),200,headers:{'content-type':'application/json; charset=utf-8'}));
    final offline=MockClient((_)async=>http.Response('error',503));
    try{
      final a=await ApodService(client:online,cache:cache).load();expect(a.offline,false);
      final b=await ApodService(client:offline,cache:cache).load();expect(b.offline,true);expect(b.apod.title,a.apod.title);
    }finally{online.close();offline.close();await dir.delete(recursive:true);}
  });
  test('awaria bez cache zwraca kontrolowany błąd',()async{
    final dir=await Directory.systemTemp.createTemp('kosmo-empty-');
    final client=MockClient((_)async=>http.Response('error',429));
    try{await expectLater(ApodService(client:client,cache:File('${dir.path}/missing.json')).load(),throwsA(isA<HttpException>()));}
    finally{client.close();await dir.delete(recursive:true);}
  });
}
