// lib/features/reports/widgets/report_range_selector.dart
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bizledger/core/theme/app_theme.dart';
import 'package:bizledger/features/reports/providers/report_providers.dart';

/// The row of "Today / This Week / This Month" buttons at the top of
/// the Reports screen. Tapping one writes the new selection into
/// [selectedReportRangeProvider]. Every KPI and chart on the screen
/// depends on that provider indirectly (through reportDateRangeProvider),
/// so nothing else needs to be told to refresh — Riverpod's dependency
/// graph handles that automatically.
class ReportRangeSelector extends ConsumerWidget {
  const ReportRangeSelector({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(selectedReportRangeProvider);

    return Row(
      children: ReportRange.values.map((range) {
        final isSelected = range == selected;
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: GestureDetector(
              onTap: () =>
                  ref.read(selectedReportRangeProvider.notifier).state = range,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected ? AppTheme.primaryTeal : AppTheme.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected ? AppTheme.primaryTeal : AppTheme.border,
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  range.label,
                  style: TextStyle(
                    color: isSelected ? Colors.white : AppTheme.secondaryText,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
