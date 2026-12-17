import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../data/question_store.dart';
import '../domain/question.dart';
import 'shared.dart';

class QuestionsScreen extends StatefulWidget {
  final QuestionStore store;
  const QuestionsScreen({super.key,required this.store});
  @override State<QuestionsScreen> createState()=>_QuestionsScreenState();
}
class _QuestionsScreenState extends State<QuestionsScreen> {
  final List<Question> items=[];
  bool loading=false,failed=false;
  int total=0;
  @override void initState(){super.initState();_load(reset:true);}
  Future<void> _load({bool reset=false}) async {
    if(loading)return;
    setState((){loading=true;failed=false;if(reset)items.clear();});
    try{
      final count=await widget.store.countOwn();
      final rows=await widget.store.listOwn(offset:items.length);
      if(mounted){
        context.read<AppState>().setOwnQuestionCount(count);
        setState((){total=count;items.addAll(rows);loading=false;});
      }
    }catch(_){if(mounted)setState((){loading=false;failed=true;});}
  }
  Future<void> _edit([Question? q]) async {
    final changed=await Navigator.push<bool>(context,MaterialPageRoute(builder:(_)=>QuestionForm(store:widget.store,question:q)));
    if(changed==true && mounted)_load(reset:true);
  }
  Future<void> _delete(Question q) async {
    if(loading)return;
    if(!await confirm(context,title:'Usunąć pytanie?',body:'Pytanie zniknie z twojej bazy. Tej operacji nie można cofnąć.',action:'Usuń pytanie'))return;
    if(!mounted)return;
    setState(()=>loading=true);
    try{
      await widget.store.delete(q.id!);
      if(!mounted)return;
      setState(()=>loading=false);
      await _load(reset:true);
    }catch(_){if(mounted){setState(()=>loading=false);showError(context,'Nie udało się usunąć pytania.');}}
  }
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:const Text('Moje pytania')),
    floatingActionButton:FloatingActionButton.extended(onPressed:loading?null:()=>_edit(),icon:const Icon(Icons.add),label:const Text('Dodaj pytanie')),
    body:SpaceBody(child:ListView.builder(padding:const EdgeInsets.fromLTRB(24,8,24,110),itemCount:items.length+2,itemBuilder:(context,index){
      if(index==0)return Padding(padding:const EdgeInsets.only(bottom:20),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text('Twoja baza: $total pytań',style:const TextStyle(color:SpaceColors.muted)),
        const SizedBox(height:8),const Text('Własne pytania dołączają do puli quizu.',style:TextStyle(color:SpaceColors.muted)),
        if(items.isEmpty && !loading && !failed)const Padding(padding:EdgeInsets.symmetric(vertical:50),child:Text('Jeszcze tu pusto.\nDodaj swoje pierwsze kosmiczne pytanie.',style:TextStyle(fontSize:22))),
      ]));
      if(index==items.length+1){
        if(loading)return const Center(child:CircularProgressIndicator());
        if(failed)return Column(children:[const Text('Nie udało się odczytać pytań.'),TextButton(onPressed:()=>_load(),child:const Text('Spróbuj ponownie'))]);
        if(items.length<total)return OutlinedButton(onPressed:()=>_load(),child:const Text('Wczytaj kolejne'));
        return const SizedBox.shrink();
      }
      final q=items[index-1];
      return Card(margin:const EdgeInsets.only(bottom:14),child:Padding(padding:const EdgeInsets.all(18),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text(q.text,style:const TextStyle(fontSize:18,fontWeight:FontWeight.w600)),const SizedBox(height:10),
        Text('Poprawna: ${q.answers[q.correctIndex]}',style:const TextStyle(color:SpaceColors.muted)),
        const SizedBox(height:8),Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[
          TextButton.icon(onPressed:loading?null:()=>_edit(q),icon:const Icon(Icons.edit_outlined),label:const Text('Edytuj')),
          TextButton.icon(onPressed:loading?null:()=>_delete(q),icon:const Icon(Icons.delete_outline),label:const Text('Usuń'),style:TextButton.styleFrom(foregroundColor:const Color(0xFFFFB5BE))),
        ]),
      ])));
    })),
  );
}
class QuestionForm extends StatefulWidget {
  final QuestionStore store;final Question? question;
  const QuestionForm({super.key,required this.store,this.question});
  @override State<QuestionForm> createState()=>_QuestionFormState();
}
class _QuestionFormState extends State<QuestionForm> {
  final form=GlobalKey<FormState>();
  late final TextEditingController text;
  late final List<TextEditingController> answers;
  int? correct;
  bool saving=false,dirty=false;
  @override void initState(){super.initState();final q=widget.question;
    text=TextEditingController(text:q?.text??'');
    answers=List.generate(4,(i)=>TextEditingController(text:q?.answers[i]??''));
    correct=q?.correctIndex;
  }
  @override void dispose(){text.dispose();for(final a in answers){a.dispose();}super.dispose();}
  Future<void> _save() async {
    if(saving || !form.currentState!.validate())return;
    final values=answers.map((a)=>a.text).toList();
    final error=Question.validate(text.text,values,correct);
    if(error!=null){showError(context,error);return;}
    setState(()=>saving=true);
    try{
      await widget.store.save(Question(id:widget.question?.id,text:text.text,answers:values,correctIndex:correct!));
      if(mounted){setState((){dirty=false;saving=false;});Navigator.pop(context,true);}
    }catch(_){if(mounted){setState(()=>saving=false);showError(context,'Nie udało się zapisać pytania. Spróbuj ponownie.');}}
  }
  Future<void> _back() async {
    if(saving)return;
    if(dirty && !await confirm(context,title:'Odrzucić zmiany?',body:'Niezapisane zmiany zostaną utracone.',action:'Odrzuć'))return;
    if(mounted){setState(()=>dirty=false);Navigator.pop(context,false);}
  }
  @override Widget build(BuildContext context)=>PopScope<bool>(canPop:!dirty && !saving,
    onPopInvokedWithResult:(didPop,result){if(!didPop)_back();},
    child:Scaffold(appBar:AppBar(leading:IconButton(onPressed:saving?null:_back,icon:const Icon(Icons.arrow_back),tooltip:'Wróć'),title:Text(widget.question==null?'Dodaj pytanie':'Edytuj pytanie')),
      body:SpaceBody(child:Form(key:form,child:ListView(padding:const EdgeInsets.all(24),children:[
        TextFormField(controller:text,enabled:!saving,maxLength:300,minLines:2,maxLines:4,onChanged:(_)=>setState(()=>dirty=true),
          decoration:const InputDecoration(labelText:'Treść pytania'),validator:(v)=>v==null||v.trim().isEmpty?'Wpisz treść pytania.':null),
        const SizedBox(height:16),
        for(var i=0;i<4;i++)Padding(padding:const EdgeInsets.only(bottom:12),child:TextFormField(controller:answers[i],enabled:!saving,maxLength:120,minLines:1,maxLines:3,
          onChanged:(_)=>setState(()=>dirty=true),decoration:InputDecoration(labelText:'Odpowiedź ${String.fromCharCode(65+i)}'),
          validator:(v)=>v==null||v.trim().isEmpty?'Uzupełnij odpowiedź.':null)),
        const Text('Poprawna odpowiedź',style:TextStyle(fontSize:16,fontWeight:FontWeight.bold)),const SizedBox(height:12),
        Wrap(spacing:12,children:[for(var i=0;i<4;i++)ChoiceChip(label:Text(String.fromCharCode(65+i)),selected:correct==i,onSelected:saving?null:(_)=>setState((){correct=i;dirty=true;}))]),
        const SizedBox(height:24),FilledButton(onPressed:saving?null:_save,child:Text(saving?'Zapisywanie…':'Zapisz pytanie')),
        TextButton(onPressed:saving?null:_back,child:const Text('Anuluj')),
      ]))),
    ));
}
