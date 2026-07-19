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
///
/// This used to be `Provider<String>((ref) => ref.watch(settingsServiceProvider).businessName)`.
/// That worked fine as long as nothing ever changed the name while the
/// app was running — which was true right up until this Profile screen.
/// SharedPreferences doesn't notify Riverpod when its value changes on
/// disk, and a plain Provider only recomputes when something it
/// `ref.watch`es changes — `settingsServiceProvider` itself never does.
/// So saving a new name would persist correctly, but the Dashboard
/// header and Drawer (both kept alive by the IndexedStack shell) would
/// silently keep showing the old name until a full app restart.
///
/// A StateNotifier fixes this: `updateName()` writes to disk AND updates
/// live state, so every widget watching `businessNameProvider` rebuilds
/// immediately, wherever it's mounted.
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