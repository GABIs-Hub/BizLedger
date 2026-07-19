// lib/shared/widgets/main_shell.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bizledger/shared/providers/navigation_provider.dart';

import 'package:bizledger/features/dashboard/screens/dashboard_screen.dart';
import 'package:bizledger/features/sales/screens/sales_screen.dart';
import 'package:bizledger/features/products/screens/products_screen.dart';
import 'package:bizledger/features/reports/screens/reports_screen.dart';
import 'package:bizledger/features/profile/screens/profile_screen.dart';

/// The persistent app shell. Deliberately "dumb": no Scaffold, no
/// AppBar, no Drawer of its own — each tab screen owns all of that
/// independently. This widget's only job is IndexedStack.
///
/// Why IndexedStack and not `tabs[selectedIndex]` directly? A plain
/// index into a list rebuilds a fresh widget every time you switch
/// tabs — the previous tab's whole subtree (its scroll position, its
/// Isar stream subscriptions, everything) gets torn down and rebuilt
/// from zero. IndexedStack keeps all 5 children mounted permanently
/// and only toggles which one is *visible* — that's what "state
/// preservation" actually means in Flutter terms.
class MainShell extends ConsumerWidget {
  const MainShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedIndex = ref.watch(selectedTabIndexProvider);

    return IndexedStack(
      index: selectedIndex,
      children: const [
        DashboardScreen(),
        SalesScreen(),
        ProductsScreen(),
        ReportsScreen(),
        ProfileScreen(),
      ],
    );
  }
}