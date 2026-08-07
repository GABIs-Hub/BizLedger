// debt_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bizledger/data/local/database_provider.dart';
import 'package:bizledger/data/local/app_database.dart';
import 'package:bizledger/data/repositories/debt_repository.dart';
import 'package:bizledger/data/repositories/debt_payment_repository.dart';

final debtRepositoryProvider = Provider<DebtRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return DebtRepository(db);
});

final debtPaymentRepositoryProvider = Provider<DebtPaymentRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return DebtPaymentRepository(db);
});

/// `.family` because "payments for debt #7" and "payments for debt #12"
/// are different streams — Riverpod caches one stream per distinct
/// [debtId] passed in, the same pattern [saleItemsProvider] already
/// uses for per-sale line items.
final debtPaymentsProvider = StreamProvider.family<List<DebtPayment>, int>((
  ref,
  debtId,
) {
  return ref.watch(debtPaymentRepositoryProvider).watchPaymentsForDebt(debtId);
});

/// Outstanding balance = original amount − sum of payments. Recomputed
/// automatically whenever the underlying payments stream changes,
/// because it derives from [debtPaymentsProvider] rather than querying
/// independently — same "single source of truth" reasoning already
/// used in dashboard_providers.dart.
final outstandingBalanceProvider = Provider.family<AsyncValue<double>, Debt>((
  ref,
  debt,
) {
  final paymentsAsync = ref.watch(debtPaymentsProvider(debt.id));
  return paymentsAsync.whenData((payments) {
    final totalPaid = payments.fold<double>(0.0, (sum, p) => sum + p.amount);
    final outstanding = debt.amount - totalPaid;
    return outstanding < 0 ? 0.0 : outstanding;
  });
});

class RecordDebtPaymentNotifier extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<void> recordPayment({
    required int debtId,
    required double amount,
    String? note,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref
          .read(debtPaymentRepositoryProvider)
          .recordPayment(debtId: debtId, amount: amount, note: note);
    });
  }
}

final recordDebtPaymentProvider =
    AsyncNotifierProvider<RecordDebtPaymentNotifier, void>(
      RecordDebtPaymentNotifier.new,
    );

final allDebtsProvider = StreamProvider<List<Debt>>((ref) {
  return ref.watch(debtRepositoryProvider).watchAllDebts();
});

final unpaidDebtsProvider = StreamProvider<List<Debt>>((ref) {
  return ref.watch(debtRepositoryProvider).watchUnpaidDebts();
});

final paidDebtsProvider = StreamProvider<List<Debt>>((ref) {
  return ref.watch(debtRepositoryProvider).watchPaidDebts();
});

final totalUnpaidAmountProvider = Provider<AsyncValue<double>>((ref) {
  final debtsAsync = ref.watch(unpaidDebtsProvider);
  return debtsAsync.whenData(
    (debts) => debts.fold(0.0, (sum, d) => sum + d.amount),
  );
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
      await ref
          .read(debtRepositoryProvider)
          .addDebt(
            customerName: customerName,
            amount: amount,
            description: description,
            dateDue: dateDue,
          );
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

final addDebtNotifierProvider = AsyncNotifierProvider<AddDebtNotifier, void>(
  AddDebtNotifier.new,
);
