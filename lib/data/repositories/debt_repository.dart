// lib/data/repositories/debt_repository.dart
import 'package:drift/drift.dart';
import 'package:bizledger/data/local/app_database.dart';

class DebtRepository {
  final AppDatabase _db;
  DebtRepository(this._db);

  Stream<List<Debt>> watchAllDebts() {
    final query = _db.select(_db.debts)
      ..orderBy([
        (d) => OrderingTerm(expression: d.dateCreated, mode: OrderingMode.desc),
      ]);
    return query.watch();
  }

  Stream<List<Debt>> watchUnpaidDebts() {
    return (_db.select(
      _db.debts,
    )..where((d) => d.isPaid.equals(false))).watch();
  }

  Stream<List<Debt>> watchPaidDebts() {
    return (_db.select(_db.debts)..where((d) => d.isPaid.equals(true))).watch();
  }

  Future<double> getTotalUnpaidAmount() async {
    final debts = await (_db.select(
      _db.debts,
    )..where((d) => d.isPaid.equals(false))).get();
    final payments = await _db.select(_db.debtPayments).get();
    final paidByDebt = <int, double>{};
    for (final payment in payments) {
      paidByDebt[payment.debtId] =
          (paidByDebt[payment.debtId] ?? 0) + payment.amount;
    }
    return debts.fold<double>(0, (sum, debt) {
      final outstanding = debt.amount - (paidByDebt[debt.id] ?? 0);
      return sum + (outstanding > 0 ? outstanding : 0);
    });
  }

  Future<Debt> addDebt({
    required String customerName,
    required double amount,
    required String description,
    DateTime? dateDue,
  }) async {
    final id = await _db
        .into(_db.debts)
        .insert(
          DebtsCompanion.insert(
            customerName: customerName,
            amount: amount,
            description: description,
            dateDue: Value(dateDue),
          ),
        );
    return (_db.select(_db.debts)..where((d) => d.id.equals(id))).getSingle();
  }

  Future<void> markAsPaid(int debtId) async {
    await (_db.update(_db.debts)..where((d) => d.id.equals(debtId))).write(
      DebtsCompanion(
        isPaid: const Value(true),
        datePaid: Value(DateTime.now()),
      ),
    );
  }

  Future<void> deleteDebt(int debtId) async {
    await (_db.delete(_db.debts)..where((d) => d.id.equals(debtId))).go();
  }
}
