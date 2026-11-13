import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../data/app_database.dart';
import '../widgets/common.dart';
import 'booking_form_screen.dart';

class DoctorsScreen extends StatefulWidget{
  final int userId;
  const DoctorsScreen({super.key,required this.userId});
  @override State<DoctorsScreen> createState()=>_DoctorsScreenState();
}
class _DoctorsScreenState extends State<DoctorsScreen>{
  final search=TextEditingController();
  String city='All',specialty='All';
  List<Map<String,Object?>> doctors=[];
  final cities=['All','Jaffna','Colombo','Kandy'];
  final specialties=['All','General Physician','Cardiologist','Dermatologist','Pediatrician','Neurologist','Diabetologist'];
  @override void initState(){super.initState();load();}
  Future<void> load()async{final d=await AppDatabase.instance.getDoctors(query:search.text,city:city,specialization:specialty);if(mounted)setState(()=>doctors=d);}
  @override void dispose(){search.dispose();super.dispose();}
  @override Widget build(BuildContext context)=>Column(children:[
    Padding(padding:const EdgeInsets.fromLTRB(16,8,16,4),child:TextField(controller:search,onChanged:(_)=>load(),decoration:const InputDecoration(hintText:'Search doctor, speciality or hospital',prefixIcon:Icon(Icons.search)))),
    SizedBox(height:54,child:ListView(scrollDirection:Axis.horizontal,padding:const EdgeInsets.symmetric(horizontal:16,vertical:7),children:[
      _filter('City',city,cities,(v){city=v;load();}),
      const SizedBox(width:8),_filter('Speciality',specialty,specialties,(v){specialty=v;load();}),
    ])),
    Expanded(child:doctors.isEmpty?emptyState('No doctors found','Try changing your search or filters.'):ListView.builder(padding:const EdgeInsets.all(16),itemCount:doctors.length,itemBuilder:(context,i){
      final d=doctors[i];
      return Card(margin:const EdgeInsets.only(bottom:12),child:Padding(padding:const EdgeInsets.all(14),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Row(children:[const CircleAvatar(radius:25,child:Icon(Icons.person,size:28)),const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(d['name'].toString(),style:const TextStyle(fontWeight:FontWeight.bold,fontSize:16)),Text(d['specialization'].toString(),style:TextStyle(color:Theme.of(context).colorScheme.primary))])),Text(money(d['fee']),style:const TextStyle(fontWeight:FontWeight.bold))]),
        const SizedBox(height:12),
        Row(children:[const Icon(Icons.local_hospital_outlined,size:16,color:Colors.black54),const SizedBox(width:5),Expanded(child:Text('${d['hospital_name']} • ${d['city']}',style:const TextStyle(fontSize:12,color:Colors.black54)))]),
        const SizedBox(height:5),
        Text('${d['experience']} years experience • ${d['available_days']}',style:const TextStyle(fontSize:12,color:Colors.black54)),
        const SizedBox(height:12),
        SizedBox(width:double.infinity,child:FilledButton(onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>BookingFormScreen(userId:widget.userId,doctor:d))).then((_)=>load()),child:const Text('Book appointment'))),
      ])));
    })),
  ]);
  Widget _filter(String label,String value,List<String> options,ValueChanged<String> onSelected)=>PopupMenuButton<String>(onSelected:onSelected,itemBuilder:(_)=>options.map((v)=>PopupMenuItem(value:v,child:Text(v))).toList(),child:Chip(label:Text('$label: $value'),avatar:const Icon(Icons.filter_list,size:16)));
}
