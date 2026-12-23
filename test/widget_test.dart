// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ai_summarizer/main.dart';

void main() {
  testWidgets('App starts with splash screen', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());

    // Verify that the splash screen is displayed with NoteAI text
    expect(find.text('NoteAI'), findsOneWidget);
    expect(find.text('Understand more. Study smarter.'), findsOneWidget);

    // Let SplashScreen finish its scheduled navigation before the test ends.
    await tester.pump(const Duration(milliseconds: 2500));
    await tester.pump();
  });

  testWidgets('Navigation from onboarding to home works', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());

    // Wait for splash to complete and navigate to onboarding
    await tester.pumpAndSettle(const Duration(seconds: 3));

    // Verify onboarding screen is displayed
    expect(find.text('Simplify Your Notes.'), findsOneWidget);

    // Advance through the onboarding pages.
    await tester.tap(find.byType(ElevatedButton).first);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(ElevatedButton).first);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(ElevatedButton).first);
    await tester.pumpAndSettle();

    // Verify home screen is displayed
    expect(find.text('Your study, organized.'), findsOneWidget);
  });
}


