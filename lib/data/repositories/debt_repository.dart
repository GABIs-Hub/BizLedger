import 'package:bizledger/data/local/isar_service.dart';
import 'package:bizledger/data/models/debt.dart';
import 'package:isar/isar.dart';

class DebtRepository {
  final IsarService _isarService;

  DebtRepository(this._isarService);

  Isar get _isar => _isarService.isar;

  Stream<List<Debt>> watchAllDebts() {
    return _isar.debts
        .where()
        .watch(fireImmediately: true);
  }

  Stream<List<Debt>> watchUnpaidDebts() {
    return _isar.debts
        .filter()
        .isPaidEqualTo(false)
        .watch(fireImmediately: true);
  }

  Stream<List<Debt>> watchPaidDebts() {
    return _isar.debts
        .filter()
        .isPaidEqualTo(true)
        .watch(fireImmediately: true);
  }

  Future<void> addDebt(Debt debt) async {
    await _isar.writeTxn(() async {
      await _isar.debts.put(debt);
    });
  }

  Future<void> markAsPaid(Id debtId) async {
    await _isar.writeTxn(() async {
      final debt = await _isar.debts.get(debtId);
      if (debt != null) {
        debt.isPaid = true;
        debt.datePaid = DateTime.now();
        await _isar.debts.put(debt);
      }
    });
  }

  Future<void> deleteDebt(Id debtId) async {
    await _isar.writeTxn(() async {
      await _isar.debts.delete(debtId);
    });
  }

  Future<double> getTotalUnpaidAmount() async {
    final unpaidDebts = await _isar.debts
        .filter()
        .isPaidEqualTo(false)
        .findAll();
    double total = 0;
    for (final debt in unpaidDebts) {
      total += debt.amount;
    }
    return total;
  }
}