import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/apod_service.dart';
import 'shared.dart';

class CuriosityScreen extends StatefulWidget {
  final ApodService service;
  const CuriosityScreen({super.key,required this.service});
  @override State<CuriosityScreen> createState()=>_CuriosityScreenState();
}
class _CuriosityScreenState extends State<CuriosityScreen>{
  late Future<ApodResult> future;
  @override void initState(){super.initState();future=widget.service.load();}
  void _reload()=>setState(()=>future=widget.service.load());
  Future<void> _open(String url) async {
    try{if(!await launchUrl(Uri.parse(url),mode:LaunchMode.externalApplication))throw StateError('No browser');}
    catch(_){if(mounted)showError(context,'Nie udało się otworzyć przeglądarki.');}
  }
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Ciekawostka')),
    body:SpaceBody(child:FutureBuilder<ApodResult>(future:future,builder:(context,snapshot){
      if(snapshot.connectionState!=ConnectionState.done)return const Center(child:CircularProgressIndicator());
      if(snapshot.hasError || !snapshot.hasData)return Center(child:Padding(padding:const EdgeInsets.all(24),child:Column(mainAxisSize:MainAxisSize.min,children:[
        const Icon(Icons.cloud_off_outlined,size:56,color:SpaceColors.muted),const SizedBox(height:20),
        const Text('Nie udało się pobrać ciekawostki.',textAlign:TextAlign.center,style:TextStyle(fontSize:22)),
        const SizedBox(height:12),const Text('Sprawdź połączenie z internetem. Quiz działa także offline.',textAlign:TextAlign.center),
        const SizedBox(height:24),FilledButton(onPressed:_reload,child:const Text('Spróbuj ponownie')),
      ])));
      final r=snapshot.data!;final a=r.apod;
      return ListView(padding:const EdgeInsets.all(24),children:[
        Text('NASA APOD • ${a.date}',style:const TextStyle(color:Color(0xFFC7BCFF),fontWeight:FontWeight.bold)),
        if(r.offline)Padding(padding:const EdgeInsets.only(top:12),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          const Text('Brak połączenia • zapisana kopia',style:TextStyle(color:Colors.amber)),TextButton(onPressed:_reload,child:const Text('Odśwież')),
        ])),const SizedBox(height:20),
        if(a.image!=null)ClipRRect(borderRadius:BorderRadius.circular(20),child:Image.network(a.image!,cacheWidth:900,height:240,fit:BoxFit.cover,
          loadingBuilder:(context,child,progress)=>progress==null?child:const SizedBox(height:240,child:Center(child:CircularProgressIndicator())),
          errorBuilder:(context,error,stack)=>Container(height:160,color:SpaceColors.card,child:const Center(child:Text('Zdjęcie niedostępne.\nOtwórz materiał źródłowy.',textAlign:TextAlign.center)))))
        else const Center(child:Planet()),
        const SizedBox(height:24),Text(a.title,style:const TextStyle(fontSize:27,fontWeight:FontWeight.bold,height:1.25)),
        const SizedBox(height:12),const Text('Oryginalna treść NASA (język angielski)',style:TextStyle(color:SpaceColors.muted,fontSize:12)),
        const SizedBox(height:16),SelectableText(a.explanation,style:const TextStyle(fontSize:16,height:1.65)),
        if(a.credit.isNotEmpty)Padding(padding:const EdgeInsets.only(top:20),child:Text('Autor / źródło: ${a.credit}',style:const TextStyle(color:SpaceColors.muted,fontSize:12))),
        const SizedBox(height:24),OutlinedButton.icon(onPressed:()=>_open(a.source),icon:const Icon(Icons.open_in_new),label:Text(a.mediaType=='image'?'Otwórz źródło':'Otwórz materiał wideo')),
      ]);
    })),
  );
}
