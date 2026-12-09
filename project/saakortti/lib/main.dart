import 'package:flutter/material.dart';

import 'screens/home_screen.dart';

void main() {
  runApp(const SaakorttiApp());
}

class SaakorttiApp extends StatelessWidget {
  const SaakorttiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sääkortti',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
      ),
      home: const HomeScreen(),
    );
  }
}
