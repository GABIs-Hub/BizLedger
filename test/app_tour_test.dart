import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bizledger/core/providers/settings_provider.dart';
import 'package:bizledger/features/help/screens/help_support_screen.dart';
import 'package:bizledger/features/tour/models/tour_step.dart';
import 'package:bizledger/features/tour/widgets/app_tour_dialog.dart';
import 'package:bizledger/shared/widgets/main_shell.dart';

/// Short, predictable content so the dialog tests don't depend on the real
/// wording.
const _shortTour = [
  TourStep(icon: Icons.looks_one, title: 'First', body: 'First body'),
  TourStep(
    icon: Icons.looks_two,
    title: 'Second',
    body: 'Second body',
    highlights: ['Point A'],
  ),
  TourStep(icon: Icons.looks_3, title: 'Third', body: 'Third body'),
];

Future<void> _openDialog(WidgetTester tester) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: ElevatedButton(
              onPressed: () => showDialog<void>(
                context: context,
                barrierDismissible: false,
                builder: (_) => const AppTourDialog(steps: _shortTour),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

/// Simulates the Android system back button.
Future<void> _systemBack(WidgetTester tester) async {
  final message = const JSONMethodCodec().encodeMethodCall(
    const MethodCall('popRoute'),
  );
  await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
    'flutter/navigation',
    message,
    (_) {},
  );
  await tester.pumpAndSettle();
}

class _Tab extends StatelessWidget {
  const _Tab(this.name);

  final String name;

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: Center(child: Text(name)));
  }
}

void main() {
  group('tour content', () {
    test('has a sensible number of steps', () {
      expect(appTourSteps.length, inInclusiveRange(4, 8));
    });

    test('every step has a title and a body', () {
      for (final step in appTourSteps) {
        expect(step.title.trim(), isNotEmpty);
        expect(step.body.trim(), isNotEmpty);
      }
    });

    test('titles are unique, so no card repeats another', () {
      final titles = appTourSteps.map((s) => s.title).toList();
      expect(titles.toSet().length, titles.length);
    });

    test('highlights are short enough to read at a glance', () {
      for (final step in appTourSteps) {
        for (final highlight in step.highlights) {
          expect(highlight.length, lessThanOrEqualTo(70), reason: highlight);
        }
      }
    });
  });

  group('the "seen" flag', () {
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

    test('is false until the tour has been shown', () async {
      final container = await launchApp();

      expect(container.read(appTourSeenProvider), isFalse);
    });

    test('markSeen updates the state and is saved', () async {
      final container = await launchApp();

      await container.read(appTourSeenProvider.notifier).markSeen();

      expect(container.read(appTourSeenProvider), isTrue);
      expect(container.read(settingsServiceProvider).appTourSeen, isTrue);
    });

    test('survives relaunching the app', () async {
      final firstLaunch = await launchApp();
      await firstLaunch.read(appTourSeenProvider.notifier).markSeen();

      final secondLaunch = await launchApp();

      expect(secondLaunch.read(appTourSeenProvider), isTrue);
    });
  });

  group('AppTourDialog', () {
    testWidgets('starts on the first step with Skip but no Back', (
      tester,
    ) async {
      await _openDialog(tester);

      expect(find.text('Step 1 of 3'), findsOneWidget);
      expect(find.text('First'), findsOneWidget);
      expect(find.text('Skip'), findsOneWidget);
      expect(find.text('Next'), findsOneWidget);
      expect(find.text('Back'), findsNothing);
    });

    testWidgets('Next moves forward and shows that step\'s points', (
      tester,
    ) async {
      await _openDialog(tester);

      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();

      expect(find.text('Step 2 of 3'), findsOneWidget);
      expect(find.text('Second'), findsOneWidget);
      expect(find.text('Point A'), findsOneWidget);
      expect(find.text('Back'), findsOneWidget);
    });

    testWidgets('Back returns to the previous step', (tester) async {
      await _openDialog(tester);
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Back'));
      await tester.pumpAndSettle();

      expect(find.text('Step 1 of 3'), findsOneWidget);
      expect(find.text('First'), findsOneWidget);
    });

    testWidgets('swiping also moves between steps', (tester) async {
      await _openDialog(tester);

      await tester.fling(find.byType(PageView), const Offset(-400, 0), 1000);
      await tester.pumpAndSettle();

      expect(find.text('Step 2 of 3'), findsOneWidget);
    });

    testWidgets('the last step offers Get started and hides Skip', (
      tester,
    ) async {
      await _openDialog(tester);
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();

      expect(find.text('Step 3 of 3'), findsOneWidget);
      expect(find.text('Get started'), findsOneWidget);
      expect(find.text('Skip'), findsNothing);
      expect(find.text('Next'), findsNothing);
    });

    testWidgets('Get started closes the tour', (tester) async {
      await _openDialog(tester);
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Get started'));
      await tester.pumpAndSettle();

      expect(find.byType(AppTourDialog), findsNothing);
    });

    testWidgets('Skip closes the tour from the first step', (tester) async {
      await _openDialog(tester);

      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();

      expect(find.byType(AppTourDialog), findsNothing);
    });

    testWidgets('the Android back button closes it too', (tester) async {
      await _openDialog(tester);

      await _systemBack(tester);

      expect(find.byType(AppTourDialog), findsNothing);
    });

    testWidgets('tapping outside the card does not throw the tour away', (
      tester,
    ) async {
      await _openDialog(tester);

      await tester.tapAt(const Offset(4, 4));
      await tester.pumpAndSettle();

      expect(find.byType(AppTourDialog), findsOneWidget);
    });
  });

  group('MainShell', () {
    Widget launch(SharedPreferences prefs) {
      return ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: const MaterialApp(
          home: MainShell(tabRoots: [_Tab('A'), _Tab('B'), _Tab('C')]),
        ),
      );
    }

    testWidgets('shows the tour on first launch and never again', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = (await tester.runAsync(SharedPreferences.getInstance))!;

      await tester.pumpWidget(launch(prefs));
      await tester.pumpAndSettle();
      expect(find.text('Welcome to BizLedger'), findsOneWidget);

      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();
      expect(find.byType(AppTourDialog), findsNothing);
      expect(prefs.getBool('app_tour_seen'), isTrue);

      // Relaunch: a brand-new shell and providers over the same saved settings.
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(launch(prefs));
      await tester.pumpAndSettle();
      expect(find.byType(AppTourDialog), findsNothing);
    });

    testWidgets('closing it with the Android back button counts as seen', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = (await tester.runAsync(SharedPreferences.getInstance))!;

      await tester.pumpWidget(launch(prefs));
      await tester.pumpAndSettle();
      expect(find.byType(AppTourDialog), findsOneWidget);

      await _systemBack(tester);

      expect(find.byType(AppTourDialog), findsNothing);
      expect(prefs.getBool('app_tour_seen'), isTrue);
    });

    testWidgets('does not show it to someone who has already seen it', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({'app_tour_seen': true});
      final prefs = (await tester.runAsync(SharedPreferences.getInstance))!;

      await tester.pumpWidget(launch(prefs));
      await tester.pumpAndSettle();

      expect(find.byType(AppTourDialog), findsNothing);
    });
  });

  group('HelpSupportScreen', () {
    Widget helpScreen() {
      return const ProviderScope(
        child: MaterialApp(home: HelpSupportScreen()),
      );
    }

    testWidgets('can replay the tour', (tester) async {
      await tester.pumpWidget(helpScreen());

      await tester.tap(find.text('Take the tour'));
      await tester.pumpAndSettle();

      expect(find.byType(AppTourDialog), findsOneWidget);
      expect(find.text('Welcome to BizLedger'), findsOneWidget);
    });

    testWidgets('a question expands to show its answer', (tester) async {
      await tester.pumpWidget(helpScreen());
      expect(find.textContaining('complete the sale'), findsNothing);

      await tester.tap(find.text('How do I record a sale?'));
      await tester.pumpAndSettle();

      expect(find.textContaining('complete the sale'), findsOneWidget);
    });
  });
}