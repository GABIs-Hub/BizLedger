// lib/shared/widgets/main_shell.dart
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bizledger/core/navigation/shell_navigation.dart';
import 'package:bizledger/core/providers/settings_provider.dart';
import 'package:bizledger/features/dashboard/screens/dashboard_screen.dart';
import 'package:bizledger/features/profile/screens/profile_screen.dart';
import 'package:bizledger/features/sales/screens/sales_screen.dart';
import 'package:bizledger/features/tour/widgets/app_tour_dialog.dart';
import 'package:bizledger/shared/providers/navigation_provider.dart';
import 'package:bizledger/shared/widgets/app_bottom_nav_bar.dart';
import 'package:bizledger/shared/widgets/app_drawer.dart';

/// The app's persistent frame: one [Scaffold] that owns the drawer and the
/// bottom navigation bar, wrapped around three independent tab navigators.
///
/// Screens opened from inside a tab are pushed onto that tab's own
/// [Navigator], not the app's root one, so they render *inside* this frame
/// and the bottom bar never disappears.
///
/// [tabRoots] exists so tests can substitute lightweight stand-ins for the
/// real screens (which need a database). Production code uses the default.
class MainShell extends ConsumerStatefulWidget {
  const MainShell({
    super.key,
    this.tabRoots = const <Widget>[
      SalesScreen(), // Index 0
      DashboardScreen(), // Index 1
      ProfileScreen(), // Index 2
    ],
    this.showTour = true,
  });

  final List<Widget> tabRoots;

  /// Whether to show the first-run tour when the owner has not seen it yet.
  /// Tests turn this off; the app never does.
  final bool showTour;

  @override
  ConsumerState<MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<MainShell> {
  @override
  void initState() {
    super.initState();
    if (widget.showTour) {
      // A dialog cannot be shown while the widget tree is still being built,
      // so wait for the first frame.
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _showTourOnFirstLaunch(),
      );
    }
  }

  /// This is the ONE place that decides when the tour appears: the first
  /// time the shell is on screen after setup. When login arrives, "after
  /// login" is still this same moment, so only this method needs to move.
  Future<void> _showTourOnFirstLaunch() async {
    if (!mounted || ref.read(appTourSeenProvider)) return;
    await showAppTour(context);
    // Skip, Get started and the Android back button all end up here: however
    // it was closed, the owner has now seen it.
    if (!mounted) return;
    await ref.read(appTourSeenProvider.notifier).markSeen();
  }

  @override
  Widget build(BuildContext context) {
    assert(
      widget.tabRoots.length == shellTabCount,
      'MainShell needs exactly $shellTabCount tab roots.',
    );

    final selectedIndex = ref.watch(selectedTabIndexProvider);
    final navigatorKeys = ref.watch(tabNavigatorKeysProvider);
    final scaffoldKey = ref.watch(shellScaffoldKeyProvider);

    return Scaffold(
      key: scaffoldKey,
      // The screens inside the tabs have their own Scaffolds and already
      // resize for the keyboard. If this outer one resized too, the body
      // would shrink twice and leave a gap above the keyboard.
      resizeToAvoidBottomInset: false,
      drawer: const AppDrawer(),
      bottomNavigationBar: const _ShellBottomBar(),
      // IndexedStack keeps all three tabs alive, so switching tabs
      // preserves scroll position, form input and each tab's stack.
      body: IndexedStack(
        index: selectedIndex,
        children: [
          for (var i = 0; i < widget.tabRoots.length; i++)
            _TabNavigator(
              navigatorKey: navigatorKeys[i],
              root: widget.tabRoots[i],
              isActive: i == selectedIndex,
              scaffoldKey: scaffoldKey,
            ),
        ],
      ),
    );
  }
}

/// The bottom bar, hidden while the keyboard is open so it doesn't eat
/// screen space on forms.
///
/// This is its own widget so that only it rebuilds on every frame of the
/// keyboard animation, instead of the whole shell.
class _ShellBottomBar extends StatelessWidget {
  const _ShellBottomBar();

  @override
  Widget build(BuildContext context) {
    final keyboardIsOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    return keyboardIsOpen ? const SizedBox.shrink() : const AppBottomNavBar();
  }
}

/// One tab's nested [Navigator], plus the plumbing that makes the Android
/// back button and snackbars behave.
class _TabNavigator extends StatelessWidget {
  const _TabNavigator({
    required this.navigatorKey,
    required this.root,
    required this.isActive,
    required this.scaffoldKey,
  });

  final GlobalKey<NavigatorState> navigatorKey;
  final Widget root;
  final bool isActive;
  final GlobalKey<ScaffoldState> scaffoldKey;

  @override
  Widget build(BuildContext context) {
    // By default the system back button only reaches the app's ROOT
    // navigator and would skip our nested ones. NavigatorPopHandler
    // watches the nested navigator: while it has screens to pop, it
    // blocks the root from handling back and hands the press to us.
    //
    // All three tabs are alive at once, so only the visible one may react.
    // `enabled` stops a hidden tab from BLOCKING back, but Flutter still
    // invokes every registered handler's callback on each back press, so
    // the callback needs its own `isActive` guard too. Without it, one back
    // press would pop the hidden tabs' stacks as well.
    return NavigatorPopHandler(
      enabled: isActive,
      onPopWithResult: (_) {
        if (!isActive) return;
        final shell = scaffoldKey.currentState;
        if (shell != null && shell.isDrawerOpen) {
          shell.closeDrawer();
          return;
        }
        navigatorKey.currentState?.maybePop();
      },
      // A Scaffold nested inside another Scaffold hands its snackbars to
      // the outermost one, which would cover floating action buttons. A
      // ScaffoldMessenger per tab keeps snackbars on the screen that
      // raised them, exactly as before.
      child: ScaffoldMessenger(
        child: Navigator(
          key: navigatorKey,
          onGenerateRoute: (settings) {
            // Strict on purpose: the only named route is this tab's first
            // screen. A stray pushNamed fails loudly in debug instead of
            // silently showing the wrong page.
            if (settings.name != Navigator.defaultRouteName) return null;
            return MaterialPageRoute<void>(
              settings: settings,
              builder: (_) => root,
            );
          },
        ),
      ),
    );
  }
}