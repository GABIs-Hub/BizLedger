import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bizledger/core/providers/today_provider.dart';
import 'package:bizledger/core/utils/date_range.dart';
import 'package:bizledger/data/local/app_database.dart';
import 'package:bizledger/data/local/database_provider.dart';
import 'package:bizledger/data/repositories/debt_payment_repository.dart';
import 'package:bizledger/data/repositories/debt_repository.dart';
import 'package:bizledger/data/repositories/product_repository.dart';
import 'package:bizledger/data/repositories/sale_repository.dart';
import 'package:bizledger/features/reports/providers/report_providers.dart';
import 'package:bizledger/features/sales/providers/sale_providers.dart';

/// Waits (in real time) until [condition] holds, giving up after ~2 seconds
/// so a failing test fails fast instead of hanging.
Future<void> _pumpUntil(bool Function() condition) async {
  for (var i = 0; i < 200 && !condition(); i++) {
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
}

void _appResumes() {
  WidgetsBinding.instance.handleAppLifecycleStateChanged(
    AppLifecycleState.resumed,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('DateRangeUtils.today', () {
    test('spans midnight to midnight for any time of day', () {
      final (start, end) = DateRangeUtils.today(
        now: DateTime(2026, 12, 2, 15, 30),
      );
      expect(start, DateTime(2026, 12, 2));
      expect(end, DateTime(2026, 12, 3));
    });

    test('rolls over the end of a month and a year', () {
      final (_, endOfNovember) = DateRangeUtils.today(
        now: DateTime(2026, 11, 30, 9),
      );
      final (_, endOfYear) = DateRangeUtils.today(
        now: DateTime(2026, 12, 31, 23, 59),
      );
      expect(endOfNovember, DateTime(2026, 12, 1));
      expect(endOfYear, DateTime(2027, 1, 1));
    });
  });

  group('todayRangeProvider', () {
    var now = DateTime(2026, 12, 2, 12);

    ProviderContainer makeContainer() {
      final container = ProviderContainer(
        overrides: [clockProvider.overrideWithValue(() => now)],
      );
      addTearDown(container.dispose);
      return container;
    }

    test('moves to the new day when the app resumes after midnight', () {
      now = DateTime(2026, 12, 2, 23, 0);
      final container = makeContainer();
      expect(container.read(todayRangeProvider).$1, DateTime(2026, 12, 2));

      // The phone slept through midnight; its timer never fired.
      now = DateTime(2026, 12, 3, 7, 0);
      _appResumes();

      expect(container.read(todayRangeProvider).$1, DateTime(2026, 12, 3));
    });

    testWidgets('moves to the new day when midnight passes while the app is open', (
      tester,
    ) async {
      now = DateTime(2026, 12, 2, 23, 59);
      final container = ProviderContainer(
        overrides: [clockProvider.overrideWithValue(() => now)],
      );
      expect(container.read(todayRangeProvider).$1, DateTime(2026, 12, 2));

      now = DateTime(2026, 12, 3, 0, 0, 30);
      await tester.pump(const Duration(minutes: 2)); // fires the midnight timer

      expect(container.read(todayRangeProvider).$1, DateTime(2026, 12, 3));
      container.dispose(); // cancels the timer scheduled for the next midnight
    });

    test('Reports presets follow the shared range', () {
      now = DateTime(2026, 12, 2, 12); // a Wednesday
      final container = makeContainer();

      expect(container.read(reportDateRangeProvider), (
        DateTime(2026, 12, 2),
        DateTime(2026, 12, 3),
      ));

      container.read(selectedReportRangeProvider.notifier).state =
          ReportRange.thisWeek;
      expect(container.read(reportDateRangeProvider), (
        DateTime(2026, 11, 30), // Monday
        DateTime(2026, 12, 3),
      ));

      container.read(selectedReportRangeProvider.notifier).state =
          ReportRange.thisMonth;
      expect(container.read(reportDateRangeProvider), (
        DateTime(2026, 12, 1),
        DateTime(2026, 12, 3),
      ));

      // Next morning, app never closed.
      now = DateTime(2026, 12, 3, 8);
      _appResumes();
      expect(container.read(reportDateRangeProvider), (
        DateTime(2026, 12, 1),
        DateTime(2026, 12, 4),
      ));
    });
  });

  group('dashboard revenue (against a real in-memory database)', () {
    late AppDatabase database;

    setUp(() {
      database = AppDatabase.forTesting(NativeDatabase.memory());
    });

    tearDown(() async {
      await database.close();
    });

    test('updates as sales are made, with no refresh and no restart', () async {
      final container = ProviderContainer(
        overrides: [appDatabaseProvider.overrideWithValue(database)],
      );
      addTearDown(container.dispose);

      final totals = <double>[];
      container.listen<AsyncValue<double>>(todaysTotalProvider, (_, next) {
        final value = next.valueOrNull;
        if (value != null) totals.add(value);
      }, fireImmediately: true);

      await _pumpUntil(() => totals.isNotEmpty);
      expect(totals.last, 0);

      final products = ProductRepository(database);
      final debts = DebtRepository(database);
      final sales = SaleRepository(
        database,
        debts,
        DebtPaymentRepository(database),
      );
      final bread = await products.createProduct(
        name: 'Bread',
        sellingPrice: 700,
        costPrice: 500,
        quantity: 20,
        threshold: 5,
      );

      await sales.createSale(
        items: [CartItem(product: bread, quantity: 3)],
        paymentType: 'cash',
      );
      await _pumpUntil(() => totals.last == 2100);
      expect(totals.last, 2100);

      await sales.createSale(
        items: [CartItem(product: bread, quantity: 1)],
        paymentType: 'cash',
      );
      await _pumpUntil(() => totals.last == 2800);
      expect(totals.last, 2800);
    });

    test('moves to the new day when the app stays open overnight', () async {
      var now = DateTime(2026, 12, 2, 12);
      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          clockProvider.overrideWithValue(() => now),
        ],
      );
      addTearDown(container.dispose);

      // One sale dated today, one dated tomorrow.
      await database
          .into(database.sales)
          .insert(
            SalesCompanion.insert(
              total: 500,
              paymentType: 'cash',
              date: Value(DateTime(2026, 12, 2, 9)),
            ),
          );
      await database
          .into(database.sales)
          .insert(
            SalesCompanion.insert(
              total: 900,
              paymentType: 'cash',
              date: Value(DateTime(2026, 12, 3, 9)),
            ),
          );

      final totals = <double>[];
      container.listen<AsyncValue<double>>(todaysTotalProvider, (_, next) {
        final value = next.valueOrNull;
        if (value != null) totals.add(value);
      }, fireImmediately: true);

      await _pumpUntil(() => totals.isNotEmpty);
      expect(totals.last, 500);

      // Next morning. The app was never closed: this used to keep showing
      // yesterday's 500 forever.
      now = DateTime(2026, 12, 3, 8);
      _appResumes();

      await _pumpUntil(() => totals.last == 900);
      expect(totals.last, 900);
    });
  });
}