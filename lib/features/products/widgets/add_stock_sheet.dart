import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bizledger/core/utils/number_input.dart';
import 'package:bizledger/core/utils/thousands_input_formatter.dart';
import 'package:bizledger/data/local/app_database.dart';
import 'package:bizledger/core/theme/app_theme.dart';
import 'package:bizledger/features/products/providers/product_providers.dart';

class ProductDetailsScreen extends ConsumerWidget {
  final Product product;

  const ProductDetailsScreen({super.key, required this.product});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: Text(product.name)),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildInfoCard(
              context,
              title: 'Inventory',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${product.quantity} units',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: AppTheme.primaryTeal,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(product.quantity == 0 ? 'Out of stock' : 'Available'),
                ],
              ),
            ),

            const SizedBox(height: 16),

            _buildInfoCard(
              context,
              title: 'Pricing',
              child: Column(
                children: [
                  _priceRow('Cost Price', product.costPrice),

                  _priceRow('Selling Price', product.sellingPrice),
                ],
              ),
            ),

            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => showModalBottomSheet<void>(
                  context: context,
                  isScrollControlled: true,
                  builder: (_) => _StockAdjustmentSheet(product: product),
                ),
                icon: const Icon(Icons.add_box_outlined),
                label: const Text('Add Stock'),
              ),
            ),

            const SizedBox(height: 12),

            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  // Edit product
                },
                icon: const Icon(Icons.edit_outlined),
                label: const Text('Edit Product'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard(
      BuildContext context, {
        required String title,
        required Widget child,
      }) {
    return Card(
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 12),

            child,
          ],
        ),
      ),
    );
  }

  Widget _priceRow(String label, double? value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),

      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,

        children: [
          Text(label),

          Text(
            value == null ? 'Not set' : '₦${value.toStringAsFixed(2)}',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}

class _StockAdjustmentSheet extends ConsumerStatefulWidget {
  final Product product;

  const _StockAdjustmentSheet({required this.product});

  @override
  ConsumerState<_StockAdjustmentSheet> createState() =>
      _StockAdjustmentSheetState();
}

class _StockAdjustmentSheetState extends ConsumerState<_StockAdjustmentSheet> {
  final _amountController = TextEditingController();
  bool _isAddition = true;
  String _reason = 'Other';
  bool _isSaving = false;

  static const _reasons = [
    'Damaged',
    'Lost',
    'Spoiled',
    'Physical count correction',
    'Other',
  ];

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final amount = NumberInput.tryParseWhole(_amountController.text.trim());
    if (amount == null || amount <= 0) {
      _showError('Enter a valid quantity.');
      return;
    }
    if (!_isAddition && amount > widget.product.quantity) {
      _showError('Quantity cannot exceed current stock.');
      return;
    }

    setState(() => _isSaving = true);
    try {
      final actions = ref.read(productActionsProvider);
      if (_isAddition) {
        await actions.addStock(widget.product, amount, reason: _reason);
      } else {
        await actions.reduceStock(widget.product, amount, reason: _reason);
      }
      if (mounted) Navigator.pop(context);
    } catch (error) {
      if (mounted) _showError('$error');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: AppTheme.coral),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 20, 16, bottomInset + 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Adjust ${widget.product.name} stock',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(value: true, label: Text('Add stock')),
              ButtonSegment(value: false, label: Text('Remove stock')),
            ],
            selected: {_isAddition},
            onSelectionChanged: (selection) =>
                setState(() => _isAddition = selection.first),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _amountController,
            keyboardType: TextInputType.number,
            inputFormatters: const [ThousandsSeparatorInputFormatter()],
            decoration: const InputDecoration(
              labelText: 'Quantity',
              prefixIcon: Icon(Icons.numbers),
            ),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _reason,
            decoration: const InputDecoration(
              labelText: 'Reason',
              prefixIcon: Icon(Icons.description_outlined),
            ),
            items: [
              for (final reason in _reasons)
                DropdownMenuItem(value: reason, child: Text(reason)),
            ],
            onChanged: (value) {
              if (value != null) setState(() => _reason = value);
            },
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _isSaving ? null : _save,
            child: _isSaving
                ? const SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
                : const Text('Save adjustment'),
          ),
        ],
      ),
    );
  }
}