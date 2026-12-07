import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bizledger/core/providers/today_provider.dart';
import 'package:bizledger/data/local/app_database.dart';
import 'package:bizledger/data/local/database_provider.dart';
import 'package:bizledger/features/expenses/models/expense_filter.dart';
import 'package:bizledger/features/expenses/providers/expense_providers.dart';

Future<void> _pumpUntil(bool Function() condition) async {
  for (var i = 0; i < 200 && !condition(); i++) {
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ExpenseFilter rules', () {
    // Wednesday 2 Dec 2026, as todayRangeProvider would supply it.
    final today = DateTime(2026, 12, 2);
    final tomorrow = DateTime(2026, 12, 3);

    bool matches(ExpenseFilter f, DateTime date, String category) => f.matches(
      date: date,
      category: category,
      today: today,
      tomorrow: tomorrow,
    );

    test('an untouched filter is inactive and matches everything', () {
      const filter = ExpenseFilter();
      expect(filter.isActive, isFalse);
      expect(matches(filter, DateTime(2020, 1, 1), 'Rent'), isTrue);
    });

    test('Today covers the calendar day, not the last 24 hours', () {
      const filter = ExpenseFilter(dateFilter: ExpenseDateFilter.today);
      expect(matches(filter, DateTime(2026, 12, 2, 0, 0), 'Rent'), isTrue);
      expect(matches(filter, DateTime(2026, 12, 2, 23, 59, 59), 'Rent'), isTrue);
      expect(matches(filter, DateTime(2026, 12, 1, 23, 59, 59), 'Rent'), isFalse);
      expect(matches(filter, DateTime(2026, 12, 1, 20, 0), 'Rent'), isFalse);
      expect(matches(filter, DateTime(2026, 12, 3), 'Rent'), isFalse);
    });

    test('This week starts on Monday', () {
      const filter = ExpenseFilter(dateFilter: ExpenseDateFilter.thisWeek);
      expect(filter.dateRange(today: today, tomorrow: tomorrow)!.$1, DateTime(2026, 11, 30));
      expect(matches(filter, DateTime(2026, 11, 30), 'Rent'), isTrue);
      expect(matches(filter, DateTime(2026, 11, 29, 23, 59), 'Rent'), isFalse);
      // Sunday: the week began six days earlier.
      expect(
        filter.dateRange(today: DateTime(2026, 12, 6), tomorrow: DateTime(2026, 12, 7))!.$1,
        DateTime(2026, 11, 30),
      );
      // Across a year boundary.
      expect(
        filter.dateRange(today: DateTime(2027, 1, 1), tomorrow: DateTime(2027, 1, 2))!.$1,
        DateTime(2026, 12, 28),
      );
    });

    test('This month starts on the 1st', () {
      const filter = ExpenseFilter(dateFilter: ExpenseDateFilter.thisMonth);
      expect(matches(filter, DateTime(2026, 12, 1), 'Rent'), isTrue);
      expect(matches(filter, DateTime(2026, 11, 30, 23, 59), 'Rent'), isFalse);
    });

    test('categories: empty means all, otherwise only the chosen ones', () {
      expect(matches(const ExpenseFilter(), DateTime(2026, 1, 1), 'Salary'), isTrue);
      const filter = ExpenseFilter(categories: {'Rent', 'Fuel'});
      expect(filter.isActive, isTrue);
      expect(matches(filter, DateTime(2026, 1, 1), 'Fuel'), isTrue);
      expect(matches(filter, DateTime(2026, 1, 1), 'Salary'), isFalse);
    });

    test('date and category must both match', () {
      const filter = ExpenseFilter(
        dateFilter: ExpenseDateFilter.today,
        categories: {'Rent'},
      );
      expect(matches(filter, DateTime(2026, 12, 2, 9), 'Rent'), isTrue);
      expect(matches(filter, DateTime(2026, 12, 2, 9), 'Fuel'), isFalse);
      expect(matches(filter, DateTime(2026, 12, 1, 9), 'Rent'), isFalse);
    });

    test('filters with the same content are equal', () {
      expect(
        const ExpenseFilter(categories: {'A', 'B'}),
        const ExpenseFilter(categories: {'B', 'A'}),
      );
      expect(
        const ExpenseFilter(),
        isNot(const ExpenseFilter(dateFilter: ExpenseDateFilter.today)),
      );
    });
  });

  group('filtering real expenses', () {
    late AppDatabase database;
    late ProviderContainer container;
    var now = DateTime(2026, 12, 2, 12);

    Future<void> addExpense(double amount, String category, DateTime date) {
      return database.into(database.expenses).insert(
        ExpensesCompanion.insert(
          amount: amount,
          category: category,
          date: Value(date),
        ),
      );
    }

    List<double> shown() {
      final list = container.read(filteredExpensesProvider).valueOrNull ?? [];
      return list.map((e) => e.amount).toList()..sort();
    }

    setUp(() async {
      now = DateTime(2026, 12, 2, 12);
      database = AppDatabase.forTesting(NativeDatabase.memory());
      container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          clockProvider.overrideWithValue(() => now),
        ],
      );
      addTearDown(() async {
        container.dispose();
        await database.close();
      });
      // Both providers are autoDispose: a listener keeps them (and the filter
      // they depend on) alive for the whole test.
      container.listen(filteredExpensesProvider, (_, _) {});

      await addExpense(1000, 'Rent', DateTime(2026, 12, 2, 9)); // today
      await addExpense(500, 'Fuel', DateTime(2026, 12, 1, 10)); // yesterday
      await addExpense(2000, 'Rent', DateTime(2026, 11, 30, 8)); // Monday
      await addExpense(3000, 'Salary', DateTime(2026, 11, 15, 8)); // earlier
      await _pumpUntil(() => shown().length == 4);
    });

    Future<void> setFilter(ExpenseFilter filter, List<double> expected) async {
      container.read(expenseFilterProvider.notifier).state = filter;
      await _pumpUntil(() {
        return shown().join(',') == expected.join(',');
      });
    }

    test('shows everything until a filter is set', () {
      expect(shown(), [500, 1000, 2000, 3000]);
    });

    test('date presets', () async {
      await setFilter(
        const ExpenseFilter(dateFilter: ExpenseDateFilter.today),
        [1000],
      );
      expect(shown(), [1000]);
      await setFilter(
        const ExpenseFilter(dateFilter: ExpenseDateFilter.thisWeek),
        [500, 1000, 2000],
      );
      expect(shown(), [500, 1000, 2000]);
      await setFilter(
        const ExpenseFilter(dateFilter: ExpenseDateFilter.thisMonth),
        [500, 1000],
      );
      expect(shown(), [500, 1000]);
    });

    test('categories, alone and combined with a date', () async {
      await setFilter(
        const ExpenseFilter(categories: {'Rent'}),
        [1000, 2000],
      );
      expect(shown(), [1000, 2000]);
      await setFilter(
        const ExpenseFilter(
          dateFilter: ExpenseDateFilter.today,
          categories: {'Rent'},
        ),
        [1000],
      );
      expect(shown(), [1000]);
    });

    test('only categories that have expenses are offered, A to Z', () {
      expect(container.read(expenseCategoriesInUseProvider), [
        'Fuel',
        'Rent',
        'Salary',
      ]);
    });

    test('"Today" moves on when the app stays open past midnight', () async {
      await setFilter(
        const ExpenseFilter(dateFilter: ExpenseDateFilter.today),
        [1000],
      );
      expect(shown(), [1000]);

      now = DateTime(2026, 12, 3, 8); // next morning; the app was never closed
      WidgetsBinding.instance.handleAppLifecycleStateChanged(
        AppLifecycleState.resumed,
      );

      await _pumpUntil(() => shown().isEmpty);
      expect(shown(), isEmpty);
    });
  });

  group('editing an expense', () {
    late AppDatabase database;

    setUp(() {
      database = AppDatabase.forTesting(NativeDatabase.memory());
    });

    tearDown(() async {
      await database.close();
    });

    test('keeps the original date and can clear optional fields', () async {
      final original = DateTime(2026, 11, 20, 14, 30);
      await database.into(database.expenses).insert(
        ExpensesCompanion.insert(
          amount: 1500,
          category: 'Fuel',
          description: const Value('Generator diesel'),
          paymentMethod: const Value('cash'),
          date: Value(original),
        ),
      );
      final saved = await database.select(database.expenses).getSingle();

      // Exactly what the Edit screen does on Save.
      await database
          .update(database.expenses)
          .replace(
            saved.copyWith(
              amount: 2500,
              category: 'Transport',
              description: const Value(null),
              paymentMethod: const Value(null),
            ),
          );

      final edited = await database.select(database.expenses).getSingle();
      expect(edited.amount, 2500);
      expect(edited.category, 'Transport');
      expect(edited.description, isNull);
      expect(edited.paymentMethod, isNull);
      expect(edited.date, original);
    });
  });
}