import 'package:bizledger/core/services/setting_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('Must be overridden in main.dart');
});

final settingsServiceProvider = Provider<SettingsService>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return SettingsService(prefs);
});

/// Holds the current business name as live, watchable state.
class BusinessNameNotifier extends StateNotifier<String> {
  final SettingsService _settingsService;

  BusinessNameNotifier(this._settingsService)
    : super(_settingsService.businessName);

  Future<void> updateName(String newName) async {
    await _settingsService.saveBusinessName(newName);
    state = newName;
  }
}

final businessNameProvider =
    StateNotifierProvider<BusinessNameNotifier, String>((ref) {
      final settingsService = ref.watch(settingsServiceProvider);
      return BusinessNameNotifier(settingsService);
    });

final isOnboardedProvider = Provider<bool>((ref) {
  return ref.watch(settingsServiceProvider).isOnboarded;
});
