// lib/services/theme_service.dart

import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

class ThemeService extends ChangeNotifier {
  static const String _themeKey = 'theme_mode';
  late Box _settingsBox;

  ThemeMode _currentThemeMode = ThemeMode.system;

  ThemeMode get currentThemeMode => _currentThemeMode;

  bool get isDarkMode => _currentThemeMode == ThemeMode.dark;
  bool get isLightMode => _currentThemeMode == ThemeMode.light;
  bool get isSystemMode => _currentThemeMode == ThemeMode.system;

  /// Initializes the service by opening the settings box
  /// and loading the saved theme preference.
  Future<void> initialize() async {
    _settingsBox = Hive.box('settings');

    // Read the saved theme index from the Hive box
    // Use .get() which is synchronous and fast
    final themeIndex = _settingsBox.get(_themeKey) as int?;

    if (themeIndex != null && themeIndex < ThemeMode.values.length) {
      _currentThemeMode = ThemeMode.values[themeIndex];
    }

    // No need to notify listeners here, as it's set before the app builds
  }

  /// Sets the new theme mode and saves it to the Hive box.
  void setThemeMode(ThemeMode themeMode) {
    if (_currentThemeMode == themeMode) return;

    _currentThemeMode = themeMode;

    // Save the new theme index to the Hive box
    // .put() is also synchronous and very fast
    _settingsBox.put(_themeKey, themeMode.index);

    notifyListeners();
  }

  /// Toggles the theme between light and dark mode.
  void toggleTheme() {
    final newThemeMode = _currentThemeMode == ThemeMode.light
        ? ThemeMode.dark
        : ThemeMode.light;
    setThemeMode(newThemeMode);
  }
}


