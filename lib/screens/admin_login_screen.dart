
import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';
import 'admin_panel_screen.dart';
import '_form_helper.dart';

class AdminLoginScreen extends StatefulWidget {
  const AdminLoginScreen({super.key});

  @override
  State<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends State<AdminLoginScreen> {
  final formKey = GlobalKey<FormState>();
  final username = TextEditingController();
  final password = TextEditingController();

  Future<void> login() async {
    if (!formKey.currentState!.validate()) return;
    try {
      final res = await ApiService.adminLogin(username.text.trim(), password.text.trim());
      await StorageService.saveAdminToken(res['token']);
      if (!mounted) return;
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const AdminPanelScreen()));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Greška prijave: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Admin prijava')),
      body: Form(
        key: formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text('Produkcija koristi nalog iz baze. Demo nalog se postavlja kroz SQL seed.'),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(controller: username, decoration: fieldDec('Korisničko ime'), validator: requiredVal),
            const SizedBox(height: 12),
            TextFormField(controller: password, decoration: fieldDec('Lozinka'), obscureText: true, validator: requiredVal),
            const SizedBox(height: 12),
            FilledButton(onPressed: login, child: const Text('Prijavi se')),
          ],
        ),
      ),
    );
  }
}
