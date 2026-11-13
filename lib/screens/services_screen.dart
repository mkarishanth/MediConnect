import 'package:flutter/material.dart';
import '../data/app_database.dart';
import '../widgets/common.dart';

class ServicesScreen extends StatefulWidget{final int userId;const ServicesScreen({super.key,required this.userId});@override State<ServicesScreen> createState()=>_ServicesScreenState();}
class _ServicesScreenState extends State<ServicesScreen>{
  int tab=0; List<Map<String,Object?>> labs=[];List<Map<String,Object?>> packages=[];
  @override void initState(){super.initState();load();}
  Future<void> load()async{final l=await AppDatabase.instance.getServices('lab_tests');final p=await AppDatabase.instance.getServices('health_packages');if(mounted)setState(()=>{labs=l,packages=p});}
  Future<void> book(Map<String,Object?> item,String kind)async{
    final date=await showDatePicker(context:context,initialDate:DateTime.now().add(const Duration(days:1)),firstDate:DateTime.now(),lastDate:DateTime.now().add(const Duration(days:180)));
    if(date==null)return;
    final dateText='${date.year.toString().padLeft(4,'0')}-${date.month.toString().padLeft(2,'0')}-${date.day.toString().padLeft(2,'0')}';
    await AppDatabase.instance.bookService({'user_id':widget.userId,'service_type':kind,'service_name':item['name'],'booking_date':dateText,'status':'Requested','price':item['price'],'created_at':DateTime.now().toIso8601String()});
    await AppDatabase.instance.addNotification(widget.userId,'Service request received','Your $kind request for ${item['name']} has been recorded.');
    if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Service booking request saved.')));
  }
  @override Widget build(BuildContext context){final items=tab==0?labs:packages;return Column(children:[
    Padding(padding:const EdgeInsets.all(16),child:SegmentedButton<int>(segments:const[ButtonSegment(value:0,label:Text('Lab tests'),icon:Icon(Icons.biotech)),ButtonSegment(value:1,label:Text('Health packages'),icon:Icon(Icons.favorite))],selected:{tab},onSelectionChanged:(s)=>setState(()=>tab=s.first))),
    Expanded(child:ListView(padding:const EdgeInsets.symmetric(horizontal:16),children:[
      ...items.map((x)=>Card(margin:const EdgeInsets.only(bottom:12),child:Padding(padding:const EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Row(children:[Expanded(child:Text(x['name'].toString(),style:const TextStyle(fontWeight:FontWeight.bold,fontSize:16))),Text(money(x['price']),style:const TextStyle(fontWeight:FontWeight.bold,color:Color(0xFF147D64)))]),
        const SizedBox(height:8),Text(x['description'].toString(),style:const TextStyle(color:Colors.black54)),
        if(tab==1)Padding(padding:const EdgeInsets.only(top:6),child:Text('Duration: ${x['duration']}',style:const TextStyle(fontSize:12))),
        const SizedBox(height:12),SizedBox(width:double.infinity,child:FilledButton.tonal(onPressed:()=>book(x,tab==0?'Lab test':'Health package'),child:const Text('Request booking'))),
      ])))),
    ])),
  ]);}
}
