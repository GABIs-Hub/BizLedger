// lib/data/repositories/expense_repository.dart
import 'package:drift/drift.dart';
import 'package:bizledger/data/local/app_database.dart';
import 'package:bizledger/core/utils/date_range.dart';

class ExpenseRepository {
  final AppDatabase _db;
  ExpenseRepository(this._db);

  Stream<List<Expense>> watchAllExpenses() {
    final query = _db.select(_db.expenses)
      ..orderBy([
        (e) => OrderingTerm(expression: e.date, mode: OrderingMode.desc),
      ]);
    return query.watch();
  }

  Stream<List<Expense>> watchTodaysExpenses() {
    final (startOfDay, endOfDay) = DateRangeUtils.today();
    return (_db.select(_db.expenses)
          ..where(
            (e) =>
                e.date.isBiggerOrEqualValue(startOfDay) &
                e.date.isSmallerThanValue(endOfDay),
          )
          ..orderBy([
            (e) => OrderingTerm(expression: e.date, mode: OrderingMode.desc),
          ]))
        .watch();
  }

  Future<double> getTodaysTotalExpenses() async {
    final (startOfDay, endOfDay) = DateRangeUtils.today();
    final todays =
        await (_db.select(_db.expenses)..where(
              (e) =>
                  e.date.isBiggerOrEqualValue(startOfDay) &
                  e.date.isSmallerThanValue(endOfDay),
            ))
            .get();
    return todays.fold<double>(0.0, (sum, e) => sum + e.amount);
  }

  /// Named parameters, not a pre-built `Expense` object — same reasoning
  /// as `ProductRepository.createProduct`. Drift's generated `Expense`
  /// class requires every column including `id` in its constructor;
  /// there's no id to give it before the row exists. `ExpensesCompanion.insert`
  /// is the purpose-built type for "here are the fields for a NEW row,"
  /// and it correctly omits auto-increment columns.
  Future<Expense> createExpense({
    required double amount,
    required String category,
    String? description,
    String? paymentMethod,
  }) async {
    final id = await _db
        .into(_db.expenses)
        .insert(
          ExpensesCompanion.insert(
            amount: amount,
            category: category,
            description: Value(description),
            paymentMethod: Value(paymentMethod),
          ),
        );
    return (_db.select(
      _db.expenses,
    )..where((e) => e.id.equals(id))).getSingle();
  }

  Future<void> updateExpense(Expense expense) async {
    await _db.update(_db.expenses).replace(expense);
  }

  Future<void> deleteExpense(int id) async {
    await (_db.delete(_db.expenses)..where((e) => e.id.equals(id))).go();
  }
}
