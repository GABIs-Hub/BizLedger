import 'package:bizledger/data/local/isar_provider.dart';
import 'package:bizledger/data/models/debt.dart';
import 'package:bizledger/data/repositories/debt_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final debtRepositoryProvider = Provider<DebtRepository>((ref) {
  final isarService = ref.watch(isarServiceProvider);
  return DebtRepository(isarService);
});

final allDebtsProvider = StreamProvider<List<Debt>>((ref) {
  return ref.watch(debtRepositoryProvider).watchAllDebts();
});

final unpaidDebtsProvider = StreamProvider<List<Debt>>((ref) {
  return ref.watch(debtRepositoryProvider).watchUnpaidDebts();
});

final paidDebtsProvider = StreamProvider<List<Debt>>((ref) {
  return ref.watch(debtRepositoryProvider).watchPaidDebts();
});

final totalUnpaidAmountProvider = FutureProvider<double>((ref) {
  return ref.watch(debtRepositoryProvider).getTotalUnpaidAmount();
});

class AddDebtNotifier extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<void> addDebt({
    required String customerName,
    required double amount,
    required String description,
    DateTime? dateDue,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final debt = Debt()
        ..customerName = customerName
        ..amount = amount
        ..description = description
        ..dateCreated = DateTime.now()
        ..dateDue = dateDue;
      await ref.read(debtRepositoryProvider).addDebt(debt);
    });
  }

  Future<void> markAsPaid(int debtId) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref.read(debtRepositoryProvider).markAsPaid(debtId);
    });
  }

  Future<void> deleteDebt(int debtId) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref.read(debtRepositoryProvider).deleteDebt(debtId);
    });
  }
}

final addDebtNotifierProvider =
AsyncNotifierProvider<AddDebtNotifier, void>(AddDebtNotifier.new);