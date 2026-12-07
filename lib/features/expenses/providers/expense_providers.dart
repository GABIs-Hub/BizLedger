// expense_providers.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bizledger/core/providers/today_provider.dart';
import 'package:bizledger/data/local/database_provider.dart';
import 'package:bizledger/data/local/app_database.dart';
import 'package:bizledger/data/repositories/expense_repository.dart';
import 'package:bizledger/features/expenses/models/expense_filter.dart';

final expenseRepositoryProvider = Provider<ExpenseRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return ExpenseRepository(db);
});

final expensesStreamProvider = StreamProvider<List<Expense>>((ref) {
  return ref.watch(expenseRepositoryProvider).watchAllExpenses();
});

/// Today's expenses, live; rebuilt on the new day via [todayRangeProvider].
final todaysExpensesProvider = StreamProvider<List<Expense>>((ref) {
  final (start, end) = ref.watch(todayRangeProvider);
  return ref.watch(expenseRepositoryProvider).watchExpensesBetween(start, end);
});

final todaysTotalExpensesProvider = Provider<AsyncValue<double>>((ref) {
  final expensesAsync = ref.watch(todaysExpensesProvider);
  return expensesAsync.whenData(
    (expenses) => expenses.fold(0.0, (sum, e) => sum + e.amount),
  );
});

/// What the owner has chosen to show on the Expenses screen.
///
/// autoDispose: leaving the screen forgets the filter, so coming back later
/// doesn't show a mysteriously short list. (Everything that watches it must be
/// autoDispose too, or a dependent would keep it alive and defeat the reset.)
final expenseFilterProvider = StateProvider.autoDispose<ExpenseFilter>(
  (ref) => const ExpenseFilter(),
);

/// All expenses, narrowed by [expenseFilterProvider]. The date presets read
/// [todayRangeProvider], so "Today" and "This week" stay right if the app is
/// left open past midnight.
final filteredExpensesProvider = Provider.autoDispose<AsyncValue<List<Expense>>>((
  ref,
) {
  final filter = ref.watch(expenseFilterProvider);
  final (today, tomorrow) = ref.watch(todayRangeProvider);
  return ref.watch(expensesStreamProvider).whenData((expenses) {
    if (!filter.isActive) return expenses;
    return expenses
        .where(
          (e) => filter.matches(
            date: e.date,
            category: e.category,
            today: today,
            tomorrow: tomorrow,
          ),
        )
        .toList();
  });
});

/// The categories that actually appear in the recorded expenses, A to Z.
/// The filter only offers these, so you can never pick a category that would
/// show an empty list.
final expenseCategoriesInUseProvider = Provider<List<String>>((ref) {
  final expenses = ref.watch(expensesStreamProvider).valueOrNull ?? const [];
  return {for (final e in expenses) e.category}.toList()..sort();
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