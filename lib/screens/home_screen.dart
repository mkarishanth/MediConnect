import 'package:flutter/material.dart';
import '../data/app_database.dart';
import '../widgets/common.dart';
import 'tips_screen.dart';

class HomeScreen extends StatefulWidget {
  final int userId;
  final ValueChanged<int> onNavigate;
  const HomeScreen({super.key,required this.userId,required this.onNavigate});
  @override
  State<HomeScreen> createState()=>_HomeScreenState();
}
class _HomeScreenState extends State<HomeScreen>{
  Map<String,Object?>? user;
  List<Map<String,Object?>> appointments=[];
  List<Map<String,Object?>> tips=[];
  @override
  void initState(){super.initState();load();}
  Future<void> load() async{
    final u=await AppDatabase.instance.getUser(widget.userId);
    final a=await AppDatabase.instance.getAppointments(widget.userId);
    final t=await AppDatabase.instance.getTips();
    if(mounted)setState(()=>{user=u,appointments=a,tips=t});
  }
  @override
  Widget build(BuildContext context){
    final first=(user?['full_name']??'Patient').toString().split(' ').first;
    final upcoming=appointments.where((a)=>a['status']=='Confirmed' && DateTime.tryParse(a['appointment_date'].toString())?.isAfter(DateTime.now().subtract(const Duration(days:1)))==true).toList();
    return RefreshIndicator(onRefresh:load,child:ListView(padding:const EdgeInsets.all(18),children:[
      Text('Hello, $first 👋',style:const TextStyle(fontSize:25,fontWeight:FontWeight.w800)),
      const Text('How can we help you feel better today?',style:TextStyle(color:Colors.black54)),
      const SizedBox(height:18),
      Container(padding:const EdgeInsets.all(20),decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFF147D64),Color(0xFF39A88C)]),borderRadius:BorderRadius.circular(22)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        const Text('Healthcare made simpler',style:TextStyle(color:Colors.white,fontSize:20,fontWeight:FontWeight.bold)),
        const SizedBox(height:6),const Text('Find trusted care and manage your appointments in one place.',style:TextStyle(color:Colors.white70)),
        const SizedBox(height:16),FilledButton.tonal(onPressed:()=>widget.onNavigate(1),child:const Text('Find a doctor')),
      ])),
      sectionTitle('Quick services'),
      GridView.count(shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),crossAxisCount:2,childAspectRatio:2.25,crossAxisSpacing:10,mainAxisSpacing:10,children:[
        _quick(Icons.medical_services,'Doctors',()=>widget.onNavigate(1)),
        _quick(Icons.biotech,'Lab tests',()=>widget.onNavigate(2)),
        _quick(Icons.favorite,'Health packages',()=>widget.onNavigate(2)),
        _quick(Icons.calendar_month,'My bookings',()=>widget.onNavigate(3)),
      ]),
      sectionTitle('Upcoming appointments',subtitle:'Your next confirmed consultations'),
      if(upcoming.isEmpty) const Card(child:Padding(padding:EdgeInsets.all(16),child:Text('No upcoming appointments yet. Browse doctors to book your first consultation.'))),
      ...upcoming.take(2).map((a)=>Card(child:ListTile(leading:const CircleAvatar(child:Icon(Icons.person)),title:Text(a['doctor_name'].toString()),subtitle:Text('${prettyDate(a['appointment_date'].toString())} • ${a['appointment_time']}'),trailing:const Icon(Icons.chevron_right),onTap:()=>widget.onNavigate(3)))),
      sectionTitle('Wellness tip'),
      if(tips.isNotEmpty) Card(child:ListTile(leading:const CircleAvatar(child:Icon(Icons.lightbulb_outline)),title:Text(tips.first['title'].toString()),subtitle:Text(tips.first['content'].toString(),maxLines:2,overflow:TextOverflow.ellipsis),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const TipsScreen())))),
      TextButton.icon(onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const TipsScreen())),icon:const Icon(Icons.menu_book),label:const Text('Explore health tips')),
      const SizedBox(height:24),
      const Text('MediConnect is not an emergency service. For urgent symptoms, seek immediate medical care.',style:TextStyle(fontSize:11,color:Colors.black54)),
    ]));
  }
  Widget _quick(IconData icon,String label,VoidCallback onTap)=>Card(child:InkWell(borderRadius:BorderRadius.circular(18),onTap:onTap,child:Padding(padding:const EdgeInsets.all(12),child:Row(children:[Icon(icon,color:const Color(0xFF147D64)),const SizedBox(width:8),Expanded(child:Text(label,style:const TextStyle(fontWeight:FontWeight.w600)))]))));
}
