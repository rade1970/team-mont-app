
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../services/socket_service.dart';

class TrackingScreen extends StatefulWidget {
  const TrackingScreen({super.key});

  @override
  State<TrackingScreen> createState() => _TrackingScreenState();
}

class _TrackingScreenState extends State<TrackingScreen> {
  final roomController = TextEditingController(text: 'demo-room-1');
  final socket = TrackingSocketService();
  String mode = 'client';
  String log = 'Nema aktivnosti.';
  Position? currentPosition;

  Future<void> connect() async {
    socket.connect('https://YOUR_VPS_DOMAIN_OR_IP', roomId: roomController.text.trim());
    socket.onLocation((data) {
      setState(() {
        log = 'Primljena lokacija: ${data.toString()}';
      });
    });
    setState(() => log = 'Povezano na room ${roomController.text.trim()}');
  }

  Future<void> sendCurrentLocation() async {
    final permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
      setState(() => log = 'Lokacija nije dozvoljena.');
      return;
    }
    final pos = await Geolocator.getCurrentPosition();
    currentPosition = pos;
    socket.sendLocation(roomId: roomController.text.trim(), lat: pos.latitude, lng: pos.longitude);
    setState(() => log = 'Poslata lokacija: ${pos.latitude}, ${pos.longitude}');
  }

  @override
  void dispose() {
    socket.dispose();
    roomController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Praćenje uživo')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text('Ovo je osnovna socket osnova za live tracking. Produkcija treba da poveže room id sa konkretnim zahtevom i map prikazom.'),
            ),
          ),
          const SizedBox(height: 12),
          TextField(controller: roomController, decoration: const InputDecoration(labelText: 'Tracking room ID')),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: mode,
            items: const [
              DropdownMenuItem(value: 'client', child: Text('Klijent')),
              DropdownMenuItem(value: 'admin', child: Text('Admin / Serviser')),
            ],
            onChanged: (v) => setState(() => mode = v ?? 'client'),
            decoration: const InputDecoration(labelText: 'Režim'),
          ),
          const SizedBox(height: 12),
          FilledButton(onPressed: connect, child: const Text('Poveži socket')),
          const SizedBox(height: 12),
          if (mode == 'admin')
            FilledButton(onPressed: sendCurrentLocation, child: const Text('Pošalji moju lokaciju')),
          const SizedBox(height: 12),
          Card(child: Padding(padding: const EdgeInsets.all(16), child: Text(log))),
        ],
      ),
    );
  }
}
