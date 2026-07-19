// lib/features/reports/screens/reports_screen.dart

import 'package:flutter/material.dart';
import 'package:bizledger/core/theme/app_theme.dart';
import 'package:bizledger/shared/widgets/app_drawer.dart';
import 'package:bizledger/shared/widgets/app_bottom_nav_bar.dart';

/// Placeholder for SRS §3.7 / UI-UX §7.5. Wired into the shell now
/// so the tab bar works end-to-end; charts and date filters are
/// separate, upcoming work.
class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(title: const Text('Reports')),
      drawer: const AppDrawer(),
      bottomNavigationBar: const AppBottomNavBar(),
      body: Center(
        child: Text('Reports coming soon',
            style: Theme.of(context).textTheme.bodyMedium),
      ),
    );
  }
}