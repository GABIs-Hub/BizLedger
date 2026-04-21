import 'package:bizledger/data/local/isar_service.dart';
import 'package:bizledger/data/models/debt.dart';
import 'package:isar/isar.dart';

class DebtRepository {
  final IsarService _isarService;

  DebtRepository(this._isarService);

  Stream<List<Debt>> watchAllDebts() {
    return _isarService.isar.debts
        .where()
        .watch(fireImmediately: true);
  }

  Stream<List<Debt>> watchUnpaidDebts() {
    return _isarService.isar.debts
        .filter()
        .isPaidEqualTo(false)
        .watch(fireImmediately: true);
  }

  Stream<List<Debt>> watchPaidDebts() {
    return _isarService.isar.debts
        .filter()
        .isPaidEqualTo(true)
        .watch(fireImmediately: true);
  }

  Future<void> addDebt(Debt debt) async {
    await _isarService. isar.writeTxn(() async {
      await _isarService. isar.debts.put(debt);
    });
  }

  Future<void> markAsPaid(Id debtId) async {
    await _isarService.isar.writeTxn(() async {
      final debt = await _isarService.isar.debts.get(debtId);
      if (debt != null) {
        debt.isPaid = true;
        debt.datePaid = DateTime.now();
        await _isarService.isar.debts.put(debt);
      }
    });
  }

  Future<void> deleteDebt(Id debtId) async {
    await _isarService.isar.writeTxn(() async {
      await _isarService.isar.debts.delete(debtId);
    });
  }

  Future<double> getTotalUnpaidAmount() async {
    final unpaidDebts = await _isarService.isar.debts
        .filter()
        .isPaidEqualTo(false)
        .findAll();
    return unpaidDebts.fold(0.0, (sum, debt) => sum + debt.amount);
  }
}