// lib/data/repositories/debt_payment_repository.dart
import 'package:drift/drift.dart';
import 'package:bizledger/core/utils/money.dart';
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

  /// Every payment against every debt, in one stream. Lets the debts list
  /// work out each card's remaining balance from a single subscription
  /// instead of opening one stream per debt.
  Stream<List<DebtPayment>> watchAllPayments() {
    return _db.select(_db.debtPayments).watch();
  }

  /// Total paid against one debt, in naira. The sum is done in whole kobo
  /// (see [Money]) so it is exact, then converted back for the caller.
  Future<double> getTotalPaid(int debtId) async {
    return Money.fromKobo(await _totalPaidKobo(debtId));
  }

  Future<int> _totalPaidKobo(int debtId) async {
    final payments = await (_db.select(
      _db.debtPayments,
    )..where((p) => p.debtId.equals(debtId))).get();
    return Money.sumToKobo(payments.map((p) => p.amount));
  }

  Future<Debt> _getDebt(int debtId) {
    return (_db.select(
      _db.debts,
    )..where((d) => d.id.equals(debtId))).getSingle();
  }

  /// Records a payment and, in the same transaction, flips the parent
  /// Debt to paid if this payment brings the outstanding balance to
  /// zero. Doing both in one transaction matters for the same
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
    // Validate before opening a transaction: there is nothing to roll
    // back yet. toKobo also rejects NaN/infinity, which `amount <= 0`
    // alone would let straight through.
    final amountKobo = Money.toKobo(amount);
    if (amountKobo <= 0) {
      throw ArgumentError('Payment amount must be greater than zero.');
    }
    await _db.transaction(() async {
      final debt = await _getDebt(debtId);
      await _applyPayment(debt: debt, amountKobo: amountKobo, note: note);
    });
  }

  /// "The customer settled everything": records ONE payment for exactly
  /// the remaining balance, so the paper trail stays complete, and lets
  /// the shared [_applyPayment] path mark the debt paid.
  ///
  /// Returns the payment that was written, or null if nothing was owed
  /// (an already-settled debt, or a second tap on the button). Returning
  /// null instead of throwing keeps a double-tap harmless, and returning
  /// the row lets a caller offer "Undo" via [deletePayment].
  Future<DebtPayment?> settleDebt(int debtId, {String? note}) {
    return _db.transaction<DebtPayment?>(() async {
      final debt = await _getDebt(debtId);
      final remainingKobo =
          Money.toKobo(debt.amount) - await _totalPaidKobo(debtId);
      if (remainingKobo <= 0) return null;

      final paymentId = await _applyPayment(
        debt: debt,
        amountKobo: remainingKobo,
        note: note ?? 'Settled in full',
      );
      return (_db.select(
        _db.debtPayments,
      )..where((p) => p.id.equals(paymentId))).getSingle();
    });
  }

  /// The single place that writes a payment. Both [recordPayment] and
  /// [settleDebt] go through here, so the over-payment guard and the
  /// "flip to paid" rule can never drift apart. MUST be called inside a
  /// transaction. Returns the new payment's id.
  Future<int> _applyPayment({
    required Debt debt,
    required int amountKobo,
    String? note,
  }) async {
    final owedKobo = Money.toKobo(debt.amount);
    final paidBeforeKobo = await _totalPaidKobo(debt.id);
    final paidAfterKobo = paidBeforeKobo + amountKobo;

    if (paidAfterKobo > owedKobo) {
      throw ArgumentError('Payment cannot exceed the outstanding balance.');
    }

    final paymentId = await _db
        .into(_db.debtPayments)
        .insert(
          DebtPaymentsCompanion.insert(
            debtId: debt.id,
            // Store the normalised 2-decimal value, not whatever
            // fractional noise the caller's double carried.
            amount: Money.fromKobo(amountKobo),
            note: Value(note),
          ),
        );

    if (paidAfterKobo >= owedKobo) {
      await (_db.update(_db.debts)..where((d) => d.id.equals(debt.id))).write(
        DebtsCompanion(
          isPaid: const Value(true),
          datePaid: Value(DateTime.now()),
        ),
      );
    }
    return paymentId;
  }

  Future<void> deletePayment(int paymentId) async {
    await _db.transaction(() async {
      final payment = await (_db.select(
        _db.debtPayments,
      )..where((p) => p.id.equals(paymentId))).getSingle();
      await (_db.delete(
        _db.debtPayments,
      )..where((p) => p.id.equals(paymentId))).go();

      final debt = await _getDebt(payment.debtId);
      final isPaid = await _totalPaidKobo(debt.id) >= Money.toKobo(debt.amount);
      await (_db.update(_db.debts)..where((d) => d.id.equals(debt.id))).write(
        DebtsCompanion(
          isPaid: Value(isPaid),
          datePaid: Value(isPaid ? DateTime.now() : null),
        ),
      );
    });
  }
}