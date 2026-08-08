import 'package:bizledger/core/providers/settings_provider.dart';
import 'package:bizledger/core/providers/appearance_provider.dart';
import 'package:bizledger/core/theme/app_theme.dart';

import 'package:bizledger/features/debts/screens/add_debt_screen.dart';
import 'package:bizledger/features/debts/screens/debts_screen.dart';
import 'package:bizledger/features/expenses/screens/add_expenses_screen.dart';
import 'package:bizledger/features/expenses/screens/expenses_screen.dart';
import 'package:bizledger/features/onboarding/screens/onboarding_screen.dart';
import 'package:bizledger/features/products/screens/add_product_screen.dart';
import 'package:bizledger/features/products/screens/products_screen.dart';
import 'package:bizledger/features/sales/screens/new_sale_screen.dart';
import 'package:bizledger/shared/widgets/main_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The entry point of the BizLedger application.
///
/// Initializes SharedPreferences (for onboarding state and the business
/// name), then wraps the app in a [ProviderScope] so every Riverpod
/// provider in the app has access to it. Drift's [AppDatabase] needs no
/// equivalent async setup here — it opens itself lazily the first time
/// any provider actually reads from it, via [appDatabaseProvider].
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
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
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp(
      title: 'BizLedger',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      debugShowCheckedModeBanner: false,
      initialRoute: isOnboarded ? '/dashboard' : '/onboarding',
      routes: {
        '/onboarding': (context) => const OnboardingScreen(),
        '/dashboard': (context) => const MainShell(),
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
