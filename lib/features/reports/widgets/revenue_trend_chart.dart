// lib/features/reports/widgets/revenue_trend_chart.dart
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:bizledger/core/theme/app_theme.dart';
import 'package:bizledger/features/reports/providers/report_providers.dart';
import 'report_chart_helpers.dart';

/// A line chart of daily revenue across the currently selected range.
class RevenueTrendChart extends ConsumerWidget {
  const RevenueTrendChart({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dailyAsync = ref.watch(dailyRevenueForRangeProvider);

    return ReportChartCard(
      child: dailyAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => const ReportEmptyMessage('Could not load trend'),
        data: (daily) {
          if (daily.isEmpty) {
            return const ReportEmptyMessage('No sales in this period yet');
          }

          final spots = <FlSpot>[
            for (var i = 0; i < daily.length; i++)
              FlSpot(i.toDouble(), daily[i].amount),
          ];

          // Guard against a flat/zero line — a maxY of 0 makes
          // fl_chart's internal scale calculations misbehave.
          final highestDay = daily
              .map((d) => d.amount)
              .reduce((a, b) => a > b ? a : b);

          return LineChart(
            LineChartData(
              gridData: const FlGridData(show: false),
              borderData: FlBorderData(show: false),
              titlesData: const FlTitlesData(
                topTitles: AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                rightTitles: AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
              ),
              minY: 0,
              maxY: highestDay == 0 ? 1 : highestDay * 1.2,
              lineBarsData: [
                LineChartBarData(
                  spots: spots,
                  isCurved: true,
                  color: AppTheme.primaryTeal,
                  barWidth: 3,
                  dotData: const FlDotData(show: false),
                  belowBarData: BarAreaData(
                    show: true,
                    color: AppTheme.primaryTeal.withValues(alpha: 0.1),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
