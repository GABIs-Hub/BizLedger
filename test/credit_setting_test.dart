import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bizledger/core/providers/settings_provider.dart';
import 'package:bizledger/core/services/setting_service.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  /// A fresh provider container, as the app creates at launch, reading
  /// whatever is currently saved in SharedPreferences.
  Future<ProviderContainer> launchApp() async {
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(container.dispose);
    return container;
  }

  group('SettingsService', () {
    test('credit sales are on until the owner turns them off', () async {
      final service = SettingsService(await SharedPreferences.getInstance());

      expect(SettingsService.defaultCreditSalesEnabled, isTrue);
      expect(service.creditSalesEnabled, isTrue);
    });

    test('remembers the owner\'s choice', () async {
      final service = SettingsService(await SharedPreferences.getInstance());

      await service.saveCreditSalesEnabled(false);
      expect(service.creditSalesEnabled, isFalse);

      await service.saveCreditSalesEnabled(true);
      expect(service.creditSalesEnabled, isTrue);
    });

    test('a saved choice wins over the default', () async {
      SharedPreferences.setMockInitialValues({'credit_sales_enabled': false});
      final service = SettingsService(await SharedPreferences.getInstance());

      expect(service.creditSalesEnabled, isFalse);
    });

    test('does not disturb the other settings', () async {
      final service = SettingsService(await SharedPreferences.getInstance());
      await service.saveBusinessName('Ada Stores');
      await service.saveDarkMode(true);

      await service.saveCreditSalesEnabled(false);

      expect(service.businessName, 'Ada Stores');
      expect(service.darkMode, isTrue);
    });
  });

  group('creditSalesEnabledProvider', () {
    test('starts on for a new install', () async {
      final container = await launchApp();

      expect(container.read(creditSalesEnabledProvider), isTrue);
    });

    test('turning it off updates the state and is saved', () async {
      final container = await launchApp();

      await container.read(creditSalesEnabledProvider.notifier).setEnabled(false);

      expect(container.read(creditSalesEnabledProvider), isFalse);
      expect(
        container.read(settingsServiceProvider).creditSalesEnabled,
        isFalse,
      );
    });

    test('the choice survives relaunching the app', () async {
      final firstLaunch = await launchApp();
      await firstLaunch
          .read(creditSalesEnabledProvider.notifier)
          .setEnabled(false);

      final secondLaunch = await launchApp();

      expect(secondLaunch.read(creditSalesEnabledProvider), isFalse);
    });

    test('notifies listeners when the owner flips it', () async {
      final container = await launchApp();
      final seen = <bool>[];
      container.listen<bool>(
        creditSalesEnabledProvider,
        (previous, next) => seen.add(next),
      );

      final notifier = container.read(creditSalesEnabledProvider.notifier);
      await notifier.setEnabled(false);
      await notifier.setEnabled(true);

      expect(seen, [false, true]);
    });
  });
}