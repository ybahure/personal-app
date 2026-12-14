import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../services/storage_service.dart';

class ThemeProvider extends ChangeNotifier {
  final StorageService _storage;
  late ThemeMode _themeMode;
  late Color _accentColor;

  ThemeProvider(this._storage) {
    _themeMode = _storage.isDarkMode ? ThemeMode.dark : ThemeMode.light;
    final storedAccent = _storage.accentColorValue;
    _accentColor = storedAccent != null
        ? Color(storedAccent)
        : AppColors.accentPresets.first.color;
  }

  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;
  Color get accentColor => _accentColor;

  Future<void> toggleTheme() async {
    _themeMode = isDarkMode ? ThemeMode.light : ThemeMode.dark;
    await _storage.setDarkMode(isDarkMode);
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    await _storage.setDarkMode(mode == ThemeMode.dark);
    notifyListeners();
  }

  Future<void> setAccentColor(Color color) async {
    _accentColor = color;
    await _storage.setAccentColorValue(color.toARGB32());
    notifyListeners();
  }
}
