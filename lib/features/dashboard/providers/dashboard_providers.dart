import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bizledger/data/local/app_database.dart';
import 'package:bizledger/features/sales/providers/sale_providers.dart';
import 'package:bizledger/features/expenses/providers/expense_providers.dart';
import 'package:bizledger/features/products/providers/product_providers.dart';
import 'package:bizledger/features/debts/providers/debt_provider.dart';
import 'package:bizledger/core/providers/today_provider.dart';
import '../../reports/providers/report_providers.dart';

// ---------------------------------------------------------------------
// This file deliberately contains ZERO repository or Isar imports.
// The Dashboard never talks to the database directly — it only derives
// new values from providers that already exist in their own feature
// folders. That way there's exactly one place that defines "today's
// revenue" (sale_providers.dart), and the Sales screen and Dashboard
// can never disagree with each other.
// ---------------------------------------------------------------------

/// Today's total revenue — a direct re-export of [todaysTotalProvider].
final todaysRevenueProvider = todaysTotalProvider;

/// Today's total expenses — a direct re-export of [todaysTotalExpensesProvider].
final todaysExpensesProvider = todaysTotalExpensesProvider;

/// Total amount currently owed to the business across all unpaid debts.
final totalOutstandingDebtProvider = totalUnpaidAmountProvider;

/// Number of sales completed today. Derived from the list we already
/// have via [todaysSalesProvider] — no separate query needed.
final todaysSalesCountProvider = Provider<AsyncValue<int>>((ref) {
  final todaysSales = ref.watch(todaysSalesProvider);
  return todaysSales.whenData((sales) => sales.length);
});

/// Today's net profit = today's revenue − today's expenses.
///
/// Combines two independent FutureProviders by hand, since Riverpod has
/// no built-in "zip two AsyncValues" helper.
final todaysProfitProvider = Provider<AsyncValue<double>>((ref) {
  final (start, end) = ref.watch(todayRangeProvider);

  final grossProfitAsync = ref.watch(
    grossProfitForDateRangeProvider((start, end)),
  );

  final expensesAsync = ref.watch(todaysExpensesProvider);

  if (grossProfitAsync.isLoading && !grossProfitAsync.hasValue) {
    return const AsyncValue.loading();
  }

  if (expensesAsync.isLoading && !expensesAsync.hasValue) {
    return const AsyncValue.loading();
  }

  if (grossProfitAsync.hasError) {
    return AsyncValue.error(
      grossProfitAsync.error!,
      grossProfitAsync.stackTrace!,
    );
  }

  if (expensesAsync.hasError) {
    return AsyncValue.error(expensesAsync.error!, expensesAsync.stackTrace!);
  }

  return AsyncValue.data(grossProfitAsync.value! - expensesAsync.value!);
});

/// Number of products at or below their low-stock threshold.
final lowStockCountProvider = Provider<AsyncValue<int>>((ref) {
  final lowStock = ref.watch(lowStockProductsProvider);
  return lowStock.whenData((products) => products.length);
});

/// The 5 most recent sales for the "Recent Activity" feed.
/// [salesStreamProvider] is already sorted newest-first at the
/// repository level, so we only need to take the top 5.
final recentSalesForDashboardProvider = Provider<AsyncValue<List<Sale>>>((ref) {
  final salesAsync = ref.watch(salesStreamProvider);
  return salesAsync.whenData((sales) => sales.take(5).toList());
});

/// The 5 most recently created unpaid debts.
/// Unlike sales, [unpaidDebtsProvider] is NOT pre-sorted by the
/// repository (DebtRepository.watchUnpaidDebts has no .sortBy call),
/// so we sort by creation date, newest first, ourselves.
final recentDebtsForDashboardProvider = Provider<AsyncValue<List<Debt>>>((ref) {
  final debtsAsync = ref.watch(unpaidDebtsProvider);
  return debtsAsync.whenData((debts) {
    final sorted = [...debts]
      ..sort((a, b) => b.dateCreated.compareTo(a.dateCreated));
    return sorted.take(5).toList();
  });
});