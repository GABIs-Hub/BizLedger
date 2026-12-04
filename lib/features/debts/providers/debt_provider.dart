// debt_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bizledger/core/utils/money.dart';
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

/// Total paid per debt, in whole kobo, keyed by debt id.
///
/// ONE stream over all payments, so the debts list can show every card's
/// remaining balance without opening a stream per card. A debt with no
/// payments simply has no entry (read it as 0).
final paidKoboByDebtProvider = StreamProvider<Map<int, int>>((ref) {
  return ref.watch(debtPaymentRepositoryProvider).watchAllPayments().map((
    payments,
  ) {
    final paidKobo = <int, int>{};
    for (final payment in payments) {
      paidKobo[payment.debtId] =
          (paidKobo[payment.debtId] ?? 0) + Money.toKobo(payment.amount);
    }
    return paidKobo;
  });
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
    // Whole-kobo arithmetic so the balance shown here always agrees with
    // the repository's over-payment guard (see Money).
    final paidKobo = Money.sumToKobo(payments.map((p) => p.amount));
    final outstandingKobo = Money.toKobo(debt.amount) - paidKobo;
    return outstandingKobo < 0 ? 0.0 : Money.fromKobo(outstandingKobo);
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

  /// "Mark as Paid": the customer settled the whole balance. Writes a
  /// real payment row for the remainder rather than just flipping a flag.
  ///
  /// Returns the payment that was written (so the caller can offer "Undo"
  /// through [deletePayment]), or null if nothing was owed. Unlike the
  /// methods around it, errors are rethrown as well as recorded in [state]:
  /// the caller is usually a card that disappears the moment this succeeds,
  /// so it cannot be relied on to read [state] afterwards.
  Future<DebtPayment?> settleDebt(int debtId) async {
    state = const AsyncLoading();
    try {
      final payment = await ref
          .read(debtPaymentRepositoryProvider)
          .settleDebt(debtId);
      state = const AsyncData(null);
      return payment;
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      rethrow;
    }
  }

  /// Removes a payment (a mistake, or "Undo" after Mark as Paid). The debt
  /// is reopened automatically if it was settled.
  Future<void> deletePayment(int paymentId) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref.read(debtPaymentRepositoryProvider).deletePayment(paymentId);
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

  if (debtsAsync.isLoading && !debtsAsync.hasValue) {
    return const AsyncValue.loading();
  }
  if (debtsAsync.hasError) {
    return AsyncValue.error(debtsAsync.error!, debtsAsync.stackTrace!);
  }
  if (!debtsAsync.hasValue) {
    return const AsyncValue.loading();
  }

  var totalOutstandingKobo = 0;
  for (final debt in debtsAsync.value!) {
    final paymentsAsync = ref.watch(debtPaymentsProvider(debt.id));

    if (paymentsAsync.isLoading && !paymentsAsync.hasValue) {
      return const AsyncValue.loading();
    }
    if (paymentsAsync.hasError) {
      return AsyncValue.error(paymentsAsync.error!, paymentsAsync.stackTrace!);
    }

    final paidKobo = Money.sumToKobo(
      (paymentsAsync.valueOrNull ?? const <DebtPayment>[]).map(
        (payment) => payment.amount,
      ),
    );
    final outstandingKobo = Money.toKobo(debt.amount) - paidKobo;
    totalOutstandingKobo += outstandingKobo > 0 ? outstandingKobo : 0;
  }

  return AsyncValue.data(Money.fromKobo(totalOutstandingKobo));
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