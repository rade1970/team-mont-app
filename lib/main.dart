
import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const TeamMontPlusApp());
}

class TeamMontPlusApp extends StatelessWidget {
  const TeamMontPlusApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Team Mont Plus',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF135AA4),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}
