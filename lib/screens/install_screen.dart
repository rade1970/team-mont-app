
import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../widgets/price_card.dart';
import '_form_helper.dart';

const installPrices = {'12': 15500.0, '18': 18000.0, '24': 21000.0};

class InstallScreen extends StatefulWidget {
  const InstallScreen({super.key});

  @override
  State<InstallScreen> createState() => _InstallScreenState();
}

class _InstallScreenState extends State<InstallScreen> {
  final formKey = GlobalKey<FormState>();
  final fullName = TextEditingController();
  final phone = TextEditingController();
  final address = TextEditingController();
  final model = TextEditingController();
  String size = '12';
  String payment = 'Keš';
  bool urgent = false;
  DateTime? selectedDateTime;

  double get total {
    final base = installPrices[size] ?? 0;
    return urgent ? base * 1.15 : base;
  }

  Future<void> pickDateTime() async {
    final d = await showDatePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      initialDate: DateTime.now(),
    );
    if (d == null || !mounted) return;
    final t = await showTimePicker(context: context, initialTime: TimeOfDay.now());
    if (t == null) return;
    setState(() => selectedDateTime = DateTime(d.year, d.month, d.day, t.hour, t.minute));
  }

  Future<void> submit() async {
    if (!formKey.currentState!.validate()) return;
    if (selectedDateTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Izaberi termin.')));
      return;
    }
    try {
      await ApiService.post('requests/install', {
        'fullName': fullName.text.trim(),
        'phone': phone.text.trim(),
        'address': address.text.trim(),
        'model': model.text.trim(),
        'size': size,
        'paymentMethod': payment,
        'urgent': urgent,
        'scheduledAt': selectedDateTime!.toIso8601String(),
      });
      if (!mounted) return;
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Uspešno'),
          content: Text('Zahtev je poslat. Konačna cena je ${total.toStringAsFixed(0)} din.'),
          actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('U redu'))],
        ),
      );
      formKey.currentState!.reset();
      setState(() {
        size = '12';
        payment = 'Keš';
        urgent = false;
        selectedDateTime = null;
      });
      fullName.clear(); phone.clear(); address.clear(); model.clear();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Greška: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Zakaži ugradnju')),
      body: Form(
        key: formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(controller: fullName, decoration: fieldDec('Ime i prezime'), validator: requiredVal),
            const SizedBox(height: 12),
            TextFormField(controller: phone, decoration: fieldDec('Broj telefona'), validator: requiredVal),
            const SizedBox(height: 12),
            TextFormField(controller: address, decoration: fieldDec('Adresa ili lokacija'), validator: requiredVal),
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
            DropdownButtonFormField<String>(
              value: payment,
              decoration: fieldDec('Način plaćanja'),
              items: const ['Keš', 'Prenos na račun', 'Karticom'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (v) => setState(() => payment = v ?? 'Keš'),
            ),
            const SizedBox(height: 12),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: urgent,
              onChanged: (v) => setState(() => urgent = v ?? false),
              title: const Text('Hitna ugradnja'),
              subtitle: const Text('Cena se uvećava za 15%'),
            ),
            OutlinedButton.icon(
              onPressed: pickDateTime,
              icon: const Icon(Icons.calendar_month),
              label: Text(selectedDateTime == null ? 'Izaberi datum i vreme' : selectedDateTime.toString()),
            ),
            const SizedBox(height: 12),
            PriceCard(title: 'Konačna cena', amount: total),
            const SizedBox(height: 12),
            FilledButton(onPressed: submit, child: const Text('Pošalji zahtev')),
          ],
        ),
      ),
    );
  }
}
