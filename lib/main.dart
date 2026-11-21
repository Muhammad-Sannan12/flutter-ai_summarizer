import 'package:flutter/material.dart';

import 'screens/home_screen.dart';

void main() {
  runApp(const AiSummarizerApp());
}

class AiSummarizerApp extends StatelessWidget {
  const AiSummarizerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AI Summarizer',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF5F6FA),
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF3D5BE3)),
        fontFamily: 'Roboto',
      ),
      home: const HomeScreen(),
    );
  }
}
