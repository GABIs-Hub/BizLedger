import 'package:flutter/material.dart';
import 'package:bizledger/core/theme/app_theme.dart';
import 'package:bizledger/shared/widgets/app_drawer.dart';
import 'package:bizledger/features/reports/widgets/report_range_selector.dart';
import 'package:bizledger/features/reports/widgets/report_kpi_row.dart';
import 'package:bizledger/features/reports/widgets/report_chart_helpers.dart';
import 'package:bizledger/features/reports/widgets/revenue_trend_chart.dart';
import 'package:bizledger/features/reports/widgets/revenue_vs_expenses_chart.dart';
import 'package:bizledger/features/reports/widgets/top_products_list.dart';
import 'package:bizledger/features/reports/widgets/expense_breakdown_chart.dart';
import 'package:bizledger/shared/widgets/app_route_leading.dart';

/// SRS §3.7 / UI-UX §7.5. Full Reports feature: preset date range
/// selector, revenue/expense/profit KPIs, a revenue trend line chart,
/// a revenue-vs-expenses comparison, top-selling products, and an
/// expense category breakdown — every section reactively scoped to
/// whichever range is currently selected.
class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Reports'),
        leading: const AppRouteLeading(hasDrawer: true),
      ),
      drawer: const AppDrawer(),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          ReportRangeSelector(),
          SizedBox(height: 20),
          ReportKpiRow(),
          SizedBox(height: 24),
          ReportSectionTitle('Revenue Trend'),
          SizedBox(height: 12),
          RevenueTrendChart(),
          SizedBox(height: 24),
          ReportSectionTitle('Revenue vs Expenses'),
          SizedBox(height: 12),
          RevenueVsExpensesChart(),
          SizedBox(height: 24),
          ReportSectionTitle('Top-Selling Products'),
          SizedBox(height: 12),
          TopProductsList(),
          SizedBox(height: 24),
          ReportSectionTitle('Expense Breakdown'),
          SizedBox(height: 12),
          ExpenseBreakdownChart(),
          SizedBox(height: 24),
        ],
      ),
    );
  }
}
