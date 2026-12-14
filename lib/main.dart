// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'screens/splash/splash_screen.dart';
import 'screens/onboarding/onboarding_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/create_summary/create_summary_screen.dart';
import 'screens/processing/processing_screen.dart';
import 'screens/summary_result/summary_result_screen.dart';
import 'screens/my_library/my_library_screen.dart';
import 'screens/settings/settings_screen.dart';
import 'screens/save_confirmation/save_confirmation_screen.dart';
import 'screens/empty_library/empty_library_screen.dart';
import 'screens/error/error_screen.dart';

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
        '/my_library': (context) => const MyLibraryScreen(),
        '/settings': (context) => const SettingsScreen(),
        '/empty_library': (context) => const EmptyLibraryScreen(),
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
        if (settings.name == '/save_confirmation') {
          final args = settings.arguments as dynamic;
          if (args is GeneratedSummary) {
            return MaterialPageRoute(
              builder: (context) => SaveConfirmationScreen(summary: args),
            );
          }
        }
        if (settings.name == '/error') {
          final args = settings.arguments as Map<String, dynamic>;
          return MaterialPageRoute(
            builder: (context) => ErrorScreen(
              inputText: args['inputText'] ?? '',
              summaryLength: args['summaryLength'] ?? 'Medium',
              onRetry: args['onRetry'] ?? () {},
            ),
          );
        }
        return null;
      },
    );
  }
}
