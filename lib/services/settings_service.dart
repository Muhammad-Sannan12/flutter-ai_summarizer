// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsService extends ChangeNotifier {
  SettingsService._();

  static final SettingsService instance = SettingsService._();

  static const _themeKey = 'theme';
  static const _lengthKey = 'defaultLength';
  static const _styleKey = 'outputStyle';
  static const _languageKey = 'language';
  static const _fontSizeKey = 'fontSize';

  SharedPreferences? _preferences;
  String theme = 'Light';
  String defaultLength = 'Medium';
  String outputStyle = 'Bullets';
  String language = 'English';
  String fontSize = 'Medium';

  double get fontSizeScale => switch (fontSize) {
        'Small' => 0.9,
        'Large' => 1.1,
        _ => 1.0,
      };

  ThemeMode get themeMode => switch (theme) {
        'Dark' => ThemeMode.dark,
        'System' => ThemeMode.system,
        _ => ThemeMode.light,
      };

  Future<void> load() async {
    _preferences = await SharedPreferences.getInstance();
    theme = _preferences!.getString(_themeKey) ?? 'Light';
    defaultLength = _preferences!.getString(_lengthKey) ?? 'Medium';
    outputStyle = _preferences!.getString(_styleKey) ?? 'Bullets';
    language = _preferences!.getString(_languageKey) ?? 'English';
    fontSize = _preferences!.getString(_fontSizeKey) ?? 'Medium';
  }

  Future<void> setTheme(String value) async {
    theme = value;
    notifyListeners();
    await _preferences?.setString(_themeKey, value);
  }

  Future<void> setDefaultLength(String value) async {
    defaultLength = value;
    notifyListeners();
    await _preferences?.setString(_lengthKey, value);
  }

  Future<void> setOutputStyle(String value) async {
    outputStyle = value;
    notifyListeners();
    await _preferences?.setString(_styleKey, value);
  }

  Future<void> setLanguage(String value) async {
    language = value;
    notifyListeners();
    await _preferences?.setString(_languageKey, value);
  }

  Future<void> setFontSize(String value) async {
    fontSize = value;
    notifyListeners();
    await _preferences?.setString(_fontSizeKey, value);
  }

  Future<void> reset() async {
    theme = 'Light';
    defaultLength = 'Medium';
    outputStyle = 'Bullets';
    language = 'English';
    fontSize = 'Medium';
    notifyListeners();
    await Future.wait([
      _preferences?.setString(_themeKey, theme) ?? Future.value(true),
      _preferences?.setString(_lengthKey, defaultLength) ?? Future.value(true),
      _preferences?.setString(_styleKey, outputStyle) ?? Future.value(true),
      _preferences?.setString(_languageKey, language) ?? Future.value(true),
      _preferences?.setString(_fontSizeKey, fontSize) ?? Future.value(true),
    ]);
  }
}
