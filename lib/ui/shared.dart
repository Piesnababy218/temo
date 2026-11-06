import 'dart:math';
import 'package:flutter/material.dart';

abstract final class SpaceColors {
  static const background=Color(0xFF10142B);
  static const card=Color(0xFF202741);
  static const purple=Color(0xFF7862EF);
  static const muted=Color(0xFFB7BFD5);
  static const green=Color(0xFF65E2B5);
}
class SpaceBody extends StatelessWidget {
  final Widget child;
  const SpaceBody({super.key,required this.child});
  @override Widget build(BuildContext context)=>Stack(children:[
    Positioned.fill(child:IgnorePointer(child:CustomPaint(painter:_Stars()))),
    SafeArea(child:Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:560),child:child))),
  ]);
}
class _Stars extends CustomPainter {
  @override void paint(Canvas canvas,Size size){
    final r=Random(42);final p=Paint()..color=const Color(0xFF4C5275);
    for(var i=0;i<45;i++){canvas.drawCircle(Offset(r.nextDouble()*size.width,r.nextDouble()*size.height),r.nextDouble()+.3,p);}
  }
  @override bool shouldRepaint(_Stars oldDelegate)=>false;
}
class Planet extends StatelessWidget {
  final double size;
  const Planet({super.key,this.size=150});
  @override Widget build(BuildContext context)=>Semantics(label:'Planeta z pierścieniem',image:true,
    child:SizedBox(width:size,height:size,child:CustomPaint(painter:_Planet())));
}
class _Planet extends CustomPainter {
  @override void paint(Canvas c,Size s){
    final center=Offset(s.width/2,s.height/2); final radius=s.width*.29;
    c.save();c.translate(center.dx,center.dy);c.rotate(-.3);
    c.drawOval(Rect.fromCenter(center:Offset.zero,width:s.width*.94,height:s.height*.24),Paint()
      ..color=const Color(0xFFB4A5FF)..style=PaintingStyle.stroke..strokeWidth=3);
    c.drawCircle(Offset.zero,radius,Paint()..shader=const LinearGradient(
      colors:[Color(0xFFA38AFF),SpaceColors.purple,Color(0xFF473495)]).createShader(Rect.fromCircle(center:Offset.zero,radius:radius)));
    c.drawCircle(Offset(-radius*.3,-radius*.3),radius*.22,Paint()..color=const Color(0xFFBCADFF));
    c.restore();
  }
  @override bool shouldRepaint(_Planet oldDelegate)=>false;
}
void showError(BuildContext context,String text)=>ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(text)));
Future<bool> confirm(BuildContext context,{required String title,required String body,required String action}) async =>
  await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(title:Text(title),content:Text(body),actions:[
    TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Anuluj')),
    FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:Text(action)),
  ]))??false;
