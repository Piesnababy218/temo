import 'package:flutter/material.dart';
import '../data/question_store.dart';
import '../services/apod_service.dart';
import 'shared.dart';
import 'quiz.dart';
import 'questions.dart';
import 'curiosity.dart';

class HomeScreen extends StatelessWidget {
  final QuestionStore store;final ApodService apod;
  const HomeScreen({super.key,required this.store,required this.apod});
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:const Text('KosmoQuiz',style:TextStyle(fontWeight:FontWeight.bold))),
    body:SpaceBody(child:ListView(padding:const EdgeInsets.all(24),children:[
      const SizedBox(height:24),const Center(child:Planet(size:190)),
      const SizedBox(height:22),const Text('Twoja kosmiczna\nmisja zaczyna się tutaj.',textAlign:TextAlign.center,
        style:TextStyle(fontSize:29,fontWeight:FontWeight.w800,height:1.2)),
      const SizedBox(height:16),const Text('10 pytań • 4 odpowiedzi • cały kosmos',textAlign:TextAlign.center,
        style:TextStyle(color:SpaceColors.muted)),const SizedBox(height:36),
      FilledButton.icon(onPressed:()=>Navigator.push(context,MaterialPageRoute<void>(builder:(_)=>QuizScreen(store:store))),
        icon:const Icon(Icons.rocket_launch_outlined),label:const Text('Rozpocznij quiz')),
      const SizedBox(height:12),OutlinedButton.icon(onPressed:()=>Navigator.push(context,MaterialPageRoute<void>(builder:(_)=>QuestionsScreen(store:store))),
        icon:const Icon(Icons.edit_note),label:const Text('Moje pytania')),
      const SizedBox(height:12),OutlinedButton.icon(onPressed:()=>Navigator.push(context,MaterialPageRoute<void>(builder:(_)=>CuriosityScreen(service:apod))),
        icon:const Icon(Icons.auto_awesome_outlined),label:const Text('Kosmiczna ciekawostka')),
      const SizedBox(height:28),Container(padding:const EdgeInsets.all(16),decoration:BoxDecoration(color:SpaceColors.card,borderRadius:BorderRadius.circular(16)),
        child:const Row(crossAxisAlignment:CrossAxisAlignment.start,children:[Icon(Icons.vibration,color:SpaceColors.muted),SizedBox(width:12),
          Expanded(child:Text('Wybierz odpowiedź dotykiem. Potrząśnij telefonem, żeby przejść dalej.',style:TextStyle(color:SpaceColors.muted,height:1.5)))])),
    ])),
  );
}
