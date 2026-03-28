
import 'package:flutter/material.dart';
import '../models/service_request.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';
import 'admin_login_screen.dart';

class AdminPanelScreen extends StatefulWidget {
  const AdminPanelScreen({super.key});

  @override
  State<AdminPanelScreen> createState() => _AdminPanelScreenState();
}

class _AdminPanelScreenState extends State<AdminPanelScreen> {
  late Future<List<ServiceRequest>> future;
  final statuses = ['Primljeno', 'Potvrđeno', 'U dolasku', 'Završeno', 'Registrovano'];

  @override
  void initState() {
    super.initState();
    future = _load();
  }

  Future<List<ServiceRequest>> _load() async {
    final token = await StorageService.getAdminToken();
    if (token == null) return [];
    final raw = await ApiService.getAdminRequests(token);
    return raw.map((e) => ServiceRequest.fromJson(e)).toList();
  }

  Future<void> refresh() async {
    setState(() => future = _load());
  }

  Future<void> logout() async {
    await StorageService.clearAdminToken();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const AdminLoginScreen()), (r) => false);
  }

  Future<void> updateStatus(int id, String status) async {
    final token = await StorageService.getAdminToken();
    if (token == null) return;
    await ApiService.updateStatus(token, id, status);
    refresh();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin panel'),
        actions: [
          IconButton(onPressed: refresh, icon: const Icon(Icons.refresh)),
          IconButton(onPressed: logout, icon: const Icon(Icons.logout)),
        ],
      ),
      body: FutureBuilder<List<ServiceRequest>>(
        future: future,
        builder: (context, snapshot) {
          final items = snapshot.data ?? [];
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (items.isEmpty) return const Center(child: Text('Nema zahteva.'));
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: items.length,
            itemBuilder: (_, index) {
              final item = items[index];
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.type, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                      const SizedBox(height: 8),
                      Text(item.fullName),
                      Text(item.phone),
                      Text(item.address),
                      if (item.model.isNotEmpty) Text('Model: ${item.model}'),
                      if (item.size.isNotEmpty) Text('Veličina: ${item.size}'),
                      if (item.paymentMethod != null && item.paymentMethod!.isNotEmpty) Text('Plaćanje: ${item.paymentMethod}'),
                      if (item.scheduledAt != null) Text('Termin: ${item.scheduledAt}'),
                      if (item.issueDescription != null) Text('Problem: ${item.issueDescription}'),
                      if (item.serialNumber != null && item.serialNumber!.isNotEmpty) Text('Serijski broj: ${item.serialNumber}'),
                      if (item.price > 0) Text('Cena: ${item.price.toStringAsFixed(0)} din'),
                      const SizedBox(height: 10),
                      DropdownButtonFormField<String>(
                        value: statuses.contains(item.status) ? item.status : statuses.first,
                        items: statuses.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                        onChanged: (v) {
                          if (v != null) updateStatus(item.id, v);
                        },
                        decoration: const InputDecoration(labelText: 'Status'),
                      )
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
