import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../data/question_store.dart';
import '../domain/quiz_session.dart';
import '../domain/shake_detector.dart';
import 'shared.dart';

class QuizScreen extends StatefulWidget {
  final QuestionStore store;
  const QuizScreen({super.key,required this.store});
  @override State<QuizScreen> createState()=>_QuizScreenState();
}
class _QuizScreenState extends State<QuizScreen> with WidgetsBindingObserver {
  QuizSession? session;
  StreamSubscription<AccelerometerEvent>? subscription;
  final detector=ShakeDetector();
  bool sensorMissing=false, failed=false, leaving=false, active=true;
  @override void initState(){super.initState();WidgetsBinding.instance.addObserver(this);_load();}
  Future<void> _load() async {
    await _stopSensor();
    if(!mounted)return;
    setState((){session=null;failed=false;sensorMissing=false;});
    try {
      final questions=await widget.store.round();
      if(!mounted)return;
      setState(()=>session=QuizSession(questions));
      _startSensor();
    }catch(_){if(mounted)setState(()=>failed=true);}
  }
  void _startSensor(){
    if(!mounted || !active || leaving || subscription!=null || session==null || session!.finished)return;
    try {
      subscription=accelerometerEventStream(samplingPeriod:SensorInterval.gameInterval).listen((event){
        final s=session;
        if(!mounted || !active || leaving || s==null || !s.answered || s.finished)return;
        if(detector.sample(event.x,event.y,event.z,DateTime.now()))_next();
      },onError:(Object error){
        _stopSensor();
        if(mounted)setState(()=>sensorMissing=true);
      },cancelOnError:true);
    }catch(_){if(mounted)setState(()=>sensorMissing=true);}
  }
  Future<void> _stopSensor() async {
    detector.disarm();
    final old=subscription;subscription=null;
    await old?.cancel();
  }
  @override void didChangeAppLifecycleState(AppLifecycleState state){
    active=state==AppLifecycleState.resumed;
    if(!active){_stopSensor();}else{
      if(session?.answered==true)detector.arm(DateTime.now());
      _startSensor();
    }
  }
  void _answer(int index){
    final s=session;
    if(s==null || !s.answer(index))return;
    HapticFeedback.selectionClick();
    detector.arm(DateTime.now());
    setState((){});
  }
  void _next(){
    final s=session;
    if(s==null || leaving || !active || !s.next())return;
    detector.disarm();
    HapticFeedback.lightImpact();
    if(s.finished){
      _stopSensor();
      context.read<AppState>().recordQuizResult(s.score);
    }
    setState((){});
  }
  Future<void> _exit() async {
    if(leaving)return;
    final navigator=Navigator.of(context);
    if(session==null || session!.finished){navigator.pop();return;}
    leaving=true;await _stopSensor();
    if(!mounted)return;
    final exit=await confirm(context,title:'Zakończyć rundę?',body:'Postęp tej rundy nie zostanie zapisany.',action:'Zakończ');
    if(!mounted)return;
    leaving=false;
    if(exit){navigator.pop();}else{
      if(session?.answered==true)detector.arm(DateTime.now());
      _startSensor();
    }
  }
  @override void dispose(){WidgetsBinding.instance.removeObserver(this);subscription?.cancel();super.dispose();}
  @override Widget build(BuildContext context){
    final s=session;
    return PopScope<void>(canPop:s==null || s.finished,
      onPopInvokedWithResult:(didPop,result){if(!didPop)_exit();},
      child:Scaffold(appBar:AppBar(leading:IconButton(onPressed:_exit,tooltip:'Wróć',icon:const Icon(Icons.arrow_back)),
        title:Text(s?.finished==true?'Wynik misji':'Quiz')),
        body:SpaceBody(child:failed?Center(child:Padding(padding:const EdgeInsets.all(24),child:Column(mainAxisSize:MainAxisSize.min,children:[
          const Text('Nie udało się załadować pytań.'),const SizedBox(height:16),FilledButton(onPressed:_load,child:const Text('Spróbuj ponownie')),
        ]))):s==null?const Center(child:CircularProgressIndicator()):s.finished?_result(s):_question(s)),
      ));
  }
  Widget _question(QuizSession s)=>ListView(padding:const EdgeInsets.all(24),children:[
    Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[Text('PYTANIE ${s.index+1} / ${s.questions.length}',style:const TextStyle(color:Color(0xFFC7BCFF),fontWeight:FontWeight.bold)),
      Text('${s.score} pkt',style:const TextStyle(color:SpaceColors.green,fontWeight:FontWeight.bold))]),
    const SizedBox(height:14),ClipRRect(borderRadius:BorderRadius.circular(4),child:LinearProgressIndicator(value:(s.index+1)/s.questions.length,minHeight:5)),
    const SizedBox(height:28),Text(s.current.text,style:const TextStyle(fontSize:25,fontWeight:FontWeight.w700,height:1.3)),
    const SizedBox(height:24),
    for(var i=0;i<4;i++)Padding(padding:const EdgeInsets.only(bottom:12),child:_answerTile(s,i)),
    const SizedBox(height:12),
    if(!s.answered)const Text('Dotknij odpowiedzi, aby ją zatwierdzić.',style:TextStyle(color:SpaceColors.muted))
    else ...[
      Semantics(liveRegion:true,child:Text(s.correct?'Dobra odpowiedź! +1 pkt':'Tym razem nie. Poprawna odpowiedź jest zaznaczona.',
        style:TextStyle(color:s.correct?SpaceColors.green:const Color(0xFFFFB5BE),fontWeight:FontWeight.bold,fontSize:16))),
      const SizedBox(height:16),Row(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Icon(sensorMissing?Icons.touch_app_outlined:Icons.vibration,color:SpaceColors.muted),const SizedBox(width:10),
        Expanded(child:Text(sensorMissing?'Czujnik jest niedostępny. Użyj przycisku poniżej.':'Potrząśnij telefonem, aby przejść dalej.',style:const TextStyle(color:SpaceColors.muted,height:1.5)))]),
      const SizedBox(height:20),FilledButton(onPressed:_next,child:Text(s.index==s.questions.length-1?'Zobacz wynik':'Dalej')),
    ],const SizedBox(height:12),
  ]);
  Widget _answerTile(QuizSession s,int i){
    final correct=s.answered && i==s.current.correctIndex;
    final wrong=s.answered && i==s.selectedIndex && !correct;
    final color=correct?const Color(0xFF205244):wrong?const Color(0xFF572C3C):SpaceColors.card;
    return Semantics(button:true,selected:s.selectedIndex==i,child:Material(color:color,borderRadius:BorderRadius.circular(16),
      child:InkWell(borderRadius:BorderRadius.circular(16),onTap:s.answered?null:()=>_answer(i),child:Padding(padding:const EdgeInsets.all(18),
        child:Row(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(String.fromCharCode(65+i),style:const TextStyle(fontWeight:FontWeight.bold,color:SpaceColors.muted)),
          const SizedBox(width:14),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(s.current.answers[i],style:const TextStyle(fontSize:17)),
            if(correct || wrong)Text(correct?'Poprawna':'Błędna',style:TextStyle(color:correct?SpaceColors.green:const Color(0xFFFFB5BE),fontSize:12))])),
          if(correct || wrong)Icon(correct?Icons.check_circle:Icons.cancel,color:correct?SpaceColors.green:const Color(0xFFFFB5BE)),
        ])))));
  }
  Widget _result(QuizSession s)=>ListView(padding:const EdgeInsets.all(24),children:[
    const Center(child:Planet(size:160)),const SizedBox(height:20),
    Text('${s.score} / ${s.questions.length}',textAlign:TextAlign.center,style:const TextStyle(fontSize:56,fontWeight:FontWeight.w800)),
    const SizedBox(height:8),Text(s.score>=7?'Świetna robota!':'Każda misja czegoś uczy.',textAlign:TextAlign.center,style:const TextStyle(fontSize:21,color:SpaceColors.green,fontWeight:FontWeight.bold)),
    const SizedBox(height:28),Card(child:Padding(padding:const EdgeInsets.all(24),child:Column(children:[
      Text('Poprawne odpowiedzi: ${s.score}'),const SizedBox(height:8),Text('Błędne odpowiedzi: ${s.questions.length-s.score}',style:const TextStyle(color:SpaceColors.muted)),
    ]))),const SizedBox(height:28),FilledButton(onPressed:_load,child:const Text('Zagraj ponownie')),
    const SizedBox(height:12),OutlinedButton(onPressed:()=>Navigator.pop(context),child:const Text('Wróć do menu')),
  ]);
}
