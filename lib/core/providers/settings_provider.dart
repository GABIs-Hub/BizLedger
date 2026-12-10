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

/// Whether the owner has Credit sales switched on. Watched by New Sale (to
/// lock or unlock the Credit chip) and edited from the Profile screen.
class CreditSalesNotifier extends StateNotifier<bool> {
  final SettingsService _settingsService;

  CreditSalesNotifier(this._settingsService)
    : super(_settingsService.creditSalesEnabled);

  Future<void> setEnabled(bool enabled) async {
    await _settingsService.saveCreditSalesEnabled(enabled);
    state = enabled;
  }
}

final creditSalesEnabledProvider =
    StateNotifierProvider<CreditSalesNotifier, bool>((ref) {
      return CreditSalesNotifier(ref.watch(settingsServiceProvider));
    });

/// Whether the first-run tour has been shown. The shell reads this once to
/// decide whether to show it, and marks it seen however the owner closes it.
class AppTourNotifier extends StateNotifier<bool> {
  final SettingsService _settingsService;

  AppTourNotifier(this._settingsService) : super(_settingsService.appTourSeen);

  Future<void> markSeen() async {
    await _settingsService.saveAppTourSeen(true);
    state = true;
  }
}

final appTourSeenProvider = StateNotifierProvider<AppTourNotifier, bool>((ref) {
  return AppTourNotifier(ref.watch(settingsServiceProvider));
});

/// Privacy mode: whether money totals and records are currently blurred.
/// Read by `PrivateAmount` (which does the blurring) and changed from the
/// Dashboard's eye button or the switch on the Profile screen.
class PrivacyModeNotifier extends StateNotifier<bool> {
  final SettingsService _settingsService;

  PrivacyModeNotifier(this._settingsService)
    : super(_settingsService.hideAmounts);

  Future<void> setHidden(bool hidden) async {
    await _settingsService.saveHideAmounts(hidden);
    state = hidden;
  }

  Future<void> toggle() => setHidden(!state);
}

final privacyModeProvider = StateNotifierProvider<PrivacyModeNotifier, bool>((
  ref,
) {
  return PrivacyModeNotifier(ref.watch(settingsServiceProvider));
});

final isOnboardedProvider = Provider<bool>((ref) {
  return ref.watch(settingsServiceProvider).isOnboarded;
});