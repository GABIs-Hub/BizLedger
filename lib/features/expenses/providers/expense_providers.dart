// expense_providers.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bizledger/data/local/database_provider.dart';
import 'package:bizledger/data/local/app_database.dart';
import 'package:bizledger/data/repositories/expense_repository.dart';

final expenseRepositoryProvider = Provider<ExpenseRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return ExpenseRepository(db);
});

final expensesStreamProvider = StreamProvider<List<Expense>>((ref) {
  return ref.watch(expenseRepositoryProvider).watchAllExpenses();
});

final todaysExpensesProvider = StreamProvider<List<Expense>>((ref) {
  return ref.watch(expenseRepositoryProvider).watchTodaysExpenses();
});

final todaysTotalExpensesProvider = Provider<AsyncValue<double>>((ref) {
  final expensesAsync = ref.watch(todaysExpensesProvider);
  return expensesAsync.whenData(
        (expenses) => expenses.fold(0.0, (sum, e) => sum + e.amount),
  );
});

final expenseActionsProvider = Provider((ref) {
  return ExpenseActions(ref.watch(expenseRepositoryProvider));
});

class ExpenseActions {
  final ExpenseRepository _repository;
  ExpenseActions(this._repository);

  Future<Expense> addExpense({
    required double amount,
    required String category,
    String? description,
    String? paymentMethod,
  }) async {
    return await _repository.createExpense(
      amount: amount,
      category: category,
      description: description,
      paymentMethod: paymentMethod,
    );
  }

  Future<void> updateExpense(Expense expense) async {
    await _repository.updateExpense(expense);
  }

  Future<void> deleteExpense(int id) async {
    await _repository.deleteExpense(id);
  }
}