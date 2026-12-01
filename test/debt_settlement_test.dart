import 'dart:math';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bizledger/core/utils/money.dart';
import 'package:bizledger/data/local/app_database.dart';
import 'package:bizledger/data/repositories/debt_payment_repository.dart';
import 'package:bizledger/data/repositories/debt_repository.dart';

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

  Future<Debt> reload(int debtId) {
    return (database.select(
      database.debts,
    )..where((d) => d.id.equals(debtId))).getSingle();
  }

  Future<List<DebtPayment>> paymentsOf(int debtId) {
    return (database.select(
      database.debtPayments,
    )..where((p) => p.debtId.equals(debtId))).get();
  }

  Future<Debt> newDebt(double amount) {
    return debts.addDebt(
      customerName: 'Ada',
      amount: amount,
      description: 'Credit sale',
    );
  }

  group('Money', () {
    test('converts to whole kobo despite floating-point noise', () {
      expect(Money.toKobo(16407.42), 1640742);
      expect(Money.toKobo(0.1 + 0.2), 30); // 0.30000000000000004 as a double
      expect(Money.fromKobo(1640742), 16407.42);
    });

    test('rejects NaN and infinity', () {
      expect(() => Money.toKobo(double.nan), throwsArgumentError);
      expect(() => Money.toKobo(double.infinity), throwsArgumentError);
    });
  });

  group('settleDebt', () {
    test(
      'records one payment for the full balance and marks it paid',
          () async {
        final debt = await newDebt(25000);

        final settlement = await payments.settleDebt(debt.id);

        expect(settlement, isNotNull);
        expect(settlement!.amount, 25000);
        expect(settlement.note, 'Settled in full');
        expect(await paymentsOf(debt.id), hasLength(1));

        final saved = await reload(debt.id);
        expect(saved.isPaid, isTrue);
        expect(saved.datePaid, isNotNull);
        expect(await debts.getTotalUnpaidAmount(), 0);
      },
    );

    test('after partial payments it records only the remainder', () async {
      final debt = await newDebt(25000);
      await payments.recordPayment(debtId: debt.id, amount: 10000);

      final settlement = await payments.settleDebt(debt.id);

      expect(settlement!.amount, 15000);
      final history = await paymentsOf(debt.id);
      expect(history.map((p) => p.amount).toList()..sort(), [10000, 15000]);
      expect((await reload(debt.id)).isPaid, isTrue);
    });

    test('on an already-settled debt writes nothing', () async {
      final debt = await newDebt(5000);
      await payments.settleDebt(debt.id);

      final second = await payments.settleDebt(debt.id); // e.g. a double tap

      expect(second, isNull);
      expect(await paymentsOf(debt.id), hasLength(1));
    });

    test('can be undone by deleting the settlement payment', () async {
      final debt = await newDebt(5000);
      final settlement = await payments.settleDebt(debt.id);

      await payments.deletePayment(settlement!.id);

      expect((await reload(debt.id)).isPaid, isFalse);
      expect(await debts.getTotalUnpaidAmount(), 5000);
    });
  });

  group('exact arithmetic', () {
    test(
      'paying the exact remaining balance works when doubles drift',
          () async {
        // With plain double arithmetic, 313753.87 - 297346.45 is computed as
        // 16407.419999999984, so typing the exact remainder (16407.42) used to
        // be rejected as "exceeds the outstanding balance".
        final debt = await newDebt(313753.87);
        await payments.recordPayment(debtId: debt.id, amount: 297346.45);

        await payments.recordPayment(debtId: debt.id, amount: 16407.42);

        expect((await reload(debt.id)).isPaid, isTrue);
        expect(await debts.getTotalUnpaidAmount(), 0);
      },
    );

    test(
      'every two-instalment split of a debt can be paid off exactly',
          () async {
        final rng = Random(42); // seeded: failures are reproducible
        for (var i = 0; i < 200; i++) {
          final owedKobo = 10000 + rng.nextInt(50000000);
          final firstKobo = 1 + rng.nextInt(owedKobo - 1);
          final debt = await newDebt(Money.fromKobo(owedKobo));

          await payments.recordPayment(
            debtId: debt.id,
            amount: Money.fromKobo(firstKobo),
          );
          await payments.recordPayment(
            debtId: debt.id,
            amount: Money.fromKobo(owedKobo - firstKobo),
          );

          expect(
            (await reload(debt.id)).isPaid,
            isTrue,
            reason: 'owed $owedKobo kobo, first payment $firstKobo kobo',
          );
        }
        expect(await debts.getTotalUnpaidAmount(), 0);
      },
    );

    test('a payment one kobo over the balance is still rejected', () async {
      final debt = await newDebt(100);

      expect(
            () => payments.recordPayment(debtId: debt.id, amount: 100.01),
        throwsArgumentError,
      );

      await payments.recordPayment(debtId: debt.id, amount: 99.99);
      expect(
            () => payments.recordPayment(debtId: debt.id, amount: 0.02),
        throwsArgumentError,
      );
      expect((await reload(debt.id)).isPaid, isFalse);
    });

    test(
      'non-finite payment amounts are rejected and nothing is stored',
          () async {
        final debt = await newDebt(1000);

        expect(
              () => payments.recordPayment(debtId: debt.id, amount: double.nan),
          throwsArgumentError,
        );
        expect(
              () =>
              payments.recordPayment(debtId: debt.id, amount: double.infinity),
          throwsArgumentError,
        );
        expect(await paymentsOf(debt.id), isEmpty);
      },
    );
  });
}