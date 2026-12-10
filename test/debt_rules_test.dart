import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bizledger/data/local/app_database.dart';
import 'package:bizledger/data/local/database_provider.dart';
import 'package:bizledger/data/repositories/debt_payment_repository.dart';
import 'package:bizledger/data/repositories/debt_repository.dart';
import 'package:bizledger/features/debts/providers/debt_provider.dart';

/// Waits (in real time) until [condition] holds, giving up after ~2 seconds
/// so a failing test fails fast instead of hanging.
Future<void> _pumpUntil(bool Function() condition) async {
  for (var i = 0; i < 200 && !condition(); i++) {
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
}

void main() {
  late AppDatabase database;
  late DebtRepository debts;
  late DebtPaymentRepository payments;

  setUp(() {
    database = AppDatabase.forTesting(NativeDatabase.memory());
    debts = DebtRepository(database);
    payments = DebtPaymentRepository(database);
  });

  tearDown(() async {
    await database.close();
  });

  Future<Debt> newDebt(double amount, {String customer = 'Ada'}) {
    return debts.addDebt(
      customerName: customer,
      amount: amount,
      description: 'Credit sale',
    );
  }

  Future<List<Debt>> allDebts() => database.select(database.debts).get();

  Future<List<DebtPayment>> allPayments() {
    return database.select(database.debtPayments).get();
  }

  group('deleting a debt', () {
    test('works when no payment has been recorded', () async {
      final debt = await newDebt(5000);

      await debts.deleteDebt(debt.id);

      expect(await allDebts(), isEmpty);
    });

    test('is refused once a payment exists, and nothing is lost', () async {
      final debt = await newDebt(5000);
      await payments.recordPayment(debtId: debt.id, amount: 1000);

      await expectLater(
        debts.deleteDebt(debt.id),
        throwsA(isA<DebtHasPaymentsException>()),
      );

      expect(await allDebts(), hasLength(1));
      expect(await allPayments(), hasLength(1));
    });

    test('is refused for a fully settled debt too', () async {
      final debt = await newDebt(5000);
      await payments.settleDebt(debt.id);

      await expectLater(
        debts.deleteDebt(debt.id),
        throwsA(isA<DebtHasPaymentsException>()),
      );
      expect(await allDebts(), hasLength(1));
    });

    test('is possible again after the mistaken payment is removed', () async {
      final debt = await newDebt(5000);
      await payments.recordPayment(debtId: debt.id, amount: 1000);
      final payment = (await allPayments()).single;

      await payments.deletePayment(payment.id);
      await debts.deleteDebt(debt.id);

      expect(await allDebts(), isEmpty);
    });

    test('hasPayments reflects whether any payment exists', () async {
      final debt = await newDebt(5000);
      expect(await debts.hasPayments(debt.id), isFalse);

      await payments.recordPayment(debtId: debt.id, amount: 1);
      expect(await debts.hasPayments(debt.id), isTrue);
    });

    test('only the debt being checked counts', () async {
      final paid = await newDebt(5000, customer: 'Ada');
      final untouched = await newDebt(3000, customer: 'Bola');
      await payments.recordPayment(debtId: paid.id, amount: 500);

      expect(await debts.hasPayments(untouched.id), isFalse);
      await debts.deleteDebt(untouched.id); // allowed

      expect(await allDebts(), hasLength(1));
    });
  });

  group('paidKoboByDebtProvider', () {
    late ProviderContainer container;
    final seen = <Map<int, int>>[];

    setUp(() {
      seen.clear();
      container = ProviderContainer(
        overrides: [appDatabaseProvider.overrideWithValue(database)],
      );
      addTearDown(container.dispose);
      container.listen<AsyncValue<Map<int, int>>>(paidKoboByDebtProvider, (
        _,
        next,
      ) {
        final value = next.valueOrNull;
        if (value != null) seen.add(value);
      }, fireImmediately: true);
    });

    test('adds each debt\'s payments exactly, in whole kobo', () async {
      final a = await newDebt(1000, customer: 'Ada');
      final b = await newDebt(500, customer: 'Bola');
      // 0.10 + 0.20 is 0.30000000000000004 as plain doubles.
      await payments.recordPayment(debtId: a.id, amount: 0.10);
      await payments.recordPayment(debtId: a.id, amount: 0.20);
      await payments.recordPayment(debtId: b.id, amount: 100);

      await _pumpUntil(
        () => seen.isNotEmpty && seen.last[a.id] == 30 && seen.last[b.id] == 10000,
      );

      expect(seen.last, {a.id: 30, b.id: 10000});
    });

    test('a debt with no payments has no entry', () async {
      final a = await newDebt(1000);

      await _pumpUntil(() => seen.isNotEmpty);

      expect(seen.last.containsKey(a.id), isFalse);
    });

    test('updates when a payment is removed', () async {
      final a = await newDebt(1000);
      await payments.recordPayment(debtId: a.id, amount: 250);
      await _pumpUntil(() => seen.isNotEmpty && seen.last[a.id] == 25000);
      final payment = (await allPayments()).single;

      await payments.deletePayment(payment.id);

      await _pumpUntil(() => !seen.last.containsKey(a.id));
      expect(seen.last.containsKey(a.id), isFalse);
    });
  });

  group('settling through the notifier', () {
    late ProviderContainer container;
    late RecordDebtPaymentNotifier notifier;

    setUp(() async {
      container = ProviderContainer(
        overrides: [appDatabaseProvider.overrideWithValue(database)],
      );
      addTearDown(container.dispose);
      // Let the notifier finish its own build() before using it.
      await container.read(recordDebtPaymentProvider.future);
      notifier = container.read(recordDebtPaymentProvider.notifier);
    });

    test('returns the payment it wrote, and null the second time', () async {
      final debt = await newDebt(5000);

      final first = await notifier.settleDebt(debt.id);
      final second = await notifier.settleDebt(debt.id);

      expect(first, isNotNull);
      expect(first!.amount, 5000);
      expect(second, isNull);
      expect(await allPayments(), hasLength(1));
    });

    test('UNDO (deletePayment) reopens the debt', () async {
      final debt = await newDebt(5000);
      final payment = await notifier.settleDebt(debt.id);

      await notifier.deletePayment(payment!.id);

      final reloaded = (await allDebts()).single;
      expect(reloaded.isPaid, isFalse);
      expect(await debts.getTotalUnpaidAmount(), 5000);
    });

    test('rethrows and records the error when the debt does not exist', () async {
      await expectLater(notifier.settleDebt(9999), throwsA(anything));

      expect(container.read(recordDebtPaymentProvider).hasError, isTrue);
    });
  });
}