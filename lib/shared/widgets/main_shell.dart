import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bizledger/shared/providers/navigation_provider.dart';

import 'package:bizledger/features/sales/screens/sales_screen.dart';
import 'package:bizledger/features/dashboard/screens/dashboard_screen.dart';
import 'package:bizledger/features/profile/screens/profile_screen.dart';

class MainShell extends ConsumerWidget {
  const MainShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedIndex = ref.watch(selectedTabIndexProvider);

    return IndexedStack(
      index: selectedIndex,
      children: const [
        SalesScreen(),      //Index 0
        DashboardScreen(),  //Index 1
        ProfileScreen(),    //Index 2
      ],
    );
  }
}