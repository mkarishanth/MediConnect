import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../data/app_database.dart';
import 'main_shell.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool register = false;
  bool obscure = true;
  bool busy = false;
  final formKey = GlobalKey<FormState>();
  final name = TextEditingController();
  final emailOrPhone = TextEditingController();
  final phone = TextEditingController();
  final password = TextEditingController();

  @override
  void dispose() {
    name.dispose(); emailOrPhone.dispose(); phone.dispose(); password.dispose();
    super.dispose();
  }

  String? validateIdentity(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return 'Enter your email or phone number';
    if (v.contains('@')) {
      if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v)) return 'Enter a valid email address';
    } else if (!RegExp(r'^(?:\+94|0)?7\d{8}$').hasMatch(v)) {
      return 'Enter a valid Sri Lankan mobile number';
    }
    return null;
  }

  Future<void> submit() async {
    if (!formKey.currentState!.validate()) return;
    setState(() => busy = true);
    try {
      Map<String, Object?>? user;
      if (register) {
        final identity = emailOrPhone.text.trim();
        final email = identity.contains('@') ? identity.toLowerCase() : 'phone_${identity.replaceAll(RegExp(r'\D'), '')}@mediconnect.local';
        final contact = identity.contains('@') ? phone.text.trim() : identity;
        await AppDatabase.instance.registerUser({
          'full_name':name.text.trim(),
          'email':email,
          'phone':contact,
          'password':password.text,
          'date_of_birth':'',
          'gender':'Not specified',
          'medical_history':'',
          'allergies':'',
          'created_at':DateTime.now().toIso8601String(),
        });
        user = await AppDatabase.instance.login(identity.contains('@') ? email : contact, password.text);
        if (user == null) {
          user = await AppDatabase.instance.login(email, password.text);
        }
        if (user != null) {
          await AppDatabase.instance.addNotification(user['id'] as int, 'Welcome to MediConnect', 'Your patient account has been created successfully.');
        }
      } else {
        user = await AppDatabase.instance.login(emailOrPhone.text, password.text);
      }
      if (!mounted) return;
      if (user == null) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Account not found or password is incorrect.')));
      } else {
        Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => MainShell(userId: user!['id'] as int)));
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Could not continue: ${e.toString().contains('UNIQUE') ? 'An account already exists.' : e}')));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(child: Center(child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 460), child: Form(
          key: formKey,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            const SizedBox(height: 28),
            Container(width: 76, height: 76, decoration: BoxDecoration(color: Theme.of(context).colorScheme.primary, borderRadius: BorderRadius.circular(24)), child: const Icon(Icons.health_and_safety, color: Colors.white, size: 42)),
            const SizedBox(height: 20),
            const Text('MediConnect', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800, color: Color(0xFF18352E))),
            const Text('Your healthcare, connected.', style: TextStyle(color: Colors.black54)),
            const SizedBox(height: 30),
            Text(register ? 'Create patient account' : 'Welcome back', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 18),
            if (register) ...[
              TextFormField(controller: name, decoration: const InputDecoration(labelText:'Full name', prefixIcon:Icon(Icons.person_outline)), validator:(v) => (v == null || v.trim().length < 2) ? 'Enter your full name' : null),
              const SizedBox(height: 12),
            ],
            TextFormField(controller: emailOrPhone, keyboardType: TextInputType.emailAddress, decoration: InputDecoration(labelText: register ? 'Email or mobile number' : 'Email or mobile number', prefixIcon: const Icon(Icons.alternate_email)), validator:validateIdentity),
            if (register) ...[
              const SizedBox(height: 12),
              TextFormField(controller: phone, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText:'Alternative phone (optional)', prefixIcon:Icon(Icons.phone_outlined)), validator:(v) => v != null && v.isNotEmpty && !RegExp(r'^(?:\+94|0)?7\d{8}$').hasMatch(v) ? 'Enter a valid Sri Lankan mobile number' : null),
            ],
            const SizedBox(height: 12),
            TextFormField(controller: password, obscureText: obscure, decoration: InputDecoration(labelText:'Password', prefixIcon:const Icon(Icons.lock_outline), suffixIcon:IconButton(onPressed:()=>setState(()=>obscure=!obscure), icon:Icon(obscure?Icons.visibility_outlined:Icons.visibility_off_outlined))), validator:(v) => (v == null || v.length < 8) ? 'Password must contain at least 8 characters' : null),
            const SizedBox(height: 20),
            FilledButton(onPressed:busy?null:submit, style:FilledButton.styleFrom(padding:const EdgeInsets.symmetric(vertical:16)), child:busy?const SizedBox(height:20,width:20,child:CircularProgressIndicator(strokeWidth:2)):Text(register?'Create account':'Log in')),
            TextButton(onPressed:()=>setState(()=>register=!register), child:Text(register?'Already have an account? Log in':'New to MediConnect? Create an account')),
            const SizedBox(height: 18),
            const Text('Demo note: accounts are stored locally on this device. This educational prototype is not a production authentication service.', textAlign:TextAlign.center, style:TextStyle(fontSize:11,color:Colors.black54)),
          ]),
        )),
      ))),
    );
  }
}
