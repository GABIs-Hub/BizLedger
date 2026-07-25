import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bizledger/data/local/database_provider.dart';
import 'package:bizledger/data/repositories/report_repository.dart';
import 'package:bizledger/data/models/report_models.dart';

enum ReportRange { today, thisWeek, thisMonth }

extension ReportRangeLabel on ReportRange {
  String get label {
    switch (this) {
      case ReportRange.today:
        return 'Today';
      case ReportRange.thisWeek:
        return 'This Week';
      case ReportRange.thisMonth:
        return 'This Month';
    }
  }
}

/// Which preset range is currently selected on the Reports screen.
final selectedReportRangeProvider =
StateProvider<ReportRange>((ref) => ReportRange.today);

/// Converts the selected enum into a concrete [start, end) DateTime pair.
///
/// Returns a Dart *record* — `(DateTime, DateTime)` — rather than two
/// separate providers or a small custom class. Start and end are never
/// meaningfully useful apart from each other, so bundling them avoids
/// the two ever silently falling out of sync, and a record is the
/// lightest-weight tool for "just group these two values" when you
/// don't need a full named class with its own methods.
final reportDateRangeProvider = Provider<(DateTime, DateTime)>((ref) {
  final range = ref.watch(selectedReportRangeProvider);
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);

  switch (range) {
    case ReportRange.today:
      return (today, today.add(const Duration(days: 1)));
    case ReportRange.thisWeek:
    // DateTime.weekday: Monday = 1 ... Sunday = 7.
      final startOfWeek = today.subtract(Duration(days: today.weekday - 1));
      return (startOfWeek, today.add(const Duration(days: 1)));
    case ReportRange.thisMonth:
      final startOfMonth = DateTime(today.year, today.month, 1);
      return (startOfMonth, today.add(const Duration(days: 1)));
  }
});

final reportRepositoryProvider = Provider<ReportRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return ReportRepository(db);
});

final totalRevenueForRangeProvider = StreamProvider<double>((ref) {
  final (start, end) = ref.watch(reportDateRangeProvider);
  return ref.watch(reportRepositoryProvider).watchTotalRevenue(start, end);
});

final totalExpensesForRangeProvider = StreamProvider<double>((ref) {
  final (start, end) = ref.watch(reportDateRangeProvider);
  return ref.watch(reportRepositoryProvider).watchTotalExpenses(start, end);
});

/// Same manual AsyncValue-combining pattern as the Dashboard's
/// todaysProfitProvider — same reasoning applies here: no built-in
/// "zip two AsyncValues" helper exists in Riverpod, so loading/error
/// states are checked by hand before subtracting the two real values.
final netProfitForRangeProvider = Provider<AsyncValue<double>>((ref) {
  final revenueAsync = ref.watch(totalRevenueForRangeProvider);
  final expensesAsync = ref.watch(totalExpensesForRangeProvider);

  if (revenueAsync.isLoading && !revenueAsync.hasValue) {
    return const AsyncValue.loading();
  }
  if (expensesAsync.isLoading && !expensesAsync.hasValue) {
    return const AsyncValue.loading();
  }
  if (revenueAsync.hasError) {
    return AsyncValue.error(revenueAsync.error!, revenueAsync.stackTrace!);
  }
  if (expensesAsync.hasError) {
    return AsyncValue.error(expensesAsync.error!, expensesAsync.stackTrace!);
  }
  return AsyncValue.data(revenueAsync.value! - expensesAsync.value!);
});

final dailyRevenueForRangeProvider = StreamProvider<List<DailyAmount>>((ref) {
  final (start, end) = ref.watch(reportDateRangeProvider);
  return ref.watch(reportRepositoryProvider).watchDailyRevenue(start, end);
});

final topSellingProductsProvider =
StreamProvider<List<ProductSalesSummary>>((ref) {
  final (start, end) = ref.watch(reportDateRangeProvider);
  return ref.watch(reportRepositoryProvider).watchTopSellingProducts(start, end);
});

final expenseBreakdownProvider = StreamProvider<List<CategoryAmount>>((ref) {
  final (start, end) = ref.watch(reportDateRangeProvider);
  return ref.watch(reportRepositoryProvider).watchExpenseBreakdownByCategory(start, end);
});

final grossProfitForDateRangeProvider =
StreamProvider.family<double, (DateTime, DateTime)>((ref, range) {
  final (start, end) = range;

  return ref
      .watch(reportRepositoryProvider)
      .watchGrossProfit(start, end);
});