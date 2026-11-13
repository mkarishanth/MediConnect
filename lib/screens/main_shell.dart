import 'package:flutter/material.dart';
import '../data/app_database.dart';
import 'home_screen.dart';
import 'doctors_screen.dart';
import 'services_screen.dart';
import 'bookings_screen.dart';
import 'profile_screen.dart';
import 'support_screen.dart';
import 'notifications_screen.dart';

class MainShell extends StatefulWidget {
  final int userId;
  const MainShell({super.key, required this.userId});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int index = 0;
  Map<String,Object?>? user;

  @override
  void initState() { super.initState(); loadUser(); }
  Future<void> loadUser() async {
    final result = await AppDatabase.instance.getUser(widget.userId);
    if (mounted) setState(()=>user=result);
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(userId:widget.userId, onNavigate:(i)=>setState(()=>index=i)),
      DoctorsScreen(userId:widget.userId),
      ServicesScreen(userId:widget.userId),
      BookingsScreen(userId:widget.userId),
      ProfileScreen(userId:widget.userId, onChanged:loadUser),
    ];
    return Scaffold(
      appBar: AppBar(
        title: Row(children:[const Icon(Icons.health_and_safety,color:Color(0xFF147D64)),const SizedBox(width:8),const Text('MediConnect',style:TextStyle(fontWeight:FontWeight.w800))]),
        actions:[
          IconButton(tooltip:'Notifications',onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>NotificationsScreen(userId:widget.userId))),icon:const Icon(Icons.notifications_none)),
          IconButton(tooltip:'Help and FAQs',onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const SupportScreen())),icon:const Icon(Icons.help_outline)),
        ],
      ),
      body:IndexedStack(index:index,children:pages),
      bottomNavigationBar:NavigationBar(selectedIndex:index,onDestinationSelected:(i)=>setState(()=>index=i),destinations:const[
        NavigationDestination(icon:Icon(Icons.home_outlined),selectedIcon:Icon(Icons.home),label:'Home'),
        NavigationDestination(icon:Icon(Icons.medical_services_outlined),selectedIcon:Icon(Icons.medical_services),label:'Doctors'),
        NavigationDestination(icon:Icon(Icons.biotech_outlined),selectedIcon:Icon(Icons.biotech),label:'Services'),
        NavigationDestination(icon:Icon(Icons.calendar_month_outlined),selectedIcon:Icon(Icons.calendar_month),label:'Bookings'),
        NavigationDestination(icon:Icon(Icons.person_outline),selectedIcon:Icon(Icons.person),label:'Profile'),
      ]),
    );
  }
}
