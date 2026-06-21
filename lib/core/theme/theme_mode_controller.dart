import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final StateNotifierProvider<ThemeModeController, ThemeMode>
    themeModeControllerProvider =
    StateNotifierProvider<ThemeModeController, ThemeMode>((ref) {
  return ThemeModeController();
});

class ThemeModeController extends StateNotifier<ThemeMode> {
  ThemeModeController() : super(ThemeMode.dark);

  static const String _themeModeKey = 'app_theme_mode';

  bool _isLoaded = false;

  Future<void> loadThemeMode() async {
    if (_isLoaded) {
      return;
    }

    final SharedPreferences preferences = await SharedPreferences.getInstance();
    state = _themeModeFromValue(preferences.getString(_themeModeKey));
    _isLoaded = true;
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (state == mode) {
      _isLoaded = true;
      return;
    }

    state = mode;
    _isLoaded = true;

    final SharedPreferences preferences = await SharedPreferences.getInstance();
    await preferences.setString(_themeModeKey, _valueFromThemeMode(mode));
  }

  static ThemeMode _themeModeFromValue(String? value) {
    switch (value) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.dark;
    }
  }

  static String _valueFromThemeMode(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'light';
      case ThemeMode.dark:
        return 'dark';
      case ThemeMode.system:
        return 'dark';
    }
  }
}
