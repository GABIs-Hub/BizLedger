import 'package:isar/isar.dart';
import 'package:bizledger/data/models/expense.dart';
import 'package:bizledger/data/local/isar_service.dart';

class ExpenseRepository {
  final IsarService _isarService;

  ExpenseRepository(this._isarService);

  Isar get _isar => _isarService.isar;

  // Create a new expense
  Future<Expense> createExpense(Expense expense) async {
    await _isar.writeTxn(() async {
      await _isar.expenses.put(expense);
    });
    return expense;
  }

  // Get all expenses
  Future<List<Expense>> getAllExpenses() async {
    return await _isar.expenses.where().sortByDateDesc().findAll();
  }

  // Get expense by ID
  Future<Expense?> getExpenseById(Id id) async {
    return await _isar.expenses.get(id);
  }

  // Update expense
  Future<Expense> updateExpense(Expense expense) async {
    await _isar.writeTxn(() async {
      await _isar.expenses.put(expense);
    });
    return expense;
  }

  // Delete expense
  Future<bool> deleteExpense(Id id) async {
    return await _isar.writeTxn(() async {
      return await _isar.expenses.delete(id);
    });
  }

  // Get expenses by date range
  Future<List<Expense>> getExpensesByDateRange(DateTime start, DateTime end) async {
    return await _isar.expenses
        .filter()
        .dateBetween(start, end)
        .sortByDateDesc()
        .findAll();
  }

  // Get today's expenses
  Future<List<Expense>> getTodaysExpenses() async {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = DateTime(now.year, now.month, now.day, 23, 59, 59);
    return await getExpensesByDateRange(startOfDay, endOfDay);
  }

  // Get expenses by category
  Future<List<Expense>> getExpensesByCategory(String category) async {
    return await _isar.expenses
        .filter()
        .categoryEqualTo(category)
        .sortByDateDesc()
        .findAll();
  }

  // Calculate total expenses for date range
  Future<double> getTotalExpenses(DateTime start, DateTime end) async {
    final expenses = await getExpensesByDateRange(start, end);
    double total = 0;
    for (final expense in expenses) {
      total += expense.amount;
    }
    return total;
  }

  // Calculate today's total expenses
  Future<double> getTodaysTotalExpenses() async {
    final expenses = await getTodaysExpenses();
    double total = 0;
    for (final expense in expenses) {
      total += expense.amount;
    }
    return total;
  }

  // Get all unique categories
  Future<List<String>> getAllCategories() async {
    final expenses = await getAllExpenses();
    return expenses.map((e) => e.category).toSet().toList();
  }

  // Watch all expenses (real-time)
  Stream<List<Expense>> watchAllExpenses() {
    return _isar.expenses.where().sortByDateDesc().watch(fireImmediately: true);
  }

  // Watch today's expenses
  Stream<List<Expense>> watchTodaysExpenses() {
    return watchAllExpenses().map((expenses) {
      final now = DateTime.now();
      final startOfDay = DateTime(now.year, now.month, now.day);
      final endOfDay = DateTime(now.year, now.month, now.day, 23, 59, 59);
      return expenses
          .where((expense) =>
      !expense.date.isBefore(startOfDay) &&
          !expense.date.isAfter(endOfDay))
          .toList();
    });
  }
}