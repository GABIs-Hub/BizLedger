import 'package:flutter/material.dart';
import 'package:bizledger/core/theme/app_theme.dart';
import 'package:bizledger/features/products/screens/products_screen.dart';
import 'package:bizledger/features/sales/screens/sales_screen.dart';
import 'package:bizledger/features/expenses/screens/expenses_screen.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Container(
        color: AppTheme.white,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            // Drawer Header
            DrawerHeader(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppTheme.primaryTeal, AppTheme.darkTeal],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.store,
                      color: AppTheme.primaryTeal,
                      size: 32,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'BizLedger',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Manage your business',
                    style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.9),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),

            // Menu Items
            _DrawerMenuItem(
              icon: Icons.dashboard_outlined,
              title: 'Dashboard',
              subtitle: 'Business overview',
              onTap: () {
                Navigator.pop(context);
                // TODO: Navigate to dashboard when built
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Dashboard coming soon!'),
                    backgroundColor: AppTheme.primaryTeal,
                  ),
                );
              },
            ),

            const Divider(height: 1),

            _DrawerMenuItem(
              icon: Icons.inventory_2_outlined,
              title: 'Products',
              subtitle: 'Manage inventory',
              iconColor: AppTheme.primaryTeal,
              onTap: () {
                Navigator.pop(context);
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ProductsScreen(),
                  ),
                );
              },
            ),

            _DrawerMenuItem(
              icon: Icons.receipt_long_outlined,
              title: 'Sales',
              subtitle: 'View transactions',
              iconColor: AppTheme.primaryTeal,
              onTap: () {
                Navigator.pop(context);
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const SalesScreen(),
                  ),
                );
              },
            ),

            _DrawerMenuItem(
              icon: Icons.trending_down,
              title: 'Expenses',
              subtitle: 'Track costs',
              iconColor: AppTheme.coral,
              onTap: () {
                Navigator.pop(context);
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ExpensesScreen(),
                  ),
                );
              },
            ),

            _DrawerMenuItem(
              icon: Icons.credit_card_outlined,
              title: 'Customer Debts',
              subtitle: 'Track credit sales',
              iconColor: AppTheme.gold,
              onTap: () {
                Navigator.pop(context);
                // TODO: Navigate to debts when built
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Debts screen coming soon!'),
                    backgroundColor: AppTheme.gold,
                  ),
                );
              },
            ),

            const Divider(height: 1),

            _DrawerMenuItem(
              icon: Icons.analytics_outlined,
              title: 'Reports',
              subtitle: 'Business insights',
              iconColor: AppTheme.skyBlue,
              onTap: () {
                Navigator.pop(context);
                // TODO: Navigate to reports when built
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Reports coming soon!'),
                    backgroundColor: AppTheme.skyBlue,
                  ),
                );
              },
            ),

            const Divider(height: 1),

            _DrawerMenuItem(
              icon: Icons.settings_outlined,
              title: 'Settings',
              subtitle: 'App preferences',
              onTap: () {
                Navigator.pop(context);
                // TODO: Navigate to settings when built
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Settings coming soon!'),
                    backgroundColor: AppTheme.primaryTeal,
                  ),
                );
              },
            ),

            _DrawerMenuItem(
              icon: Icons.help_outline,
              title: 'Help & Support',
              subtitle: 'Get assistance',
              onTap: () {
                Navigator.pop(context);
                // TODO: Navigate to help when built
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Help center coming soon!'),
                    backgroundColor: AppTheme.primaryTeal,
                  ),
                );
              },
            ),

            const SizedBox(height: 16),

            // Version info
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(
                'BizLedger v1.0.0',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppTheme.secondaryText,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Drawer Menu Item Widget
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
    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: (iconColor ?? AppTheme.primaryTeal).withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(
          icon,
          color: iconColor ?? AppTheme.primaryTeal,
          size: 22,
        ),
      ),
      title: Text(
        title,
        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
          fontWeight: FontWeight.w600,
          color: AppTheme.primaryText,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: AppTheme.secondaryText,
        ),
      ),
      trailing: Icon(
        Icons.chevron_right,
        color: AppTheme.secondaryText.withValues(alpha: 0.5),
      ),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    );
  }
}