import 'package:bizledger/core/providers/settings_provider.dart';
import 'package:bizledger/core/services/setting_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AppearanceNotifier extends StateNotifier<ThemeMode> {
  final SettingsService _settingsService;

  AppearanceNotifier(this._settingsService)
    : super(_settingsService.darkMode ? ThemeMode.dark : ThemeMode.light);

  Future<void> setDarkMode(bool enabled) async {
    await _settingsService.saveDarkMode(enabled);
    state = enabled ? ThemeMode.dark : ThemeMode.light;
  }
}

final themeModeProvider = StateNotifierProvider<AppearanceNotifier, ThemeMode>(
  (ref) => AppearanceNotifier(ref.watch(settingsServiceProvider)),
);
