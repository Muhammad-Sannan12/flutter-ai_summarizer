// ignore_for_file: deprecated_member_use

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ai_summarizer/services/settings_service.dart';

void main() {
  test('persists and resets application preferences', () async {
    SharedPreferences.setMockInitialValues({});
    final settings = SettingsService.instance;
    await settings.load();

    await settings.setTheme('Dark');
    await settings.setDefaultLength('Detailed');
    await settings.setOutputStyle('Takeaways');
    await settings.setLanguage('Urdu');

    expect(settings.themeMode, ThemeMode.dark);
    expect(settings.defaultLength, 'Detailed');
    expect(settings.outputStyle, 'Takeaways');
    expect(settings.language, 'Urdu');

    await settings.reset();
    expect(settings.theme, 'Light');
    expect(settings.defaultLength, 'Medium');
    expect(settings.outputStyle, 'Bullets');
    expect(settings.language, 'English');
  });
}
