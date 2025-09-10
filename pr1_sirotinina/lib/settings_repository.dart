import 'package:shared_preferences/shared_preferences.dart';

class SettingsRepository {
  static const String _themeKey = 'theme';
  static const String _nameKey = 'name';
  static const String _showHintsKey = 'show_hints';

  Future<Map<String, dynamic>> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'isDarkTheme': prefs.getBool(_themeKey) ?? false,
      'userName': prefs.getString(_nameKey) ?? '',
      'showHints': prefs.getBool(_showHintsKey) ?? false,
    };
  }

  Future<void> saveTheme(bool isDarkTheme) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_themeKey, isDarkTheme);
  }

  Future<void> saveName(String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_nameKey, name);
  }

  Future<void> saveShowHints(bool showHints) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_showHintsKey, showHints);
  }
}
