// lib/features/expenses/widgets/expense_filter_sheet.dart
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bizledger/core/theme/app_theme.dart';
import 'package:bizledger/features/expenses/models/expense_filter.dart';
import 'package:bizledger/features/expenses/providers/expense_providers.dart';

/// Opens the filter sheet. Changes apply live: each tap updates
/// [expenseFilterProvider] and the list behind the sheet narrows at once.
Future<void> showExpenseFilterSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => const _ExpenseFilterSheet(),
  );
}

class _ExpenseFilterSheet extends ConsumerWidget {
  const _ExpenseFilterSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(expenseFilterProvider);
    final categories = ref.watch(expenseCategoriesInUseProvider);
    final matchCount = ref.watch(filteredExpensesProvider).valueOrNull?.length;
    final notifier = ref.read(expenseFilterProvider.notifier);

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        20,
        16,
        20,
        20 + MediaQuery.paddingOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Filter expenses',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              if (filter.isActive)
                TextButton(
                  onPressed: () => notifier.state = const ExpenseFilter(),
                  child: const Text('Clear all'),
                ),
            ],
          ),
          const SizedBox(height: 12),
          const _SectionLabel('Date'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final option in ExpenseDateFilter.values)
                ChoiceChip(
                  label: Text(option.label),
                  selected: filter.dateFilter == option,
                  selectedColor: AppTheme.coral.withValues(alpha: 0.15),
                  onSelected: (_) =>
                      notifier.state = filter.copyWith(dateFilter: option),
                ),
            ],
          ),
          if (categories.isNotEmpty) ...[
            const SizedBox(height: 20),
            const _SectionLabel('Category'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final category in categories)
                  FilterChip(
                    label: Text(category),
                    selected: filter.categories.contains(category),
                    selectedColor: AppTheme.coral.withValues(alpha: 0.15),
                    checkmarkColor: AppTheme.coral,
                    onSelected: (selected) {
                      final next = {...filter.categories};
                      selected ? next.add(category) : next.remove(category);
                      notifier.state = filter.copyWith(categories: next);
                    },
                  ),
              ],
            ),
          ],
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.coral,
              ),
              child: Text(
                matchCount == null
                    ? 'Done'
                    : 'Show $matchCount ${matchCount == 1 ? 'expense' : 'expenses'}',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(context).textTheme.labelLarge?.copyWith(
        color: AppTheme.secondaryText,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}