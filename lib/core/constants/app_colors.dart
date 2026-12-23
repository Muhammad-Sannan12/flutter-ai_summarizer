// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';

/// Centralized color constants for the NoteAI application.
/// All colors used throughout the app should reference these constants
/// to ensure consistency and ease of theme updates.
class AppColors {
  // Private constructor to prevent instantiation
  AppColors._();

  // Primary color - main brand color for buttons, highlights, etc.
  static const Color primary = Color(0xFF5146E5);

  // Background color - used for main app background
  static const Color background = Color(0xFFF6F7FB);

  // Surface color - used for cards, containers, etc.
  static const Color surface = Color(0xFFFFFFFF);

  // Main text color - primary text throughout the app
  static const Color mainText = Color(0xFF171A2B);

  // Secondary text color - secondary text, hints, etc.
  static const Color secondaryText = Color(0xFF6B7280);

  // Success color - for success messages, checkmarks, etc.
  static const Color success = Color(0xFF16A34A);

  // Error color - for error messages, warnings, etc.
  static const Color error = Color(0xFFDC2626);

  static const Color softPrimary = Color(0xFFEEF0FF);
  static const Color border = Color(0xFFE7E9F2);
  static const Color warm = Color(0xFFFFF7ED);
}
