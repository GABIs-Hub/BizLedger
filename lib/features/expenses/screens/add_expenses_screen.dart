import 'package:drift/drift.dart' show Value;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bizledger/core/utils/number_input.dart';
import 'package:bizledger/core/utils/thousands_input_formatter.dart';
import 'package:bizledger/data/local/app_database.dart';
import 'package:bizledger/features/expenses/providers/expense_providers.dart';
import 'package:bizledger/core/theme/app_theme.dart';
import 'package:bizledger/shared/widgets/app_route_leading.dart';

class AddExpenseScreen extends ConsumerStatefulWidget {
  const AddExpenseScreen({super.key, this.expense});

  /// When set, the screen edits this expense instead of creating a new one.
  final Expense? expense;

  @override
  ConsumerState<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends ConsumerState<AddExpenseScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();

  String _selectedCategory = 'Rent';
  String? _paymentMethod;
  bool _isLoading = false;

  // Common expense categories
  final List<String> _categories = [
    'Rent',
    'Fuel',
    'Transport',
    'Supplies',
    'Inventory',
    'Salary',
    'Wages',
    'Utilities',
    'Electricity',
    'Water',
    'Maintenance',
    'Repairs',
    'Marketing',
    'Advertising',
    'Other',
  ];

  bool get _isEditing => widget.expense != null;

  @override
  void initState() {
    super.initState();
    final expense = widget.expense;
    if (expense != null) {
      // Setting controller.text directly skips the input formatter, so the
      // amount is pre-formatted here.
      _amountController.text = NumberInput.formatAmount(expense.amount);
      _descriptionController.text = expense.description ?? '';
      // Keep the saved category selectable even if it isn't one of the
      // standard choices (older data may use a different name).
      if (!_categories.contains(expense.category)) {
        _categories.insert(0, expense.category);
      }
      _selectedCategory = expense.category;
      _paymentMethod = expense.paymentMethod;
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _saveExpense() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final actions = ref.read(expenseActionsProvider);

      final amount = NumberInput.parseAmount(_amountController.text);
      final description = _descriptionController.text.trim().isEmpty
          ? null
          : _descriptionController.text.trim();
      final existing = widget.expense;

      if (existing == null) {
        await actions.addExpense(
          amount: amount,
          category: _selectedCategory,
          description: description,
          paymentMethod: _paymentMethod,
        );
      } else {
        // The date (and sync fields) are deliberately left as they were: the
        // expense happened when it happened, editing doesn't move it.
        await actions.updateExpense(
          existing.copyWith(
            amount: amount,
            category: _selectedCategory,
            description: Value(description),
            paymentMethod: Value(_paymentMethod),
          ),
        );
      }

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.white),
                const SizedBox(width: 12),
                Text(
                  _isEditing
                      ? '$_selectedCategory expense updated!'
                      : '$_selectedCategory expense added!',
                ),
              ],
            ),
            backgroundColor: AppTheme.coral,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            margin: const EdgeInsets.all(16),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.error_outline, color: Colors.white),
                const SizedBox(width: 12),
                Expanded(child: Text('Error: $e')),
              ],
            ),
            backgroundColor: AppTheme.coral,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            margin: const EdgeInsets.all(16),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Expense' : 'Add Expense'),
        backgroundColor: AppTheme.coral,
        leading: const AppRouteLeading(),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Header
            Text(
              'Expense Details',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: AppTheme.primaryText,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Record a business expense to track your costs',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: AppTheme.secondaryText),
            ),
            const SizedBox(height: 24),

            // Amount
            _buildLabel('Amount'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _amountController,
              decoration: const InputDecoration(
                hintText: '0.00',
                prefixIcon: Icon(
                  Icons.currency_exchange,
                  color: AppTheme.coral,
                ),
                prefixText: '₦ ',
              ),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: const [
                ThousandsSeparatorInputFormatter(maxDecimals: 2),
              ],
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter amount';
                }
                if (NumberInput.tryParseAmount(value) == null) {
                  return 'Please enter a valid number';
                }
                if (NumberInput.parseAmount(value) <= 0) {
                  return 'Amount must be greater than 0';
                }
                return null;
              },
            ),
            const SizedBox(height: 20),

            // Category
            _buildLabel('Category'),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: _selectedCategory,
              decoration: const InputDecoration(
                prefixIcon: Icon(
                  Icons.category_outlined,
                  color: AppTheme.coral,
                ),
              ),
              items: _categories.map((category) {
                return DropdownMenuItem(value: category, child: Text(category));
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _selectedCategory = value;
                  });
                }
              },
            ),
            const SizedBox(height: 20),

            // Description (Optional)
            _buildLabel('Description (Optional)'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                hintText: 'e.g., January rent payment',
                prefixIcon: Icon(Icons.notes_outlined, color: AppTheme.coral),
              ),
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
            ),
            const SizedBox(height: 20),

            // Payment Method (Optional)
            _buildLabel('Payment Method (Optional)'),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _PaymentChip(
                    label: 'Cash',
                    icon: Icons.payments_outlined,
                    isSelected: _paymentMethod == 'cash',
                    onTap: () => setState(() {
                      _paymentMethod = _paymentMethod == 'cash' ? null : 'cash';
                    }),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _PaymentChip(
                    label: 'Transfer',
                    icon: Icons.account_balance_outlined,
                    isSelected: _paymentMethod == 'transfer',
                    onTap: () => setState(() {
                      _paymentMethod = _paymentMethod == 'transfer'
                          ? null
                          : 'transfer';
                    }),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),

            // Save Button
            SizedBox(
              height: 56,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _saveExpense,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.coral,
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 24,
                        width: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        ),
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            _isEditing
                                ? Icons.check_circle_outline
                                : Icons.add_circle_outline,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _isEditing ? 'Save Changes' : 'Add Expense',
                            style: Theme.of(context).textTheme.bodyLarge
                                ?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: Theme.of(context).textTheme.labelLarge?.copyWith(
        color: AppTheme.primaryText,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

// Payment chip widget
class _PaymentChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _PaymentChip({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected
              ? AppTheme.coral.withValues(alpha: 0.1)
              : AppTheme.background,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppTheme.coral : AppTheme.border,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: isSelected ? AppTheme.coral : AppTheme.secondaryText,
              size: 24,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: isSelected ? AppTheme.coral : AppTheme.secondaryText,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}