import 'package:flutter/material.dart';
import 'package:bizledger/core/theme/app_theme.dart';
import 'package:bizledger/core/theme/icon_theme.dart';
import 'package:bizledger/features/debts/screens/debts_screen.dart';
import 'package:bizledger/features/expenses/screens/expenses_screen.dart';
import 'package:bizledger/shared/widgets/app_drawer_header.dart';
import 'package:bizledger/features/products/screens/products_screen.dart';
import 'package:bizledger/features/reports/screens/reports_screen.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Container(
        color: Theme.of(context).colorScheme.surface,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const AppDrawerHeader(businessName: 'BizLedger'),
            _DrawerMenuItem(
              icon: Icons.inventory_2_outlined,
              title: 'Inventory',
              subtitle: 'Manage products & stock',
              iconColor: BizLedgerIconColors.primary(context),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ProductsScreen()),
                );
              },
            ),
            _DrawerMenuItem(
              icon: Icons.analytics_outlined,
              title: 'Reports',
              subtitle: 'Sales & profit insights',
              iconColor: BizLedgerIconColors.primary(context),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ReportsScreen()),
                );
              },
            ),
            _DrawerMenuItem(
              icon: Icons.trending_down,
              title: 'Expenses',
              subtitle: 'Track costs',
              iconColor: BizLedgerIconColors.danger(context),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ExpensesScreen()),
                );
              },
            ),

            _DrawerMenuItem(
              icon: Icons.credit_card_outlined,
              title: 'Customer Debts',
              subtitle: 'Track credit sales',
              iconColor: BizLedgerIconColors.secondary(context),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const DebtsScreen()),
                );
              },
            ),

            const Divider(height: 1),

            _DrawerMenuItem(
              icon: Icons.help_outline,
              title: 'Help & Support',
              subtitle: 'Get assistance',
              onTap: () {
                Navigator.pop(context);

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text('Help Center coming soon!'),
                    backgroundColor: Theme.of(context).colorScheme.primary,
                  ),
                );
              },
            ),

            const SizedBox(height: 16),

            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  'BizLedger v1.0.0',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DrawerMenuItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color? iconColor;
  final VoidCallback onTap;

  const _DrawerMenuItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.iconColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = iconColor ?? BizLedgerIconColors.primary(context);

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 22, color: color),
      ),
      title: Text(
        title,
        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
          fontWeight: FontWeight.w600,
          color: Theme.of(context).colorScheme.onSurface,
        ),
      ),
      subtitle: Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
      trailing: Icon(
        Icons.chevron_right,
        color: Theme.of(
          context,
        ).colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
      ),
      onTap: onTap,
    );
  }
}
