
import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '_form_helper.dart';

class RegisterAcScreen extends StatefulWidget {
  const RegisterAcScreen({super.key});

  @override
  State<RegisterAcScreen> createState() => _RegisterAcScreenState();
}

class _RegisterAcScreenState extends State<RegisterAcScreen> {
  final formKey = GlobalKey<FormState>();
  final fullName = TextEditingController();
  final phone = TextEditingController();
  final address = TextEditingController();
  final serial = TextEditingController();
  final model = TextEditingController();
  String size = '12';
  DateTime? installDate;

  Future<void> pickInstallDate() async {
    final d = await showDatePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 30)),
      initialDate: DateTime.now(),
    );
    if (d != null) setState(() => installDate = d);
  }

  Future<void> submit() async {
    if (!formKey.currentState!.validate()) return;
    if (installDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Izaberi datum ugradnje.')));
      return;
    }
    try {
      await ApiService.post('requests/register-ac', {
        'fullName': fullName.text.trim(),
        'phone': phone.text.trim(),
        'address': address.text.trim(),
        'serialNumber': serial.text.trim(),
        'model': model.text.trim(),
        'size': size,
        'installDate': installDate!.toIso8601String(),
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Klima je registrovana.')));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Greška: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Registruj klimu')),
      body: Form(
        key: formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(controller: fullName, decoration: fieldDec('Ime i prezime'), validator: requiredVal),
            const SizedBox(height: 12),
            TextFormField(controller: phone, decoration: fieldDec('Broj telefona'), validator: requiredVal),
            const SizedBox(height: 12),
            TextFormField(controller: address, decoration: fieldDec('Adresa'), validator: requiredVal),
            const SizedBox(height: 12),
            TextFormField(controller: serial, decoration: fieldDec('Serijski broj'), validator: requiredVal),
            const SizedBox(height: 12),
            TextFormField(controller: model, decoration: fieldDec('Model klime'), validator: requiredVal),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: size,
              decoration: fieldDec('Veličina klime'),
              items: const ['12', '18', '24'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (v) => setState(() => size = v ?? '12'),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: pickInstallDate,
              icon: const Icon(Icons.event),
              label: Text(installDate == null ? 'Izaberi datum ugradnje' : installDate.toString().split(' ').first),
            ),
            const SizedBox(height: 12),
            FilledButton(onPressed: submit, child: const Text('Registruj klimu')),
          ],
        ),
      ),
    );
  }
}
