import 'package:shared_preferences/shared_preferences.dart';

class SettingsService {
  static const _businessNameKey = 'business_name';
  static const _isOnboardedKey = 'is_onboarded';
  static const _darkModeKey = 'dark_mode';

  final SharedPreferences _prefs;

  SettingsService(this._prefs);

  String get businessName =>
      _prefs.getString(_businessNameKey) ?? 'My Business';

  bool get isOnboarded => _prefs.getBool(_isOnboardedKey) ?? false;

  bool get darkMode => _prefs.getBool(_darkModeKey) ?? false;

  Future<void> saveBusinessName(String name) async {
    await _prefs.setString(_businessNameKey, name);
  }

  Future<void> completeOnboarding() async {
    await _prefs.setBool(_isOnboardedKey, true);
  }

  Future<void> saveDarkMode(bool enabled) async {
    await _prefs.setBool(_darkModeKey, enabled);
  }
}
