// lib/core/navigation/shell_navigation.dart
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bizledger/shared/providers/navigation_provider.dart';

/// Number of tabs in the bottom bar: Sales, Dashboard, Profile.
const int shellTabCount = 3;

/// Position of each tab in the bottom bar and in `MainShell.tabRoots`.
const int salesTabIndex = 0;
const int dashboardTabIndex = 1;
const int profileTabIndex = 2;

/// One [NavigatorState] key per tab.
///
/// Each tab owns its own nested [Navigator], so a screen pushed inside a tab
/// (Debts, Product details, New Sale...) appears *inside* the shell, with
/// the bottom bar still visible beneath it. These keys are how code outside
/// a tab (the drawer, the bottom bar) reaches a tab's navigator.
final tabNavigatorKeysProvider = Provider<List<GlobalKey<NavigatorState>>>((
  ref,
) {
  return List<GlobalKey<NavigatorState>>.generate(
    shellTabCount,
    (index) => GlobalKey<NavigatorState>(debugLabel: 'shell-tab-$index'),
    growable: false,
  );
});

/// Key of the shell's single [Scaffold], which owns the drawer and the
/// bottom bar. Screens inside a tab have their own Scaffolds, so
/// `Scaffold.of(context)` would find the wrong one when opening the drawer.
final shellScaffoldKeyProvider = Provider<GlobalKey<ScaffoldState>>((ref) {
  return GlobalKey<ScaffoldState>(debugLabel: 'shell-scaffold');
});

/// Navigation commands that act on the shell rather than on whichever
/// [Navigator] happens to be closest to the calling widget.
extension ShellNavigation on WidgetRef {
  /// Selects a bottom-bar tab.
  ///
  /// Tapping a different tab switches to it (its own stack is preserved).
  /// Tapping the tab you are already on pops it back to its first screen,
  /// so one tap always takes you "home" within that tab.
  void selectTab(int index) {
    final currentIndex = read(selectedTabIndexProvider);
    if (index == currentIndex) {
      read(
        tabNavigatorKeysProvider,
      )[index].currentState?.popUntil((route) => route.isFirst);
      return;
    }
    read(selectedTabIndexProvider.notifier).state = index;
  }

  /// Opens the shell's navigation drawer.
  void openShellDrawer() {
    read(shellScaffoldKeyProvider).currentState?.openDrawer();
  }

  /// Opens a drawer destination (Inventory, Reports...) inside the current
  /// tab, replacing whatever was stacked above the tab's first screen.
  ///
  /// Replacing instead of stacking means Dashboard -> Inventory -> Reports
  /// -> Debts is still only one back-press from the tab's first screen.
  Future<T?> openShellSection<T extends Object?>(Route<T> route) async {
    final navigator = read(
      tabNavigatorKeysProvider,
    )[read(selectedTabIndexProvider)].currentState;
    if (navigator == null) return null;
    return navigator.pushAndRemoveUntil<T>(
      route,
      (existing) => existing.isFirst,
    );
  }
}