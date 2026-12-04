import 'package:shared_preferences/shared_preferences.dart';

class SettingsService {
  static const _businessNameKey = 'business_name';
  static const _isOnboardedKey = 'is_onboarded';
  static const _darkModeKey = 'dark_mode';
  static const _creditSalesKey = 'credit_sales_enabled';

  /// Credit sales are ON until the owner turns them off, so upgrading the
  /// app never makes an existing feature quietly disappear. This is the
  /// only place to change that default.
  static const defaultCreditSalesEnabled = true;

  final SharedPreferences _prefs;

  SettingsService(this._prefs);

  String get businessName =>
      _prefs.getString(_businessNameKey) ?? 'My Business';

  bool get isOnboarded => _prefs.getBool(_isOnboardedKey) ?? false;

  bool get darkMode => _prefs.getBool(_darkModeKey) ?? false;

  bool get creditSalesEnabled =>
      _prefs.getBool(_creditSalesKey) ?? defaultCreditSalesEnabled;

  Future<void> saveBusinessName(String name) async {
    await _prefs.setString(_businessNameKey, name);
  }

  Future<void> completeOnboarding() async {
    await _prefs.setBool(_isOnboardedKey, true);
  }

  Future<void> saveDarkMode(bool enabled) async {
    await _prefs.setBool(_darkModeKey, enabled);
  }

  Future<void> saveCreditSalesEnabled(bool enabled) async {
    await _prefs.setBool(_creditSalesKey, enabled);
  }
}