// lib/data/repositories/report_repository.dart
import 'package:drift/drift.dart';
import 'package:bizledger/data/local/app_database.dart';
import 'package:bizledger/data/models/report_models.dart';

/// Unlike ProductRepository/SaleRepository/etc., this repository doesn't
/// "own" a single table. It composes data across Sales, SaleItems, and
/// Expenses to answer analytical questions none of the other
/// repositories are individually responsible for. Cramming this logic
/// into, say, SaleRepository would blur what that repository is for
/// (Sale CRUD) with what this one is for (Reports-specific number
/// crunching) — that's why it's a separate class.
class ReportRepository {
  final AppDatabase _db;
  ReportRepository(this._db);

  Stream<List<Sale>> _watchSalesInRange(DateTime start, DateTime end) {
    return (_db.select(_db.sales)
      ..where((s) =>
      s.date.isBiggerOrEqualValue(start) &
      s.date.isSmallerThanValue(end)))
        .watch();
  }

  Stream<List<Expense>> _watchExpensesInRange(DateTime start, DateTime end) {
    return (_db.select(_db.expenses)
      ..where((e) =>
      e.date.isBiggerOrEqualValue(start) &
      e.date.isSmallerThanValue(end)))
        .watch();
  }

  Stream<double> watchTotalRevenue(DateTime start, DateTime end) {
    return _watchSalesInRange(start, end)
        .map((sales) => sales.fold<double>(0.0, (sum, s) => sum + s.total));
  }

  Stream<double> watchTotalExpenses(DateTime start, DateTime end) {
    return _watchExpensesInRange(start, end)
        .map((expenses) => expenses.fold<double>(0.0, (sum, e) => sum + e.amount));
  }

  /// Groups sales by calendar day, in Dart rather than SQL.
  ///
  /// SQLite can group by date, but doing it through Drift's typed query
  /// builder gets awkward fast, and at BizLedger's realistic data volume
  /// (one small business's sales over at most a month), fetching the
  /// range and grouping in memory is simpler to read, debug, and modify
  /// than fighting date-truncation SQL — with no meaningful performance
  /// cost at this scale.
  Stream<List<DailyAmount>> watchDailyRevenue(DateTime start, DateTime end) {
    return _watchSalesInRange(start, end).map((sales) {
      final totals = <DateTime, double>{};
      for (final sale in sales) {
        final day = DateTime(sale.date.year, sale.date.month, sale.date.day);
        totals[day] = (totals[day] ?? 0) + sale.total;
      }
      final result = totals.entries
          .map((e) => DailyAmount(date: e.key, amount: e.value))
          .toList()
        ..sort((a, b) => a.date.compareTo(b.date));
      return result;
    });
  }

  /// Top-selling products by quantity within the range.
  ///
  /// This is the one query that genuinely needs a SQL join: SaleItems
  /// has no date column of its own — its date lives on the parent Sale
  /// row, so filtering "items sold this week" means joining SaleItems
  /// to Sales first, then filtering on Sales.date.
  Stream<List<ProductSalesSummary>> watchTopSellingProducts(
      DateTime start,
      DateTime end, {
        int limit = 5,
      }) {
    final query = _db.select(_db.saleItems).join([
      innerJoin(_db.sales, _db.sales.id.equalsExp(_db.saleItems.saleId)),
    ])
      ..where(_db.sales.date.isBiggerOrEqualValue(start) &
      _db.sales.date.isSmallerThanValue(end));

    return query.watch().map((rows) {
      final summaries = <String, ProductSalesSummary>{};
      for (final row in rows) {
        final item = row.readTable(_db.saleItems);
        final existing = summaries[item.productName];
        summaries[item.productName] = ProductSalesSummary(
          productName: item.productName,
          quantitySold: (existing?.quantitySold ?? 0) + item.quantity,
          revenue: (existing?.revenue ?? 0) + (item.sellingPrice * item.quantity),
        );
      }
      final sorted = summaries.values.toList()
        ..sort((a, b) => b.quantitySold.compareTo(a.quantitySold));
      return sorted.take(limit).toList();
    });
  }

  Stream<List<CategoryAmount>> watchExpenseBreakdownByCategory(
      DateTime start,
      DateTime end,
      ) {
    return _watchExpensesInRange(start, end).map((expenses) {
      final totals = <String, double>{};
      for (final expense in expenses) {
        totals[expense.category] = (totals[expense.category] ?? 0) + expense.amount;
      }
      final result = totals.entries
          .map((e) => CategoryAmount(category: e.key, amount: e.value))
          .toList()
        ..sort((a, b) => b.amount.compareTo(a.amount));
      return result;
    });
  }

  /// Gross profit = Σ (sellingPrice − costPrice) × quantity, across every
  /// sale item sold within [start, end).
  ///
  /// This is a genuine 3-way join — SaleItems has no date of its own (it
  /// lives on the parent Sale), and it has no cost basis of its own
  /// either (that lives on Product). Both joins are necessary just to
  /// answer "how much did we actually make," which is exactly why this
  /// number couldn't be derived by watching a single existing stream the
  /// way todaysTotalProvider now can.
  Stream<double> watchGrossProfit(DateTime start, DateTime end) {
    final query = _db.select(_db.saleItems).join([
      innerJoin(_db.sales, _db.sales.id.equalsExp(_db.saleItems.saleId)),
      innerJoin(_db.products, _db.products.id.equalsExp(_db.saleItems.productId)),
    ])
      ..where(_db.sales.date.isBiggerOrEqualValue(start) &
      _db.sales.date.isSmallerThanValue(end));

    return query.watch().map((rows) {
      double grossProfit = 0.0;

      for (final row in rows) {
        final item = row.readTable(_db.saleItems);
        final product = row.readTable(_db.products);

        // See the class-level note above: null cost is "unknown," never
        // "zero." Assuming zero cost here would overstate profit on
        // exactly the products we know the least about, which is the
        // wrong direction to be wrong in for a bookkeeping app. We
        // exclude the item rather than guess.
        if (product.costPrice == null) continue;

        grossProfit += (item.sellingPrice - product.costPrice!) * item.quantity;
      }

      return grossProfit;
    });
  }

}