import 'package:flutter_test/flutter_test.dart';
import 'package:kosmoquiz/domain/question.dart';
import 'package:kosmoquiz/domain/quiz_session.dart';
import 'package:kosmoquiz/domain/shake_detector.dart';
import 'package:kosmoquiz/data/seed.dart';
void main(){
  Question question()=>Question(text:'Czym jest Słońce?',answers:['Gwiazdą','Planetą','Kometą','Księżycem'],correctIndex:0);
  group('Walidacja',(){
    test('puste pytanie i pusta odpowiedź',(){
      expect(Question.validate(' ',['a','b','c','d'],0),isNotNull);
      expect(Question.validate('Pytanie',['a','b',' ','d'],0),isNotNull);
    });
    test('duplikaty pomijają wielkość liter i białe znaki',(){
      expect(Question.validate('Pytanie',['Mars',' mars ','Wenus','Ziemia'],0),isNotNull);
    });
    test('wymagany poprawny indeks',(){
      expect(Question.validate('Pytanie',['a','b','c','d'],null),isNotNull);
      expect(Question.validate('Pytanie',['a','b','c','d'],4),isNotNull);
      expect(Question.validate('Pytanie',['a','b','c','d'],0),isNull);
    });
    test('limity tekstu',(){
      expect(Question.validate('x'*301,['a','b','c','d'],0),isNotNull);
      expect(Question.validate('Pytanie',['x'*121,'b','c','d'],0),isNotNull);
    });
    test('zestaw startowy ma minimum 10 różnych poprawnych pytań',(){
      expect(seedQuestions.length,greaterThanOrEqualTo(10));
      expect(seedQuestions.map((q)=>q.text).toSet().length,seedQuestions.length);
      for(final q in seedQuestions){expect(Question.validate(q.text,q.answers,q.correctIndex),isNull);}
    });
  });
  group('Runda',(){
    test('nie można przejść przed odpowiedzią',(){
      final s=QuizSession([question(),question()]);expect(s.next(),false);expect(s.index,0);
    });
    test('punkt jest naliczany tylko raz',(){
      final s=QuizSession([question()]);expect(s.answer(0),true);expect(s.answer(0),false);expect(s.score,1);
    });
    test('błędna odpowiedź, reset wyboru i koniec rundy',(){
      final s=QuizSession([question(),question()]);
      s.answer(2);expect(s.score,0);s.next();expect(s.selectedIndex,isNull);expect(s.index,1);
      s.answer(0);s.next();expect(s.finished,true);expect(s.score,1);
      expect(s.next(),false);expect(s.answer(0),false);
    });
    test('nieprawidłowy indeks nie zmienia wyniku',(){
      final s=QuizSession([question()]);expect(s.answer(9),false);expect(s.answered,false);
    });
  });
  group('Potrząśnięcie',(){
    final now=DateTime(2026,1,1);
    test('zablokowane przed odpowiedzią',(){
      expect(ShakeDetector().sample(40,0,0,now),false);
    });
    test('spoczynek nie wywołuje przejścia',(){
      final d=ShakeDetector()..arm(now);
      expect(d.sample(0,0,9.8,now.add(const Duration(seconds:1))),false);
    });
    test('jedno przejście po spoczynku i mocnym ruchu',(){
      final d=ShakeDetector()..arm(now);
      d.sample(0,0,9.8,now.add(const Duration(milliseconds:100)));
      expect(d.sample(40,0,0,now.add(const Duration(milliseconds:200))),false);
      expect(d.sample(40,0,0,now.add(const Duration(milliseconds:700))),true);
      expect(d.sample(40,0,0,now.add(const Duration(seconds:2))),false);
    });
    test('po ponownym uzbrojeniu musi być nowy spokojny odczyt',(){
      final d=ShakeDetector()..arm(now);
      expect(d.sample(40,0,0,now.add(const Duration(seconds:1))),false);
      d.sample(0,0,9.8,now.add(const Duration(seconds:2)));
      expect(d.sample(40,0,0,now.add(const Duration(seconds:3))),true);
      d.arm(now.add(const Duration(seconds:4)));
      expect(d.sample(40,0,0,now.add(const Duration(seconds:5))),false);
    });
    test('wartości nieliczbowe są odrzucane',(){
      final d=ShakeDetector()..arm(now);expect(d.sample(double.nan,0,0,now),false);
    });
  });
}
