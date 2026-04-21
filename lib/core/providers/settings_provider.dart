import 'package:bizledger/core/services/settings_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('Must be overridden in main.dart');
});

final settingsServiceProvider = Provider<SettingsService>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return SettingsService(prefs);
});

final businessNameProvider = Provider<String>((ref) {
  return ref.watch(settingsServiceProvider).businessName;
});

final isOnboardedProvider = Provider<bool>((ref) {
  return ref.watch(settingsServiceProvider).isOnboarded;
});