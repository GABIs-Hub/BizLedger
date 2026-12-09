import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bizledger/core/providers/settings_provider.dart';
import 'package:bizledger/core/services/setting_service.dart';
import 'package:bizledger/shared/widgets/private_amount.dart';

Future<SharedPreferences> _prefs(
  WidgetTester tester, {
  bool hidden = false,
}) async {
  SharedPreferences.setMockInitialValues({'hide_amounts': hidden});
  return (await tester.runAsync(SharedPreferences.getInstance))!;
}

Future<void> _pump(WidgetTester tester, SharedPreferences prefs) {
  return tester.pumpWidget(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: const MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              PrivacyToggleButton(),
              PrivateAmount(child: Text('₦1,000.00')),
            ],
          ),
        ),
      ),
    ),
  );
}

void main() {
  group('the setting', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    Future<ProviderContainer> launchApp() async {
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(container.dispose);
      return container;
    }

    test('is off for a new install', () async {
      final container = await launchApp();

      expect(container.read(privacyModeProvider), isFalse);
      expect(container.read(settingsServiceProvider).hideAmounts, isFalse);
    });

    test('setHidden updates the state and is saved', () async {
      final container = await launchApp();

      await container.read(privacyModeProvider.notifier).setHidden(true);

      expect(container.read(privacyModeProvider), isTrue);
      expect(container.read(settingsServiceProvider).hideAmounts, isTrue);
    });

    test('toggle flips it each time', () async {
      final container = await launchApp();
      final notifier = container.read(privacyModeProvider.notifier);

      await notifier.toggle();
      expect(container.read(privacyModeProvider), isTrue);
      await notifier.toggle();
      expect(container.read(privacyModeProvider), isFalse);
    });

    test('survives relaunching the app', () async {
      final firstLaunch = await launchApp();
      await firstLaunch.read(privacyModeProvider.notifier).setHidden(true);

      final secondLaunch = await launchApp();

      expect(secondLaunch.read(privacyModeProvider), isTrue);
    });

    test('does not disturb the other settings', () async {
      final prefs = await SharedPreferences.getInstance();
      final service = SettingsService(prefs);
      await service.saveBusinessName('Ada Stores');
      await service.saveCreditSalesEnabled(false);

      await service.saveHideAmounts(true);

      expect(service.businessName, 'Ada Stores');
      expect(service.creditSalesEnabled, isFalse);
    });
  });

  group('PrivateAmount', () {
    testWidgets('leaves the amount sharp while privacy mode is off', (
      tester,
    ) async {
      await _pump(tester, await _prefs(tester));

      expect(find.text('₦1,000.00'), findsOneWidget);
      // No filter layer at all, so amounts cost nothing when not hidden.
      expect(find.byType(ImageFiltered), findsNothing);
    });

    testWidgets('blurs the amount while privacy mode is on', (tester) async {
      await _pump(tester, await _prefs(tester, hidden: true));
      await tester.pumpAndSettle();

      expect(find.byType(ImageFiltered), findsOneWidget);
    });

    testWidgets('does not change the layout when it blurs', (tester) async {
      await _pump(tester, await _prefs(tester));
      final sharpSize = tester.getSize(find.byType(PrivateAmount));

      await tester.tap(find.byType(PrivacyToggleButton));
      await tester.pumpAndSettle();

      expect(tester.getSize(find.byType(PrivateAmount)), sharpSize);
    });

    testWidgets('screen readers hear "Amount hidden", never the number', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await _pump(tester, await _prefs(tester, hidden: true));
      await tester.pumpAndSettle();

      expect(find.bySemanticsLabel('Amount hidden'), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('1,000')), findsNothing);

      semantics.dispose();
    });

    testWidgets('screen readers hear the real amount while it is shown', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await _pump(tester, await _prefs(tester));

      expect(find.bySemanticsLabel(RegExp('1,000')), findsOneWidget);
      expect(find.bySemanticsLabel('Amount hidden'), findsNothing);

      semantics.dispose();
    });

    testWidgets('blurs and unblurs when the eye button is tapped', (
      tester,
    ) async {
      await _pump(tester, await _prefs(tester));

      await tester.tap(find.byType(PrivacyToggleButton));
      await tester.pumpAndSettle();
      expect(find.byType(ImageFiltered), findsOneWidget);

      await tester.tap(find.byType(PrivacyToggleButton));
      await tester.pumpAndSettle();
      expect(find.byType(ImageFiltered), findsNothing);
    });
  });

  group('PrivacyToggleButton', () {
    testWidgets('says what tapping it will do', (tester) async {
      await _pump(tester, await _prefs(tester));
      expect(find.byTooltip('Hide amounts'), findsOneWidget);
      expect(find.byIcon(Icons.visibility_outlined), findsOneWidget);

      await tester.tap(find.byType(PrivacyToggleButton));
      await tester.pumpAndSettle();

      expect(find.byTooltip('Show amounts'), findsOneWidget);
      expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);
    });
  });
}