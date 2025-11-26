import 'package:flutter/material.dart';
import '../services/storage_service.dart';

class ThemeProvider extends ChangeNotifier {
  ThemeMode themeMode = ThemeMode.system;
  ThemeProvider() { _load(); }
  Future<void> _load() async {
    final s = await StorageService.loadTheme();
    if (s == 'light') themeMode = ThemeMode.light;
    else if (s == 'dark') themeMode = ThemeMode.dark;
    else themeMode = ThemeMode.system;
    notifyListeners();
  }
  Future<void> setTheme(ThemeMode mode) async {
    themeMode = mode;
    await StorageService.saveTheme(mode == ThemeMode.light ? 'light' : mode == ThemeMode.dark ? 'dark' : 'system');
    notifyListeners();
  }
}
