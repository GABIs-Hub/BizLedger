// lib/features/expenses/widgets/expense_details_sheet.dart
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:bizledger/shared/widgets/private_amount.dart';
import 'package:bizledger/core/theme/app_theme.dart';
import 'package:bizledger/core/utils/currency_formatter.dart';
import 'package:bizledger/data/local/app_database.dart';
import 'package:bizledger/features/expenses/providers/expense_providers.dart';
import 'package:bizledger/features/expenses/screens/add_expenses_screen.dart';

/// The icon for an expense category. Shared by the list card and the details
/// sheet so the two can never disagree.
IconData expenseCategoryIcon(String category) {
  switch (category.toLowerCase()) {
    case 'rent':
      return Icons.home_outlined;
    case 'fuel':
      return Icons.gas_meter_sharp;
    case 'transport':
      return Icons.local_gas_station_outlined;
    case 'supplies':
    case 'inventory':
      return Icons.inventory_2_outlined;
    case 'salary':
    case 'salaries':
    case 'wages':
      return Icons.people_outline;
    case 'utilities':
    case 'electricity':
      return Icons.bolt_outlined;
    case 'water':
      return Icons.water_drop_outlined;
    case 'maintenance':
    case 'repairs':
      return Icons.build_outlined;
    case 'marketing':
    case 'advertising':
      return Icons.campaign_outlined;
    default:
      return Icons.receipt_long_outlined;
  }
}

/// Asks for confirmation, then deletes [expense]. Returns true if it was
/// deleted. Used by both the list card and the details sheet.
Future<bool> confirmAndDeleteExpense(
  BuildContext context,
  WidgetRef ref,
  Expense expense,
) async {
  // Taken BEFORE awaiting anything: once the delete finishes, the card that
  // started this may already have left the list and can no longer look up
  // its ScaffoldMessenger.
  final messenger = ScaffoldMessenger.of(context);
  final actions = ref.read(expenseActionsProvider);

  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(
        'Delete Expense',
        style: Theme.of(dialogContext).textTheme.headlineSmall,
      ),
      content: Text(
        'Are you sure you want to delete this ${expense.category} expense?',
        style: Theme.of(dialogContext).textTheme.bodyMedium,
      ),
      actions: [
        OutlinedButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          style: ElevatedButton.styleFrom(backgroundColor: AppTheme.coral),
          child: const Text('Delete'),
        ),
      ],
    ),
  );
  if (confirmed != true) return false;

  await actions.deleteExpense(expense.id);
  messenger.showSnackBar(
    SnackBar(
      content: Text('${expense.category} expense deleted'),
      backgroundColor: AppTheme.coral,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ),
  );
  return true;
}

/// Shows everything about one expense, with Edit and Delete.
///
/// Pass the [context] of the card that was tapped: Edit opens the add screen
/// on THAT context's navigator (the current tab), so the bottom bar stays
/// visible, even though the sheet itself sits on the app's root navigator.
Future<void> showExpenseDetailsSheet(
  BuildContext context, {
  required Expense expense,
}) {
  final tabNavigator = Navigator.of(context);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (sheetContext) => _ExpenseDetailsSheet(
      expense: expense,
      onEdit: () {
        Navigator.pop(sheetContext);
        tabNavigator.push(
          MaterialPageRoute<void>(
            builder: (_) => AddExpenseScreen(expense: expense),
          ),
        );
      },
    ),
  );
}

class _ExpenseDetailsSheet extends ConsumerWidget {
  const _ExpenseDetailsSheet({required this.expense, required this.onEdit});

  final Expense expense;
  final VoidCallback onEdit;

  /// "transfer" -> "Transfer".
  static String _capitalise(String text) =>
      text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final method = expense.paymentMethod;
    final description = expense.description?.trim();

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        20 + MediaQuery.paddingOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: AppTheme.coral.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  expenseCategoryIcon(expense.category),
                  color: AppTheme.coral,
                  size: 26,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  expense.category,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryText,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          PrivateAmount(
            sigma: 10,
            child: Text(
              expense.amount.toNaira,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppTheme.coral,
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Divider(),
          _DetailRow(
            icon: Icons.event_outlined,
            label: 'Date',
            value: DateFormat('EEEE, d MMM yyyy').format(expense.date),
          ),
          _DetailRow(
            icon: Icons.schedule,
            label: 'Time',
            value: DateFormat('h:mm a').format(expense.date),
          ),
          _DetailRow(
            icon: Icons.account_balance_wallet_outlined,
            label: 'Paid by',
            value: method == null ? 'Not recorded' : _capitalise(method),
          ),
          _DetailRow(
            icon: Icons.notes_outlined,
            label: 'Description',
            value: (description == null || description.isEmpty)
                ? 'No description'
                : description,
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: const Text('Edit'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () async {
                    final deleted = await confirmAndDeleteExpense(
                      context,
                      ref,
                      expense,
                    );
                    if (deleted && context.mounted) Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.coral,
                  ),
                  icon: const Icon(Icons.delete_outline, size: 18),
                  label: const Text('Delete'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: AppTheme.secondaryText),
          const SizedBox(width: 12),
          SizedBox(
            width: 92,
            child: Text(
              label,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: AppTheme.secondaryText),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppTheme.primaryText,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}