import 'package:bizledger/core/providers/settings_provider.dart';
import 'package:bizledger/core/theme/app_theme.dart';
import 'package:bizledger/data/local/isar_provider.dart';
import 'package:bizledger/data/local/isar_service.dart';

import 'package:bizledger/features/debts/screens/add_debt_screen.dart';
import 'package:bizledger/features/debts/screens/debts_screen.dart';
import 'package:bizledger/features/expenses/screens/add_expenses_screen.dart';
import 'package:bizledger/features/expenses/screens/expenses_screen.dart';
import 'package:bizledger/features/onboarding/screens/onboarding_screen.dart';
import 'package:bizledger/features/products/screens/add_product_screen.dart';
import 'package:bizledger/features/products/screens/products_screen.dart';
import 'package:bizledger/features/sales/screens/new_sale_screen.dart';
import 'package:bizledger/features/sales/screens/sales_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The entry point of the BizLedger application.
///
/// It initializes essential services like Isar and SharedPreferences,
/// then wraps the app in a [ProviderScope] for state management.
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final isarService = await IsarService.initialize();
  final prefs = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: [
        isarServiceProvider.overrideWithValue(isarService),
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      child: const BizLedgerApp(),
    ),
  );
}

/// The root widget of the BizLedger application.
///
/// It configures the app's theme, routing, and initial screen based on
/// whether the user has completed onboarding.
class BizLedgerApp extends ConsumerWidget {
  const BizLedgerApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isOnboarded = ref.watch(isOnboardedProvider);

    return MaterialApp(
      title: 'BizLedger',
      theme: AppTheme.lightTheme,
      debugShowCheckedModeBanner: false,
      initialRoute: isOnboarded ? '/dashboard' : '/onboarding',
      routes: {
        '/onboarding': (context) => const OnboardingScreen(),
        '/dashboard': (context) => const Scaffold(body: Center(child: Text('Dashboard'))),
        '/sales': (context) => const SalesScreen(),
        '/new-sale': (context) => const NewSaleScreen(),
        '/expenses': (context) => const ExpensesScreen(),
        '/add-expense': (context) => const AddExpenseScreen(),
        '/products': (context) => const ProductsScreen(),
        '/add-product': (context) => const AddProductScreen(),
        '/debts': (context) => const DebtsScreen(),
        '/add-debt': (context) => const AddDebtScreen(),
      },
    );
  }
}