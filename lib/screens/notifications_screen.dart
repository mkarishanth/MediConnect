import 'package:flutter/material.dart';
import '../data/app_database.dart';

class NotificationsScreen extends StatefulWidget{final int userId;const NotificationsScreen({super.key,required this.userId});@override State<NotificationsScreen> createState()=>_NotificationsScreenState();}
class _NotificationsScreenState extends State<NotificationsScreen>{
  List<Map<String,Object?>> items=[];
  @override void initState(){super.initState();load();}
  Future<void> load()async{final n=await AppDatabase.instance.getNotifications(widget.userId);if(mounted)setState(()=>items=n);}
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Notifications')),body:items.isEmpty?const Center(child:Text('No notifications yet.')):ListView.builder(itemCount:items.length,itemBuilder:(c,i){final n=items[i];return ListTile(leading:CircleAvatar(backgroundColor:(n['is_read']==1?Colors.grey:const Color(0xFF147D64)).withOpacity(.12),child:const Icon(Icons.notifications_none,color:Color(0xFF147D64))),title:Text(n['title'].toString(),style:TextStyle(fontWeight:n['is_read']==1?FontWeight.normal:FontWeight.bold)),subtitle:Text(n['message'].toString()),onTap:()async{await AppDatabase.instance.markNotificationRead(n['id'] as int);load();});}));
}
