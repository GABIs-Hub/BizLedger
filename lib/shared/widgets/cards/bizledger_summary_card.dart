import 'package:flutter/material.dart';
import 'package:bizledger/core/theme/app_colors.dart';
import 'package:bizledger/core/theme/app_spacing.dart';

/// Reusable KPI card for prominent financial and operational metrics.
class BizLedgerSummaryCard extends StatelessWidget {
  final String label;
  final String value;
  final String? supportingText;
  final IconData? icon;
  final Color? accentColor;

  const BizLedgerSummaryCard({
    super.key,
    required this.label,
    required this.value,
    this.supportingText,
    this.icon,
    this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final accent = accentColor ?? AppColors.actionPrimary;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.space20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                if (icon != null)
                  Icon(icon, color: accent, size: 20),
              ],
            ),
            const SizedBox(height: AppSpacing.space12),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (supportingText != null) ...[
              const SizedBox(height: AppSpacing.space4),
              Text(
                supportingText!,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
