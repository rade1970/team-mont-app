
import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '_form_helper.dart';

class ReportProblemScreen extends StatefulWidget {
  const ReportProblemScreen({super.key});

  @override
  State<ReportProblemScreen> createState() => _ReportProblemScreenState();
}

class _ReportProblemScreenState extends State<ReportProblemScreen> {
  final formKey = GlobalKey<FormState>();
  final fullName = TextEditingController();
  final phone = TextEditingController();
  final address = TextEditingController();
  final model = TextEditingController();
  final serial = TextEditingController();
  final problem = TextEditingController();
  String size = '12';

  Future<void> submit() async {
    if (!formKey.currentState!.validate()) return;
    try {
      await ApiService.post('requests/report-problem', {
        'fullName': fullName.text.trim(),
        'phone': phone.text.trim(),
        'address': address.text.trim(),
        'model': model.text.trim(),
        'serialNumber': serial.text.trim(),
        'size': size,
        'issueDescription': problem.text.trim(),
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Prijava problema je poslata.')));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Greška: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Prijavi problem')),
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
            TextFormField(controller: model, decoration: fieldDec('Model klime'), validator: requiredVal),
            const SizedBox(height: 12),
            TextFormField(controller: serial, decoration: fieldDec('Serijski broj (opciono)')),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: size,
              decoration: fieldDec('Veličina klime'),
              items: const ['12', '18', '24'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (v) => setState(() => size = v ?? '12'),
            ),
            const SizedBox(height: 12),
            TextFormField(controller: problem, decoration: fieldDec('Opis problema'), maxLines: 4, validator: requiredVal),
            const SizedBox(height: 12),
            FilledButton(onPressed: submit, child: const Text('Pošalji prijavu')),
          ],
        ),
      ),
    );
  }
}
