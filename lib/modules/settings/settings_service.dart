import 'package:shared_preferences/shared_preferences.dart';
import 'settings_model.dart';

class SettingsService {
  static const String _keyNotifications = 'notifications_enabled';
  static const String _keyDarkMode = 'dark_mode';
  static const String _keyLanguage = 'language';

  Future<SettingsModel> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    
    return SettingsModel(
      notificationsEnabled: prefs.getBool(_keyNotifications) ?? true,
      darkMode: prefs.getBool(_keyDarkMode) ?? false,
      language: prefs.getString(_keyLanguage) ?? 'en',
    );
  }

  Future<void> saveSettings(SettingsModel settings) async {
    final prefs = await SharedPreferences.getInstance();
    
    await prefs.setBool(_keyNotifications, settings.notificationsEnabled);
    await prefs.setBool(_keyDarkMode, settings.darkMode);
    await prefs.setString(_keyLanguage, settings.language);
  }

  Future<void> updateNotifications(bool enabled) async {
    final settings = await loadSettings();
    await saveSettings(settings.copyWith(notificationsEnabled: enabled));
  }

  Future<void> updateDarkMode(bool enabled) async {
    final settings = await loadSettings();
    await saveSettings(settings.copyWith(darkMode: enabled));
  }

  Future<void> updateLanguage(String language) async {
    final settings = await loadSettings();
    await saveSettings(settings.copyWith(language: language));
  }
}






