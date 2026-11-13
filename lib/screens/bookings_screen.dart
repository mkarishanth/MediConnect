import 'package:flutter/material.dart';
import '../data/app_database.dart';
import '../widgets/common.dart';
import 'reschedule_screen.dart';

class BookingsScreen extends StatefulWidget{final int userId;const BookingsScreen({super.key,required this.userId});@override State<BookingsScreen> createState()=>_BookingsScreenState();}
class _BookingsScreenState extends State<BookingsScreen>{
  List<Map<String,Object?>> appointments=[];List<Map<String,Object?>> services=[];
  @override void initState(){super.initState();load();}
  Future<void> load()async{final a=await AppDatabase.instance.getAppointments(widget.userId);final s=await AppDatabase.instance.getServiceBookings(widget.userId);if(mounted)setState(()=>{appointments=a,services=s});}
  Future<void> cancel(Map<String,Object?> a)async{
    final ok=await showDialog<bool>(context:context,builder:(c)=>AlertDialog(title:const Text('Cancel appointment?'),content:const Text('Are you sure you want to cancel this appointment?'),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('Keep')),FilledButton(onPressed:()=>Navigator.pop(c,true),child:const Text('Cancel booking'))]));
    if(ok==true){await AppDatabase.instance.updateAppointment(a['id'] as int,{'status':'Cancelled'});await AppDatabase.instance.addNotification(widget.userId,'Appointment cancelled','Your appointment with ${a['doctor_name']} was cancelled.');await load();}
  }
  @override Widget build(BuildContext context)=>DefaultTabController(length:2,child:Column(children:[
    const TabBar(tabs:[Tab(text:'Doctor appointments'),Tab(text:'Service requests')]),
    Expanded(child:TabBarView(children:[
      appointments.isEmpty?emptyState('No appointments','Your doctor bookings will appear here.'):ListView(padding:const EdgeInsets.all(14),children:appointments.map((a)=>Card(margin:const EdgeInsets.only(bottom:10),child:Padding(padding:const EdgeInsets.all(14),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Row(children:[Expanded(child:Text(a['doctor_name'].toString(),style:const TextStyle(fontWeight:FontWeight.bold,fontSize:16))),_status(a['status'].toString())]),
        Text('${a['specialization']} • ${a['hospital_name']}',style:const TextStyle(color:Colors.black54,fontSize:12)),
        const SizedBox(height:8),Text('${prettyDate(a['appointment_date'].toString())} at ${a['appointment_time']}'),
        Text('${a['consultation_type']} • ${money(a['fee'])}',style:const TextStyle(fontSize:12,color:Colors.black54)),
        if(a['status']=='Confirmed')Row(children:[TextButton.icon(onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>RescheduleScreen(userId:widget.userId,appointment:a))).then((_)=>load()),icon:const Icon(Icons.edit_calendar),label:const Text('Reschedule')),const Spacer(),TextButton.icon(onPressed:()=>cancel(a),icon:const Icon(Icons.cancel_outlined),label:const Text('Cancel'))]),
      ])))).toList()),
      services.isEmpty?emptyState('No service requests','Lab test and health package requests will appear here.'):ListView(padding:const EdgeInsets.all(14),children:services.map((s)=>Card(child:ListTile(leading:const CircleAvatar(child:Icon(Icons.biotech)),title:Text(s['service_name'].toString()),subtitle:Text('${s['service_type']} • ${prettyDate(s['booking_date'].toString())}'),trailing:Text(money(s['price']))))).toList()),
    ])),
  ]));
  Widget _status(String s)=>Chip(label:Text(s),backgroundColor:s=='Confirmed'?Colors.green.shade50:s=='Cancelled'?Colors.red.shade50:Colors.orange.shade50,labelStyle:TextStyle(color:s=='Confirmed'?Colors.green.shade800:s=='Cancelled'?Colors.red.shade800:Colors.orange.shade800,fontSize:11));
}
