// lib/features/reports/widgets/revenue_vs_expenses_chart.dart
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:bizledger/core/theme/app_theme.dart';
import 'package:bizledger/features/reports/providers/report_providers.dart';
import 'report_chart_helpers.dart';

/// A simple two-bar comparison: total Revenue vs total Expenses for
/// whatever range is currently selected.
class RevenueVsExpensesChart extends ConsumerWidget {
  const RevenueVsExpensesChart({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final revenueAsync = ref.watch(totalRevenueForRangeProvider);
    final expensesAsync = ref.watch(totalExpensesForRangeProvider);

    return ReportChartCard(
      child: revenueAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => const ReportEmptyMessage('Could not load comparison'),
        data: (revenue) => expensesAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) =>
              const ReportEmptyMessage('Could not load comparison'),
          data: (expenses) {
            if (revenue == 0 && expenses == 0) {
              return const ReportEmptyMessage('No activity in this period yet');
            }

            final highest = revenue > expenses ? revenue : expenses;

            return BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: highest * 1.2,
                gridData: const FlGridData(show: false),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  leftTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) => Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          value == 0 ? 'Revenue' : 'Expenses',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    ),
                  ),
                ),
                barGroups: [
                  BarChartGroupData(
                    x: 0,
                    barRods: [
                      BarChartRodData(
                        toY: revenue,
                        color: AppTheme.primaryTeal,
                        width: 32,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ],
                  ),
                  BarChartGroupData(
                    x: 1,
                    barRods: [
                      BarChartRodData(
                        toY: expenses,
                        color: AppTheme.coral,
                        width: 32,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
