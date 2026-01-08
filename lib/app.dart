import 'package:flutter/material.dart';
import 'screens/splash_screen.dart';

class CandidateCrudApp extends StatelessWidget {
  const CandidateCrudApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Candidate CRUD (Refactor)',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true),
      home: const SplashScreen(),
    );
  }
}
