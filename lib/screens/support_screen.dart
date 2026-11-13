import 'package:flutter/material.dart';
import '../data/app_database.dart';

class SupportScreen extends StatefulWidget{const SupportScreen({super.key});@override State<SupportScreen> createState()=>_SupportScreenState();}
class _SupportScreenState extends State<SupportScreen>{
  List<Map<String,Object?>> faqs=[];
  @override void initState(){super.initState();AppDatabase.instance.getFaqs().then((v){if(mounted)setState(()=>faqs=v);});}
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Help & support')),body:ListView(padding:const EdgeInsets.all(16),children:[
    Card(child:ListTile(leading:const Icon(Icons.phone,color:Color(0xFF147D64)),title:const Text('Customer support'),subtitle:const Text('Contact your selected hospital directly for booking assistance.'),)),
    const SizedBox(height:12),const Text('Frequently asked questions',style:TextStyle(fontWeight:FontWeight.bold,fontSize:18)),
    ...faqs.map((f)=>Card(child:ExpansionTile(title:Text(f['question'].toString(),style:const TextStyle(fontWeight:FontWeight.w600)),children:[Padding(padding:const EdgeInsets.fromLTRB(16,0,16,16),child:Text(f['answer'].toString()))]))),
  ]));
}
