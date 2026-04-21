import 'package:bizledger/data/models/expense.dart';
import 'package:bizledger/data/models/sale.dart';
import 'package:bizledger/data/models/debt.dart';
import 'package:bizledger/data/repositories/expense_repository.dart';
import 'package:bizledger/data/repositories/sale_repository.dart';
import 'package:bizledger/data/repositories/debt_repository.dart';
import 'package:bizledger/data/local/isar_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final dashboardSaleRepositoryProvider = Provider<SaleRepository>((ref) {
  final isarService = ref.watch(isarServiceProvider);
  return SaleRepository(isarService);
});

final dashboardExpenseRepositoryProvider = Provider<ExpenseRepository>((ref) {
  final isarService = ref.watch(isarServiceProvider);
  return ExpenseRepository(isarService);
});

final dashboardDebtRepositoryProvider = Provider<DebtRepository>((ref) {
  final isarService = ref.watch(isarServiceProvider);
  return DebtRepository(isarService);
});

final allSalesStreamProvider = StreamProvider<List<Sale>>((ref) {
  return ref.watch(dashboardSaleRepositoryProvider).watchAllSales();
});

final allExpensesStreamProvider = StreamProvider<List<Expense>>((ref) {
  return ref.watch(dashboardExpenseRepositoryProvider).watchAllExpenses();
});

final allDebtsStreamProvider = StreamProvider<List<Debt>>((ref) {
  return ref.watch(dashboardDebtRepositoryProvider).watchAllDebts();
});

final totalRevenueProvider = Provider<double>((ref) {
  final salesAsync = ref.watch(allSalesStreamProvider);
  return salesAsync.maybeWhen(
    data: (sales) => sales.fold(0.0, (sum, sale) => sum + sale.totalAmount),
    orElse: () => 0.0,
  );
});

final totalExpensesProvider = Provider<double>((ref) {
  final expensesAsync = ref.watch(allExpensesStreamProvider);
  return expensesAsync.maybeWhen(
    data: (expenses) =>
        expenses.fold(0.0, (sum, expense) => sum + expense.amount),
    orElse: () => 0.0,
  );
});

final totalUnpaidDebtProvider = Provider<double>((ref) {
  final debtsAsync = ref.watch(allDebtsStreamProvider);
  return debtsAsync.maybeWhen(
    data: (debts) => debts
        .where((d) => !d.isPaid)
        .fold(0.0, (sum, debt) => sum + debt.amount),
    orElse: () => 0.0,
  );
});

final netProfitProvider = Provider<double>((ref) {
  final revenue = ref.watch(totalRevenueProvider);
  final expenses = ref.watch(totalExpensesProvider);
  return revenue - expenses;
});

final recentSalesProvider = Provider<List<Sale>>((ref) {
  final salesAsync = ref.watch(allSalesStreamProvider);
  return salesAsync.maybeWhen(
    data: (sales) {
      final sorted = [...sales]
        ..sort((a, b) => b.saleDate.compareTo(a.saleDate));
      return sorted.take(5).toList();
    },
    orElse: () => [],
  );
});

final recentExpensesProvider = Provider<List<Expense>>((ref) {
  final expensesAsync = ref.watch(allExpensesStreamProvider);
  return expensesAsync.maybeWhen(
    data: (expenses) {
      final sorted = [...expenses]
        ..sort((a, b) => b.date.compareTo(a.date));
      return sorted.take(5).toList();
    },
    orElse: () => [],
  );
});