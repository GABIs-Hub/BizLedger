import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bizledger/core/navigation/shell_navigation.dart';
import 'package:bizledger/shared/widgets/app_bottom_nav_bar.dart';
import 'package:bizledger/shared/widgets/app_route_leading.dart';
import 'package:bizledger/shared/widgets/main_shell.dart';

/// A stand-in for a real tab screen. The real ones need a database; the
/// navigation behaviour under test does not.
class _StubTab extends StatelessWidget {
  const _StubTab(this.name);

  final String name;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('$name root'),
        leading: const AppRouteLeading(hasDrawer: true),
      ),
      body: Column(
        children: [
          ElevatedButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => _Section('$name section'),
              ),
            ),
            child: const Text('open section'),
          ),
          // Opens two drawer-style sections back to back, the way two
          // consecutive drawer taps would.
          Consumer(
            builder: (context, ref, _) => ElevatedButton(
              onPressed: () {
                ref.openShellSection(
                  MaterialPageRoute<void>(
                    builder: (_) => _Section('A section'),
                  ),
                );
                ref.openShellSection(
                  MaterialPageRoute<void>(
                    builder: (_) => _Section('B section'),
                  ),
                );
              },
              child: const Text('open two sections'),
            ),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: const SizedBox(),
    );
  }
}

Widget _app() {
  return const ProviderScope(
    child: MaterialApp(
      home: MainShell(
        // The first-run tour has its own tests; here it would sit on top of
        // the screens under test.
        showTour: false,
        tabRoots: [
          _StubTab('Sales'),
          _StubTab('Dashboard'),
          _StubTab('Profile'),
        ],
      ),
    ),
  );
}

/// A label inside the bottom bar (the stub screens also contain the words
/// "Sales" etc. in their titles, so a plain find.text would be ambiguous).
Finder _tab(String label) {
  return find.descendant(
    of: find.byType(BottomNavigationBar),
    matching: find.text(label),
  );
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

void main() {
  // The app starts on the Dashboard tab (index 1).

  testWidgets('bottom bar stays visible on a pushed screen', (tester) async {
    await tester.pumpWidget(_app());

    await tester.tap(find.text('open section'));
    await tester.pumpAndSettle();

    expect(find.text('Dashboard section'), findsOneWidget);
    expect(find.byType(AppBottomNavBar), findsOneWidget);
  });

  testWidgets('tapping the active tab returns to that tab\'s first screen', (
    tester,
  ) async {
    await tester.pumpWidget(_app());
    await tester.tap(find.text('open section'));
    await tester.pumpAndSettle();

    await tester.tap(_tab('Dashboard'));
    await tester.pumpAndSettle();

    expect(find.text('Dashboard section'), findsNothing);
    expect(find.text('Dashboard root'), findsOneWidget);
  });

  testWidgets('switching tabs preserves each tab\'s own stack', (tester) async {
    await tester.pumpWidget(_app());
    await tester.tap(find.text('open section'));
    await tester.pumpAndSettle();

    await tester.tap(_tab('Sales'));
    await tester.pumpAndSettle();
    expect(find.text('Sales root'), findsOneWidget);
    expect(find.text('Dashboard section'), findsNothing);

    await tester.tap(_tab('Dashboard'));
    await tester.pumpAndSettle();
    expect(find.text('Dashboard section'), findsOneWidget);
  });

  testWidgets('system back pops the pushed screen before leaving the tab', (
    tester,
  ) async {
    await tester.pumpWidget(_app());
    await tester.tap(find.text('open section'));
    await tester.pumpAndSettle();

    await _systemBack(tester);

    expect(find.text('Dashboard section'), findsNothing);
    expect(find.text('Dashboard root'), findsOneWidget);
  });

  testWidgets('system back only affects the visible tab', (tester) async {
    await tester.pumpWidget(_app());
    // Push a screen on the Dashboard tab, then move to Sales and push there.
    await tester.tap(find.text('open section'));
    await tester.pumpAndSettle();
    await tester.tap(_tab('Sales'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('open section'));
    await tester.pumpAndSettle();

    await _systemBack(tester);

    // Sales popped back to its root...
    expect(find.text('Sales root'), findsOneWidget);
    // ...and the hidden Dashboard tab still has its pushed screen.
    await tester.tap(_tab('Dashboard'));
    await tester.pumpAndSettle();
    expect(find.text('Dashboard section'), findsOneWidget);
  });

  testWidgets('drawer sections replace the tab stack instead of stacking', (
    tester,
  ) async {
    await tester.pumpWidget(_app());

    await tester.tap(find.text('open two sections'));
    await tester.pumpAndSettle();
    expect(find.text('B section'), findsOneWidget);

    // One back press is enough: A was replaced by B, not buried under it.
    await _systemBack(tester);
    expect(find.text('Dashboard root'), findsOneWidget);
  });

  testWidgets('menu button opens the shell drawer', (tester) async {
    await tester.pumpWidget(_app());

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();

    expect(find.byType(Drawer), findsOneWidget);
  });

  testWidgets('bottom bar hides while the keyboard is open', (tester) async {
    await tester.pumpWidget(_app());
    expect(find.byType(AppBottomNavBar), findsOneWidget);

    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    addTearDown(tester.view.resetViewInsets);
    await tester.pump();

    expect(find.byType(AppBottomNavBar), findsNothing);
  });
}