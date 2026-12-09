import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:bizledger/shared/widgets/private_amount.dart';
import 'package:bizledger/data/local/app_database.dart';
import 'package:bizledger/features/expenses/providers/expense_providers.dart';
import 'package:bizledger/core/providers/today_provider.dart';
import 'package:bizledger/core/theme/app_theme.dart';
import 'package:bizledger/core/utils/money.dart';
import 'package:bizledger/features/expenses/models/expense_filter.dart';
import 'package:bizledger/features/expenses/widgets/expense_details_sheet.dart';
import 'package:bizledger/features/expenses/widgets/expense_filter_sheet.dart';
import 'package:bizledger/features/expenses/screens/add_expenses_screen.dart';
import 'package:bizledger/core/utils/currency_formatter.dart';
import 'package:bizledger/shared/widgets/app_route_leading.dart';

class ExpensesScreen extends ConsumerWidget {
  const ExpensesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final expensesAsync = ref.watch(filteredExpensesProvider);
    final filter = ref.watch(expenseFilterProvider);
    final totalCount =
        ref.watch(expensesStreamProvider).valueOrNull?.length ?? 0;
    final todaysTotalAsync = ref.watch(todaysTotalExpensesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Expenses'),
        leading: const AppRouteLeading(hasDrawer: true),
        actions: [
          IconButton(
            tooltip: 'Filter expenses',
            // A small dot while any filter is narrowing the list.
            icon: Badge(
              isLabelVisible: filter.isActive,
              smallSize: 8,
              child: const Icon(Icons.filter_list),
            ),
            onPressed: () => showExpenseFilterSheet(context),
          ),
        ],
      ),
      body: Column(
        children: [
          // Today's total expenses card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            margin: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppTheme.coral, Color(0xFFE85D5D)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.coral.withValues(alpha: 0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.trending_down,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      'Today\'s Expenses',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                todaysTotalAsync.when(
                  loading: () => const SizedBox(
                    height: 40,
                    child: Center(
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    ),
                  ),
                  error: (error, stack) => Text(
                    'Error loading total',
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.copyWith(color: Colors.white70),
                  ),
                  data: (total) => PrivateAmount(
                    sigma: 12,
                    child: Text(
                      total.toNaira,
                      style: const TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: -1,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const _ExpenseListHeader(),

          // Expenses list
          Expanded(
            child: expensesAsync.when(
              loading: () => const Center(
                child: CircularProgressIndicator(color: AppTheme.primaryTeal),
              ),
              error: (error, stack) => Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 64,
                      color: AppTheme.coral,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Something went wrong',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ],
                ),
              ),
              data: (expenses) {
                if (expenses.isEmpty && filter.isActive && totalCount > 0) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.filter_alt_off_outlined,
                          size: 64,
                          color: AppTheme.secondaryText.withValues(alpha: 0.5),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No expenses match these filters',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton(
                          onPressed: () =>
                              ref.read(expenseFilterProvider.notifier).state =
                                  const ExpenseFilter(),
                          child: const Text('Clear filters'),
                        ),
                      ],
                    ),
                  );
                }

                if (expenses.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.receipt_long_outlined,
                          size: 80,
                          color: AppTheme.secondaryText.withValues(alpha: 0.5),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          'No expenses yet',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Record your first expense to track costs',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: AppTheme.secondaryText),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  itemCount: expenses.length,
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  itemBuilder: (context, index) {
                    final expense = expenses[index];
                    return ExpenseCard(expense: expense);
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddExpenseScreen()),
          );
        },
        backgroundColor: AppTheme.coral,
        icon: const Icon(Icons.add),
        label: const Text('Add Expense'),
      ),
    );
  }
}

class ExpenseCard extends ConsumerWidget {
  final Expense expense;

  const ExpenseCard({super.key, required this.expense});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dateFormat = DateFormat('MMM dd, hh:mm a');
    // "Today" means the calendar day, like the dashboard, not "within the
    // last 24 hours" (which called yesterday evening's expenses TODAY).
    final (todayStart, tomorrowStart) = ref.watch(todayRangeProvider);
    final isToday =
        !expense.date.isBefore(todayStart) &&
        expense.date.isBefore(tomorrowStart);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryText.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => showExpenseDetailsSheet(context, expense: expense),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  // Category icon
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppTheme.coral.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      expenseCategoryIcon(expense.category),
                      color: AppTheme.coral,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 16),

                  // Expense info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          expense.category,
                          style: Theme.of(context).textTheme.bodyLarge
                              ?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: AppTheme.primaryText,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Text(
                              dateFormat.format(expense.date),
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: AppTheme.secondaryText),
                            ),
                            if (isToday) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: AppTheme.coral.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  'TODAY',
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(
                                        color: AppTheme.coral,
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 0.5,
                                      ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        if (expense.description != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            expense.description!,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: AppTheme.secondaryText),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                  ),

                  // Amount
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      PrivateAmount(
                        child: Text(
                          expense.amount.toNaira,
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppTheme.coral,
                          ),
                        ),
                      ),
                      if (expense.paymentMethod != null) ...[
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.background,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            expense.paymentMethod!.toUpperCase(),
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: AppTheme.secondaryText,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ),
                      ],
                    ],
                  ),

                  // Delete button
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.delete_outline),
                    color: AppTheme.coral,
                    iconSize: 20,
                    onPressed: () => confirmAndDeleteExpense(context, ref, expense),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// "Recent Expenses" normally; while a filter is on, a live summary ("Showing
/// 3 of 12 · ₦45,000") plus one removable chip per active filter.
class _ExpenseListHeader extends ConsumerWidget {
  const _ExpenseListHeader();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(expenseFilterProvider);
    final notifier = ref.read(expenseFilterProvider.notifier);
    final shown =
        ref.watch(filteredExpensesProvider).valueOrNull ?? const <Expense>[];
    final totalCount =
        ref.watch(expensesStreamProvider).valueOrNull?.length ?? 0;
    final labelStyle = Theme.of(context).textTheme.labelLarge?.copyWith(
      color: AppTheme.secondaryText,
      fontSize: 13,
      letterSpacing: 0.5,
    );

    if (!filter.isActive) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Align(
          alignment: Alignment.centerLeft,
          child: Text('Recent Expenses', style: labelStyle),
        ),
      );
    }

    // Summed in whole kobo, so the total is exact.
    final total = Money.fromKobo(Money.sumToKobo(shown.map((e) => e.amount)));

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Text(
                      'Showing ${shown.length} of $totalCount · ',
                      style: labelStyle,
                    ),
                    // Only the amount blurs, so the count stays readable.
                    Flexible(
                      child: PrivateAmount(
                        child: Text(
                          total.toNaira,
                          style: labelStyle,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: () => notifier.state = const ExpenseFilter(),
                child: const Text('Clear'),
              ),
            ],
          ),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              if (filter.dateFilter != ExpenseDateFilter.allTime)
                InputChip(
                  label: Text(filter.dateFilter.label),
                  onDeleted: () => notifier.state = filter.copyWith(
                    dateFilter: ExpenseDateFilter.allTime,
                  ),
                ),
              for (final category in filter.categories.toList()..sort())
                InputChip(
                  label: Text(category),
                  onDeleted: () => notifier.state = filter.copyWith(
                    categories: {...filter.categories}..remove(category),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}