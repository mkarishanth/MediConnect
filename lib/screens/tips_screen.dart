import 'package:flutter/material.dart';
import '../data/app_database.dart';

class TipsScreen extends StatefulWidget{const TipsScreen({super.key});@override State<TipsScreen> createState()=>_TipsScreenState();}
class _TipsScreenState extends State<TipsScreen>{
  List<Map<String,Object?>> tips=[];
  @override void initState(){super.initState();AppDatabase.instance.getTips().then((v){if(mounted)setState(()=>tips=v);});}
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Health tips')),body:ListView(padding:const EdgeInsets.all(16),children:tips.map((t)=>Card(child:ListTile(leading:const CircleAvatar(child:Icon(Icons.health_and_safety)),title:Text(t['title'].toString(),style:const TextStyle(fontWeight:FontWeight.bold)),subtitle:Padding(padding:const EdgeInsets.only(top:6),child:Text('${t['category']}\n${t['content']}'))))).toList()));
}
