import '../domain/question.dart';

final seedQuestions = <Question>[
  _q('Która planeta jest największa w Układzie Słonecznym?', ['Ziemia','Jowisz','Mars','Wenus'],1),
  _q('Czym jest Słońce?', ['Planetą','Gwiazdą','Księżycem','Kometą'],1),
  _q('Ile naturalnych księżyców ma Ziemia?', ['Zero','Jeden','Dwa','Trzy'],1),
  _q('Która planeta jest nazywana Czerwoną Planetą?', ['Mars','Merkury','Neptun','Saturn'],0),
  _q('Która planeta znajduje się najbliżej Słońca?', ['Wenus','Ziemia','Merkury','Mars'],2),
  _q('Jak nazywa się nasza galaktyka?', ['Andromeda','Droga Mleczna','Wielki Obłok Magellana','Galaktyka Trójkąta'],1),
  _q('Kto jako pierwszy człowiek stanął na Księżycu?', ['Jurij Gagarin','Neil Armstrong','Alan Shepard','John Glenn'],1),
  _q('W którym roku ludzie po raz pierwszy stanęli na Księżycu?', ['1957','1961','1969','1972'],2),
  _q('Co mierzymy w latach świetlnych?', ['Czas','Temperaturę','Odległość','Masę'],2),
  _q('Która planeta słynie z rozległego układu pierścieni?', ['Merkury','Wenus','Mars','Saturn'],3),
  _q('Która planeta jest najgorętsza w Układzie Słonecznym?', ['Merkury','Wenus','Mars','Jowisz'],1),
  _q('Jak nazywał się pierwszy sztuczny satelita Ziemi?', ['Apollo 11','Sputnik 1','Voyager 1','Hubble'],1),
  _q('Która planeta leży najdalej od Słońca spośród ośmiu planet?', ['Uran','Saturn','Neptun','Jowisz'],2),
  _q('Co znajduje się w centrum Układu Słonecznego?', ['Ziemia','Słońce','Jowisz','Gwiazda Polarna'],1),
  _q('Co oznacza skrót ISS?', ['Międzynarodowa Stacja Kosmiczna','Międzyplanetarny Statek Słoneczny','Instytut Sygnałów Satelitarnych','System Satelitów Słońca'],0),
  _q('Kto był pierwszym człowiekiem w kosmosie?', ['Neil Armstrong','Jurij Gagarin','Buzz Aldrin','Mirosław Hermaszewski'],1),
  _q('Gdzie znajduje się główny pas planetoid?', ['Między Ziemią a Marsem','Między Marsem a Jowiszem','Między Wenus a Ziemią','Za Neptunem'],1),
  _q('Jak klasyfikowany jest Pluton?', ['Gwiazda','Planeta karłowata','Kometa','Księżyc Neptuna'],1),
  _q('Dlaczego widzimy Księżyc?', ['Odbija światło Słońca','Wytwarza światło jak gwiazda','Jest oświetlany tylko przez miasta','Jest przezroczysty'],0),
  _q('Który obiekt nie pozwala światłu uciec zza horyzontu zdarzeń?', ['Kometa','Czarna dziura','Planeta karłowata','Mgławica'],1),
  _q('Ile planet liczy Układ Słoneczny?', ['Siedem','Osiem','Dziewięć','Dziesięć'],1),
  _q('Co jest głównym źródłem energii Słońca?', ['Spalanie węgla','Synteza jądrowa','Tarcie','Reakcje chemiczne tlenu'],1),
  _q('Czym jest supernowa?', ['Eksplozją gwiazdy','Nową planetą','Rodzajem księżyca','Małą kometą'],0),
  _q('Która misja jako pierwsza dostarczyła ludzi na Księżyc?', ['Apollo 8','Apollo 11','Apollo 13','Gemini 4'],1),
];
Question _q(String t, List<String> a, int c) => Question(text:t, answers:a, correctIndex:c, builtIn:true);
