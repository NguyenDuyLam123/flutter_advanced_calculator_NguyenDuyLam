import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const _historyKey = "calc_history_v2";
  static const _themeKey = "theme_mode_v2";
  static const _precisionKey = "precision_v2";
  static const _angleModeKey = "angle_mode_v2";
  static const _memoryKey = "memory_v2";
  static const _modeKey = "calc_mode_v2";
  static const _historySizeKey = "history_size_v2";

  static Future<void> saveHistory(List<String> history) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_historyKey, history);
  }

  static Future<List<String>> loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_historyKey) ?? <String>[];
  }

  static Future<void> saveTheme(String mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeKey, mode);
  }
  static Future<String> loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_themeKey) ?? "system";
  }

  static Future<void> savePrecision(int p) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_precisionKey, p);
  }
  static Future<int> loadPrecision() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_precisionKey) ?? 6;
  }

  static Future<void> saveAngleMode(String v) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_angleModeKey, v);
  }
  static Future<String> loadAngleMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_angleModeKey) ?? "deg";
  }

  static Future<void> saveMemory(String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_memoryKey, value);
  }
  static Future<String> loadMemory() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_memoryKey) ?? "0";
  }

  static Future<void> saveMode(String mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_modeKey, mode);
  }
  static Future<String> loadMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_modeKey) ?? "basic";
  }

  static Future<void> saveHistorySize(int n) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_historySizeKey, n);
  }
  static Future<int> loadHistorySize() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_historySizeKey) ?? 50;
  }
}
