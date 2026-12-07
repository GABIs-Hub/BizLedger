import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bizledger/core/providers/today_provider.dart';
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
final selectedReportRangeProvider = StateProvider<ReportRange>(
  (ref) => ReportRange.today,
);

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
  // Start of today and start of tomorrow, from the shared provider that
  // refreshes at midnight, so "Today / This Week / This Month" can't go
  // stale if the app stays open across days.
  final (today, tomorrow) = ref.watch(todayRangeProvider);

  switch (range) {
    case ReportRange.today:
      return (today, tomorrow);
    case ReportRange.thisWeek:
      // DateTime.weekday: Monday = 1 ... Sunday = 7.
      final startOfWeek = today.subtract(Duration(days: today.weekday - 1));
      return (startOfWeek, tomorrow);
    case ReportRange.thisMonth:
      final startOfMonth = DateTime(today.year, today.month, 1);
      return (startOfMonth, tomorrow);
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

/// BUG FIX (#6): previously subtracted expenses from RAW REVENUE
/// (totalRevenueForRangeProvider), which ignores cost-of-goods-sold
/// entirely. That made Reports' "Profit" KPI disagree with the
/// Dashboard's "Today's Profit" card — which already used gross profit
/// (see dashboard_providers.dart's todaysProfitProvider) — for the
/// exact same day. Both screens now compute profit the same way:
/// gross profit (revenue minus cost-of-goods-sold, via
/// ReportRepository.watchGrossProfit) minus expenses. Same inputs,
/// same formula, same number everywhere "Profit" is shown.
final netProfitForRangeProvider = Provider<AsyncValue<double>>((ref) {
  final range = ref.watch(reportDateRangeProvider);
  final grossProfitAsync = ref.watch(grossProfitForDateRangeProvider(range));
  final expensesAsync = ref.watch(totalExpensesForRangeProvider);

  if (grossProfitAsync.isLoading && !grossProfitAsync.hasValue) {
    return const AsyncValue.loading();
  }
  if (expensesAsync.isLoading && !expensesAsync.hasValue) {
    return const AsyncValue.loading();
  }
  if (grossProfitAsync.hasError) {
    return AsyncValue.error(
      grossProfitAsync.error!,
      grossProfitAsync.stackTrace!,
    );
  }
  if (expensesAsync.hasError) {
    return AsyncValue.error(expensesAsync.error!, expensesAsync.stackTrace!);
  }
  return AsyncValue.data(grossProfitAsync.value! - expensesAsync.value!);
});

final dailyRevenueForRangeProvider = StreamProvider<List<DailyAmount>>((ref) {
  final (start, end) = ref.watch(reportDateRangeProvider);
  return ref.watch(reportRepositoryProvider).watchDailyRevenue(start, end);
});

final topSellingProductsProvider = StreamProvider<List<ProductSalesSummary>>((
  ref,
) {
  final (start, end) = ref.watch(reportDateRangeProvider);
  return ref
      .watch(reportRepositoryProvider)
      .watchTopSellingProducts(start, end);
});

final expenseBreakdownProvider = StreamProvider<List<CategoryAmount>>((ref) {
  final (start, end) = ref.watch(reportDateRangeProvider);
  return ref
      .watch(reportRepositoryProvider)
      .watchExpenseBreakdownByCategory(start, end);
});

final grossProfitForDateRangeProvider =
    StreamProvider.family<double, (DateTime, DateTime)>((ref, range) {
      final (start, end) = range;

      return ref.watch(reportRepositoryProvider).watchGrossProfit(start, end);
    });