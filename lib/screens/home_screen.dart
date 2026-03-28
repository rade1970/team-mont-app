
import 'package:flutter/material.dart';
import 'install_screen.dart';
import 'service_screen.dart';
import 'register_ac_screen.dart';
import 'report_problem_screen.dart';
import 'company_screen.dart';
import 'admin_login_screen.dart';
import 'tracking_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final items = [
      ('Zakaži ugradnju', Icons.build_circle_outlined, const InstallScreen()),
      ('Zakaži servis', Icons.miscellaneous_services_outlined, const ServiceScreen()),
      ('Registruj klimu', Icons.app_registration_outlined, const RegisterAcScreen()),
      ('Prijavi problem', Icons.report_problem_outlined, const ReportProblemScreen()),
      ('Praćenje uživo', Icons.location_searching_outlined, const TrackingScreen()),
      ('Moji podaci', Icons.business_outlined, const CompanyScreen()),
      ('Admin ulaz', Icons.admin_panel_settings_outlined, const AdminLoginScreen()),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Team Mont Plus')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Card(
            child: Padding(
              padding: EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Servis i ugradnja klima', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                  SizedBox(height: 8),
                  Text('Android aplikacija za korisnike i admin pregled zahteva.'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          ...items.map((e) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => e.$3 as Widget)),
                  icon: Icon(e.$2 as IconData),
                  label: Text(e.$1 as String),
                ),
              )),
        ],
      ),
    );
  }
}
