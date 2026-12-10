// lib/features/reports/widgets/report_kpi_row.dart
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:bizledger/shared/widgets/private_amount.dart';
import 'package:bizledger/core/theme/app_theme.dart';
import 'package:bizledger/features/reports/providers/report_providers.dart';

/// The three-card row: Revenue, Expenses, Profit — all scoped to
/// whichever range is currently selected via [ReportRangeSelector].
class ReportKpiRow extends ConsumerWidget {
  const ReportKpiRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final revenue = ref.watch(totalRevenueForRangeProvider);
    final expenses = ref.watch(totalExpensesForRangeProvider);
    final profit = ref.watch(netProfitForRangeProvider);

    return Row(
      children: [
        Expanded(
          child: _KpiCard(
            label: 'Revenue',
            value: revenue,
            color: AppTheme.primaryTeal,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _KpiCard(
            label: 'Expenses',
            value: expenses,
            color: AppTheme.coral,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _KpiCard(
            label: 'Profit',
            value: profit,
            color: AppTheme.darkTeal,
          ),
        ),
      ],
    );
  }
}

class _KpiCard extends StatelessWidget {
  final String label;
  final AsyncValue<double> value;
  final Color color;

  const _KpiCard({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryText.withValues(alpha: 0.05),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: AppTheme.secondaryText),
          ),
          const SizedBox(height: 4),
          value.when(
            loading: () => const SizedBox(
              height: 18,
              width: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            error: (_, __) => const Icon(
              Icons.error_outline,
              color: AppTheme.coral,
              size: 18,
            ),
            data: (v) => PrivateAmount(
              sigma: 10,
              child: Text(
                '₦${NumberFormat.compact().format(v)}',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ],
      ),
    );
  }
}