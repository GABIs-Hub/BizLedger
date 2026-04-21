import 'package:bizledger/data/local/isar_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';
import 'package:bizledger/data/models/expense.dart';
import 'package:bizledger/data/repositories/expense_repository.dart';

// Repository provider
final expenseRepositoryProvider = Provider<ExpenseRepository>((ref) {
  final isarService = ref.watch(isarServiceProvider);
  return ExpenseRepository(isarService);
});

// Stream provider for all expenses
final expensesStreamProvider = StreamProvider<List<Expense>>((ref) {
  final repository = ref.watch(expenseRepositoryProvider);
  return repository.watchAllExpenses();
});

// Stream provider for today's expenses
final todaysExpensesProvider = StreamProvider<List<Expense>>((ref) {
  final repository = ref.watch(expenseRepositoryProvider);
  return repository.watchTodaysExpenses();
});

// Provider for today's total expenses
final todaysTotalExpensesProvider = FutureProvider<double>((ref) async {
  final repository = ref.watch(expenseRepositoryProvider);
  return await repository.getTodaysTotalExpenses();
});

// Provider for expense actions
final expenseActionsProvider = Provider((ref) {
  final repository = ref.watch(expenseRepositoryProvider);
  return ExpenseActions(repository);
});

// Expense actions class
class ExpenseActions {
  final ExpenseRepository _repository;

  ExpenseActions(this._repository);

  Future<Expense> addExpense({
    required double amount,
    required String category,
    String? description,
    String? paymentMethod,
  }) async {
    final expense = Expense(
      amount: amount,
      category: category,
      description: description,
      paymentMethod: paymentMethod,
    );
    return await _repository.createExpense(expense);
  }

  Future<void> updateExpense(Expense expense) async {
    await _repository.updateExpense(expense);
  }

  Future<void> deleteExpense(Id id) async {
    await _repository.deleteExpense(id);
  }
}