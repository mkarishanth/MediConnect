import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../data/app_database.dart';
import '../widgets/common.dart';

class BookingFormScreen extends StatefulWidget{
  final int userId; final Map<String,Object?> doctor;
  const BookingFormScreen({super.key,required this.userId,required this.doctor});
  @override State<BookingFormScreen> createState()=>_BookingFormScreenState();
}
class _BookingFormScreenState extends State<BookingFormScreen>{
  DateTime? date; String time='09:00'; String type='In-person'; bool saving=false;
  final times=['09:00','09:30','10:00','10:30','11:00','11:30','14:00','14:30','15:00','15:30'];
  Future<void> save()async{
    if(date==null){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Please select an appointment date.')));return;}
    if(date!.isBefore(DateTime(DateTime.now().year,DateTime.now().month,DateTime.now().day))){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Past dates are not allowed.')));return;}
    setState(()=>saving=true);
    final dateText=DateFormat('yyyy-MM-dd').format(date!);
    final db=AppDatabase.instance;
    final taken=await db.isSlotTaken(widget.doctor['id'] as int,dateText,time);
    if(taken){if(mounted){setState(()=>saving=false);ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('This time slot is already booked. Choose another slot.')));}return;}
    await db.createAppointment({'user_id':widget.userId,'doctor_id':widget.doctor['id'],'hospital_id':widget.doctor['hospital_id'],'appointment_date':dateText,'appointment_time':time,'consultation_type':type,'status':'Confirmed','fee':widget.doctor['fee'],'created_at':DateTime.now().toIso8601String()});
    await db.addNotification(widget.userId,'Appointment confirmed','Your appointment with ${widget.doctor['name']} is booked for $dateText at $time.');
    if(mounted){Navigator.pop(context);ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Appointment confirmed successfully.')));}
  }
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Book appointment')),body:ListView(padding:const EdgeInsets.all(18),children:[
    Card(child:ListTile(leading:const CircleAvatar(child:Icon(Icons.person)),title:Text(widget.doctor['name'].toString(),style:const TextStyle(fontWeight:FontWeight.bold)),subtitle:Text('${widget.doctor['specialization']} • ${widget.doctor['hospital_name']}'),trailing:Text(money(widget.doctor['fee'])))),
    const SizedBox(height:18),const Text('Choose a date',style:TextStyle(fontWeight:FontWeight.bold)),
    const SizedBox(height:8),OutlinedButton.icon(onPressed:()async{final d=await showDatePicker(context:context,initialDate:DateTime.now().add(const Duration(days:1)),firstDate:DateTime.now(),lastDate:DateTime.now().add(const Duration(days:180)));if(d!=null)setState(()=>date=d);},icon:const Icon(Icons.calendar_month),label:Text(date==null?'Select appointment date':DateFormat('EEE, dd MMM yyyy').format(date!))),
    const SizedBox(height:18),const Text('Available time slots',style:TextStyle(fontWeight:FontWeight.bold)),
    const SizedBox(height:8),Wrap(spacing:8,runSpacing:8,children:times.map((t)=>ChoiceChip(label:Text(t),selected:time==t,onSelected:(_)=>setState(()=>time=t))).toList()),
    const SizedBox(height:18),const Text('Consultation type',style:TextStyle(fontWeight:FontWeight.bold)),
    const SizedBox(height:8),SegmentedButton<String>(segments:const[ButtonSegment(value:'In-person',label:Text('In-person'),icon:Icon(Icons.local_hospital)),ButtonSegment(value:'Online',label:Text('Online'),icon:Icon(Icons.video_call))],selected:{type},onSelectionChanged:(s)=>setState(()=>type=s.first)),
    const SizedBox(height:24),FilledButton(onPressed:saving?null:save,child:saving?const CircularProgressIndicator():const Text('Confirm appointment')),
    const SizedBox(height:12),const Text('The displayed slots are sample availability for this prototype. A production system must verify slots against a secure central booking service.',style:TextStyle(fontSize:11,color:Colors.black54)),
  ]));
}
