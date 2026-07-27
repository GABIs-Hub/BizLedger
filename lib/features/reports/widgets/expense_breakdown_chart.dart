// lib/features/reports/widgets/expense_breakdown_chart.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
// import 'package:intl/intl.dart';
import 'package:bizledger/core/theme/app_theme.dart';
import 'package:bizledger/features/reports/providers/report_providers.dart';
import 'package:bizledger/core/utils/currency_formatter.dart';
import 'report_chart_helpers.dart';

/// A pie chart breaking down expenses by category for the currently
/// selected range, with a legend beneath it — a pie chart alone can't
/// label which color belongs to which category once there are more
/// than 2-3 slices.
class ExpenseBreakdownChart extends ConsumerWidget {
  const ExpenseBreakdownChart({super.key});

  /// Cycled through by index — if there are ever more categories than
  /// colors, colors repeat (a 6th category would reuse the 1st color).
  static const _palette = [
    AppTheme.coral,
    AppTheme.primaryTeal,
    AppTheme.gold,
    AppTheme.skyBlue,
    AppTheme.darkTeal,
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final breakdownAsync = ref.watch(expenseBreakdownProvider);

    return breakdownAsync.when(
      loading: () => const ReportChartCard(
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => const ReportChartCard(
        child: ReportEmptyMessage('Could not load breakdown'),
      ),
      data: (categories) {
        if (categories.isEmpty) {
          return const ReportChartCard(
            child: ReportEmptyMessage('No expenses in this period yet'),
          );
        }

        final total = categories.fold<double>(0.0, (sum, c) => sum + c.amount);
        // Guard against a division by zero in the percentage calc below —
        // possible in principle if every category summed to exactly 0.0.
        final safeTotal = total == 0 ? 1.0 : total;

        return Column(
          children: [
            ReportChartCard(
              child: PieChart(
                PieChartData(
                  sectionsSpace: 2,
                  centerSpaceRadius: 40,
                  sections: [
                    for (var i = 0; i < categories.length; i++)
                      PieChartSectionData(
                        value: categories[i].amount,
                        color: _palette[i % _palette.length],
                        title:
                        '${(categories[i].amount / safeTotal * 100).toStringAsFixed(0)}%',
                        radius: 60,
                        titleStyle: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            ...categories.asMap().entries.map((entry) {
              final color = _palette[entry.key % _palette.length];
              final category = entry.value;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        category.category,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                    Text(
                      category.amount.toNaira,
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              );
            }),
          ],
        );
      },
    );
  }
}