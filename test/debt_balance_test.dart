import 'package:drift/native.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bizledger/core/providers/settings_provider.dart';
import 'package:bizledger/core/utils/money.dart';
import 'package:bizledger/data/local/app_database.dart';
import 'package:bizledger/data/local/database_provider.dart';
import 'package:bizledger/data/repositories/debt_payment_repository.dart';
import 'package:bizledger/data/repositories/debt_repository.dart';
import 'package:bizledger/features/dashboard/providers/dashboard_providers.dart';
import 'package:bizledger/features/dashboard/widgets/recent_debt_tile.dart';
import 'package:bizledger/features/debts/providers/debt_provider.dart';

Future<void> _pumpUntil(bool Function() condition) async {
  for (var i = 0; i < 300 && !condition(); i++) {
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
}

void main() {
  group('Money.remainingKobo (the one rule for "what is still owed")', () {
    test('nothing paid leaves the full amount', () {
      expect(Money.remainingKobo(5000, 0), 500000);
    });

    test('F-01: 5,000 owed with 2,000 paid leaves 3,000, not 5,000', () {
      expect(Money.remainingKobo(5000, 200000), 300000);
    });

    test('exactly paid leaves nothing', () {
      expect(Money.remainingKobo(5000, 500000), 0);
    });

    test('is never negative, even for inconsistent data', () {
      expect(Money.remainingKobo(5000, 500001), 0);
    });

    test('is exact where plain doubles drift', () {
      expect(Money.remainingKobo(313753.87, 29734645), 1640742);
      expect(Money.remainingKobo(0.30, Money.sumToKobo([0.1, 0.2])), 0);
    });
  });

  group('RecentDebtTile (the Dashboard\'s Outstanding Debts row)', () {
    final debt = Debt(
      id: 1,
      customerName: 'Ada',
      amount: 5000,
      description: 'Credit sale',
      dateCreated: DateTime(2026, 12, 1),
      isPaid: false,
    );

    Future<void> pumpTile(
      WidgetTester tester, {
      required Map<int, int> paidKobo,
    }) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = (await tester.runAsync(SharedPreferences.getInstance))!;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            paidKoboByDebtProvider.overrideWith((ref) => Stream.value(paidKobo)),
          ],
          child: MaterialApp(
            home: Scaffold(body: RecentDebtTile(debt: debt)),
          ),
        ),
      );
      await tester.pump(); // lets the payments stream deliver its value
    }

    testWidgets('shows what is still owed after a part payment', (
      tester,
    ) async {
      await pumpTile(tester, paidKobo: {1: 200000}); // ₦2,000 paid

      expect(find.text('₦3,000.00'), findsOneWidget);
      expect(find.text('of ₦5,000.00'), findsOneWidget);
      // The reported bug: the original amount shown as the balance.
      expect(find.text('₦5,000.00'), findsNothing);
    });

    testWidgets('shows the full amount when nothing has been paid', (
      tester,
    ) async {
      await pumpTile(tester, paidKobo: {});

      expect(find.text('₦5,000.00'), findsOneWidget);
      expect(find.textContaining('of ₦'), findsNothing);
    });

    testWidgets('only counts payments made against THIS debt', (tester) async {
      await pumpTile(tester, paidKobo: {2: 200000}); // someone else's payment

      expect(find.text('₦5,000.00'), findsOneWidget);
    });

    testWidgets('never shows a negative balance', (tester) async {
      await pumpTile(tester, paidKobo: {1: 600000}); // more than owed

      expect(find.text('₦0.00'), findsOneWidget);
    });
  });

  group('the Dashboard total and its rows agree', () {
    late AppDatabase database;
    late ProviderContainer container;
    late DebtRepository debts;
    late DebtPaymentRepository payments;

    setUp(() {
      database = AppDatabase.forTesting(NativeDatabase.memory());
      debts = DebtRepository(database);
      payments = DebtPaymentRepository(database);
      container = ProviderContainer(
        overrides: [appDatabaseProvider.overrideWithValue(database)],
      );
      addTearDown(() async {
        container.dispose();
        await database.close();
      });
    });

    Future<Debt> newDebt(String name, double amount) {
      return debts.addDebt(
        customerName: name,
        amount: amount,
        description: 'Credit sale',
      );
    }

    test('the KPI card equals the sum of the rows beneath it', () async {
      final ada = await newDebt('Ada', 5000);
      final bola = await newDebt('Bola', 12000.50);
      await newDebt('Chidi', 800); // no payments
      final dayo = await newDebt('Dayo', 3000);

      await payments.recordPayment(debtId: ada.id, amount: 2000); // part
      await payments.recordPayment(debtId: bola.id, amount: 0.10); // float trap
      await payments.recordPayment(debtId: bola.id, amount: 0.20);
      await payments.settleDebt(dayo.id); // fully paid: must not appear

      container.listen(totalOutstandingDebtProvider, (_, _) {});
      container.listen(recentDebtsForDashboardProvider, (_, _) {});
      container.listen(paidKoboByDebtProvider, (_, _) {});

      // Expected, worked out by hand: 3,000 + 12,000.20 + 800 = 15,800.20.
      const expectedKobo = 300000 + 1200020 + 80000;
      await _pumpUntil(
        () =>
            container.read(totalOutstandingDebtProvider).valueOrNull ==
            Money.fromKobo(expectedKobo),
      );

      final kpi = container.read(totalOutstandingDebtProvider).valueOrNull!;
      final rows = container.read(recentDebtsForDashboardProvider).valueOrNull!;
      final paid = container.read(paidKoboByDebtProvider).valueOrNull!;
      final rowsTotalKobo = rows.fold<int>(
        0,
        (sum, d) => sum + Money.remainingKobo(d.amount, paid[d.id] ?? 0),
      );

      expect(rows.map((d) => d.customerName), isNot(contains('Dayo')));
      expect(Money.toKobo(kpi), expectedKobo);
      expect(rowsTotalKobo, expectedKobo);
      expect(Money.toKobo(kpi), rowsTotalKobo);
    });
  });
}