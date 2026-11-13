import 'package:flutter/material.dart';
import '../data/app_database.dart';
import 'auth_screen.dart';

class ProfileScreen extends StatefulWidget{final int userId;final Future<void> Function() onChanged;const ProfileScreen({super.key,required this.userId,required this.onChanged});@override State<ProfileScreen> createState()=>_ProfileScreenState();}
class _ProfileScreenState extends State<ProfileScreen>{
  final name=TextEditingController(),phone=TextEditingController(),dob=TextEditingController(),history=TextEditingController(),allergies=TextEditingController();
  String gender='Not specified';bool loading=true;
  @override void initState(){super.initState();load();}
  Future<void> load()async{final u=await AppDatabase.instance.getUser(widget.userId);if(u!=null){name.text=u['full_name']?.toString()??'';phone.text=u['phone']?.toString()??'';dob.text=u['date_of_birth']?.toString()??'';history.text=u['medical_history']?.toString()??'';allergies.text=u['allergies']?.toString()??'';gender=u['gender']?.toString()??'Not specified';}if(mounted)setState(()=>loading=false);}
  @override void dispose(){name.dispose();phone.dispose();dob.dispose();history.dispose();allergies.dispose();super.dispose();}
  Future<void> save()async{if(name.text.trim().length<2){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Enter a valid name.')));return;}if(!RegExp(r'^(?:\+94|0)?7\d{8}$').hasMatch(phone.text.trim())){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Enter a valid Sri Lankan mobile number.')));return;}await AppDatabase.instance.updateUser(widget.userId,{'full_name':name.text.trim(),'phone':phone.text.trim(),'date_of_birth':dob.text.trim(),'gender':gender,'medical_history':history.text.trim(),'allergies':allergies.text.trim()});await widget.onChanged();if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Profile updated.')));}
  @override Widget build(BuildContext context)=>loading?const Center(child:CircularProgressIndicator()):ListView(padding:const EdgeInsets.all(18),children:[
    const CircleAvatar(radius:38,child:Icon(Icons.person,size:40)),const SizedBox(height:12),const Center(child:Text('Patient profile',style:TextStyle(fontWeight:FontWeight.bold,fontSize:20))),const SizedBox(height:20),
    TextField(controller:name,decoration:const InputDecoration(labelText:'Full name')),const SizedBox(height:10),
    TextField(controller:phone,keyboardType:TextInputType.phone,decoration:const InputDecoration(labelText:'Mobile number')),const SizedBox(height:10),
    TextField(controller:dob,decoration:const InputDecoration(labelText:'Date of birth (YYYY-MM-DD)')),const SizedBox(height:10),
    DropdownButtonFormField<String>(value:gender,decoration:const InputDecoration(labelText:'Gender'),items:['Not specified','Female','Male','Other'].map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(),onChanged:(v)=>setState(()=>gender=v??gender)),
    const SizedBox(height:10),TextField(controller:history,maxLines:3,decoration:const InputDecoration(labelText:'Medical history',hintText:'Add relevant medical history')),const SizedBox(height:10),
    TextField(controller:allergies,maxLines:2,decoration:const InputDecoration(labelText:'Allergies',hintText:'List known allergies or write None')),const SizedBox(height:18),
    FilledButton(onPressed:save,child:const Text('Save profile')),
    const SizedBox(height:20),OutlinedButton.icon(onPressed:()=>Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder:(_)=>const AuthScreen()),(r)=>false),icon:const Icon(Icons.logout),label:const Text('Log out')),
    const SizedBox(height:12),const Text('Privacy note: this prototype stores profile and medical history on the device. Do not use real patient data. A production deployment requires encryption, secure authentication, consent, access controls and a privacy review.',style:TextStyle(fontSize:11,color:Colors.black54)),
  ]);
}
