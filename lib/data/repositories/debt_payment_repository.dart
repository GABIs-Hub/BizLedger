// lib/data/repositories/debt_payment_repository.dart
import 'package:drift/drift.dart';
import 'package:bizledger/data/local/app_database.dart';

class DebtPaymentRepository {
  final AppDatabase _db;
  DebtPaymentRepository(this._db);

  /// Every payment against one debt, newest first — this is the "paper
  /// trail" the DebtPayments table exists to provide.
  Stream<List<DebtPayment>> watchPaymentsForDebt(int debtId) {
    final query = _db.select(_db.debtPayments)
      ..where((p) => p.debtId.equals(debtId))
      ..orderBy([
        (p) => OrderingTerm(expression: p.date, mode: OrderingMode.desc),
      ]);
    return query.watch();
  }

  Future<double> getTotalPaid(int debtId) async {
    final payments = await (_db.select(
      _db.debtPayments,
    )..where((p) => p.debtId.equals(debtId))).get();
    return payments.fold<double>(0.0, (sum, p) => sum + p.amount);
  }

  /// Records a payment and, in the same transaction, flips the parent
  /// Debt to paid if this payment brings the outstanding balance to
  /// zero or below. Doing both in one transaction matters for the same
  /// reason [SaleRepository.createSale] uses one: a crash between "log
  /// the payment" and "mark the debt paid" would otherwise leave the
  /// debt showing as unpaid despite the money already being recorded —
  /// exactly the kind of silent inconsistency this feature exists to
  /// prevent.
  Future<void> recordPayment({
    required int debtId,
    required double amount,
    String? note,
  }) async {
    await _db.transaction(() async {
      if (amount <= 0) {
        throw ArgumentError('Payment amount must be greater than zero.');
      }
      final debt = await (_db.select(
        _db.debts,
      )..where((d) => d.id.equals(debtId))).getSingle();
      final paidBefore = await getTotalPaid(debtId);
      if (paidBefore + amount > debt.amount) {
        throw ArgumentError('Payment cannot exceed the outstanding balance.');
      }

      await _db
          .into(_db.debtPayments)
          .insert(
            DebtPaymentsCompanion.insert(
              debtId: debtId,
              amount: amount,
              note: Value(note),
            ),
          );

      final totalPaid = await getTotalPaid(debtId);

      if (totalPaid >= debt.amount) {
        await (_db.update(_db.debts)..where((d) => d.id.equals(debtId))).write(
          DebtsCompanion(
            isPaid: const Value(true),
            datePaid: Value(DateTime.now()),
          ),
        );
      }
    });
  }

  Future<void> deletePayment(int paymentId) async {
    await _db.transaction(() async {
      final payment = await (_db.select(
        _db.debtPayments,
      )..where((p) => p.id.equals(paymentId))).getSingle();
      await (_db.delete(
        _db.debtPayments,
      )..where((p) => p.id.equals(paymentId))).go();

      final debt = await (_db.select(
        _db.debts,
      )..where((d) => d.id.equals(payment.debtId))).getSingle();
      final totalPaid = await getTotalPaid(debt.id);
      final isPaid = totalPaid >= debt.amount;
      await (_db.update(_db.debts)..where((d) => d.id.equals(debt.id))).write(
        DebtsCompanion(
          isPaid: Value(isPaid),
          datePaid: Value(isPaid ? DateTime.now() : null),
        ),
      );
    });
  }
}
