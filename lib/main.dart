// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';
import 'core/theme/app_theme.dart';
import 'screens/splash/splash_screen.dart';
import 'screens/onboarding/onboarding_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/create_summary/create_summary_screen.dart';
import 'screens/summary_result/summary_result_screen.dart';
import 'screens/my_library/my_library_screen.dart';
import 'screens/settings/settings_screen.dart';
import 'screens/save_confirmation/save_confirmation_screen.dart';
import 'screens/empty_library/empty_library_screen.dart';
import 'screens/error/error_screen.dart';
import 'models/summary.dart';
import 'core/navigation/app_route_observer.dart';
import 'services/settings_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SettingsService.instance.load();
  if (kIsWeb) {
    databaseFactory = databaseFactoryFfiWeb;
  }
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: SettingsService.instance,
      builder: (context, _) => MaterialApp(
      title: 'NoteAI',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: SettingsService.instance.themeMode,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(SettingsService.instance.fontSizeScale),
        ),
        child: child!,
      ),
      home: const SplashScreen(),
      debugShowCheckedModeBanner: false,
      navigatorObservers: [appRouteObserver],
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
          if (args is Summary) {
            return MaterialPageRoute(
              builder: (context) => SummaryResultScreen(summary: args),
            );
          }
        }
        if (settings.name == '/save_confirmation') {
          final args = settings.arguments as dynamic;
          if (args is Summary) {
            return MaterialPageRoute(
              builder: (context) => SaveConfirmationScreen(summary: args),
            );
          }
        }
        if (settings.name == '/error') {
          final args = settings.arguments as Map<String, dynamic>;
          final retry = args['onRetry'];
          return MaterialPageRoute(
            builder: (context) => ErrorScreen(
              inputText: args['inputText'] ?? '',
              summaryLength: args['summaryLength'] ?? 'Medium',
              onRetry: (errorContext) {
                if (retry is Function) retry(errorContext);
              },
              message: args['message'] as String?,
            ),
          );
        }
        return null;
      },
      ),
    );
  }
}
