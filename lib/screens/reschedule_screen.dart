import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../data/app_database.dart';

class RescheduleScreen extends StatefulWidget{final int userId;final Map<String,Object?> appointment;const RescheduleScreen({super.key,required this.userId,required this.appointment});@override State<RescheduleScreen> createState()=>_RescheduleScreenState();}
class _RescheduleScreenState extends State<RescheduleScreen>{
  DateTime? date;String time='09:00';bool saving=false;
  final times=['09:00','09:30','10:00','10:30','11:00','11:30','14:00','14:30','15:00'];
  Future<void> save()async{
    if(date==null){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Select a new date.')));return;}
    final dateText=DateFormat('yyyy-MM-dd').format(date!);
    if(await AppDatabase.instance.isSlotTaken(widget.appointment['doctor_id'] as int,dateText,time,excludeId:widget.appointment['id'] as int)){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('That slot is already booked.')));return;}
    setState(()=>saving=true);
    await AppDatabase.instance.updateAppointment(widget.appointment['id'] as int,{'appointment_date':dateText,'appointment_time':time});
    await AppDatabase.instance.addNotification(widget.userId,'Appointment rescheduled','Your appointment has been moved to $dateText at $time.');
    if(mounted)Navigator.pop(context);
  }
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Reschedule appointment')),body:ListView(padding:const EdgeInsets.all(18),children:[
    Text('Choose a new date for ${widget.appointment['doctor_name']}',style:const TextStyle(fontWeight:FontWeight.bold,fontSize:17)),
    const SizedBox(height:16),OutlinedButton.icon(onPressed:()async{final d=await showDatePicker(context:context,initialDate:DateTime.now().add(const Duration(days:1)),firstDate:DateTime.now(),lastDate:DateTime.now().add(const Duration(days:180)));if(d!=null)setState(()=>date=d);},icon:const Icon(Icons.calendar_month),label:Text(date==null?'Select date':DateFormat('EEE, dd MMM yyyy').format(date!))),
    const SizedBox(height:18),Wrap(spacing:8,children:times.map((t)=>ChoiceChip(label:Text(t),selected:time==t,onSelected:(_)=>setState(()=>time=t))).toList()),
    const SizedBox(height:24),FilledButton(onPressed:saving?null:save,child:const Text('Save changes')),
  ]));
}
