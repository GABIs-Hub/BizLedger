// lib/features/reports/widgets/report_chart_helpers.dart
import 'package:flutter/material.dart';
import 'package:bizledger/core/theme/app_theme.dart';

/// A plain section heading, reused above every chart on the Reports
/// screen — "Revenue Trend", "Top-Selling Products", etc.
class ReportSectionTitle extends StatelessWidget {
  final String title;
  const ReportSectionTitle(this.title, {super.key});

  @override
  Widget build(BuildContext context) {
    return Text(title, style: Theme.of(context).textTheme.headlineSmall);
  }
}

/// Wraps every chart section identically: white card, fixed height,
/// consistent shadow. Deliberately public (no leading underscore) —
/// every chart widget file needs to use this one, and Dart's
/// underscore-privacy applies per-FILE, not per-feature-folder, so a
/// private name here would be completely invisible to any other file,
/// even ones in the same "reports" feature.
class ReportChartCard extends StatelessWidget {
  final Widget child;
  const ReportChartCard({required this.child, super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 220,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryText.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }
}

/// The shared "nothing to show yet" message for any chart whose data
/// list turns out to be empty for the currently selected range.
class ReportEmptyMessage extends StatelessWidget {
  final String text;
  const ReportEmptyMessage(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        text,
        style: Theme.of(context)
            .textTheme
            .bodyMedium
            ?.copyWith(color: AppTheme.secondaryText),
      ),
    );
  }
}