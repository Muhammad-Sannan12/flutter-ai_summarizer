// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'screens/splash/splash_screen.dart';
import 'screens/onboarding/onboarding_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/create_summary/create_summary_screen.dart';
import 'screens/processing/processing_screen.dart';
import 'screens/summary_result/summary_result_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NoteAI',
      theme: AppTheme.lightTheme,
      home: const SplashScreen(),
      debugShowCheckedModeBanner: false,
      routes: {
        '/splash': (context) => const SplashScreen(),
        '/onboarding': (context) => const OnboardingScreen(),
        '/home': (context) => const HomeScreen(),
        '/create_summary': (context) => const CreateSummaryScreen(),
      },
      onGenerateRoute: (settings) {
        // Handle routes with arguments
        if (settings.name == '/summary_result') {
          final args = settings.arguments as dynamic;
          if (args is GeneratedSummary) {
            return MaterialPageRoute(
              builder: (context) => SummaryResultScreen(summary: args),
            );
          }
        }
        return null;
      },
    );
  }
}
