import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:bizledger/shared/widgets/private_amount.dart';
import 'package:bizledger/core/utils/number_input.dart';
import 'package:bizledger/core/utils/thousands_input_formatter.dart';
import 'package:bizledger/core/theme/app_theme.dart';
import 'package:bizledger/core/utils/currency_formatter.dart';
import 'package:bizledger/data/local/app_database.dart';
import 'package:bizledger/data/models/product_extensions.dart';
import 'package:bizledger/features/products/providers/product_providers.dart';
import 'package:bizledger/features/products/screens/add_product_screen.dart';
import 'package:bizledger/shared/widgets/app_route_leading.dart';

class ProductDetailsScreen extends ConsumerWidget {
  final Product product;

  const ProductDetailsScreen({super.key, required this.product});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productAsync = ref.watch(productStreamProvider(product.id));
    final title = productAsync.when(
      loading: () => product.name,
      error: (_, _) => product.name,
      data: (currentProduct) => currentProduct?.name ?? product.name,
    );

    return Scaffold(
      appBar: AppBar(title: Text(title), leading: const AppRouteLeading()),
      body: productAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => _StateMessage(
          icon: Icons.error_outline,
          message: 'Could not load product details.',
          action: TextButton(
            onPressed: () => ref.invalidate(productStreamProvider(product.id)),
            child: const Text('Retry'),
          ),
        ),
        data: (currentProduct) {
          if (currentProduct == null) {
            return const _StateMessage(
              icon: Icons.inventory_2_outlined,
              message: 'This product is no longer available.',
            );
          }

          return _ProductDetailsBody(product: currentProduct);
        },
      ),
    );
  }
}

class _ProductDetailsBody extends ConsumerWidget {
  final Product product;

  const _ProductDetailsBody({required this.product});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _InfoCard(
            title: 'Inventory',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${product.quantity} units',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: product.isOutOfStock
                        ? AppTheme.coral
                        : AppTheme.primaryTeal,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  product.isOutOfStock
                      ? 'Out of stock'
                      : product.isLowStock
                      ? 'Low stock — alert at ${product.threshold} units'
                      : 'Available',
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _InfoCard(
            title: 'Product',
            child: Column(
              children: [
                _DetailRow(label: 'Name', value: product.name),
                _DetailRow(label: 'Category', value: product.category),
                _DetailRow(
                  label: 'Low-stock threshold',
                  value: '${product.threshold} units',
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _InfoCard(
            title: 'Pricing',
            child: Column(
              children: [
                _DetailRow(
                  label: 'Cost price',
                  value: product.costPrice?.toNaira ?? 'Not recorded',
                  isPrivate: true,
                ),
                _DetailRow(
                  label: 'Selling price',
                  value: product.sellingPrice.toNaira,
                ),
                if (product.costPrice != null)
                  _DetailRow(
                    label: 'Unit gross profit',
                    value: (product.sellingPrice - product.costPrice!).toNaira,
                    isPrivate: true,
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _StockHistoryCard(productId: product.id),
          const SizedBox(height: 24),
          if (product.isArchived)
            const _ArchivedProductNotice()
          else ...[
            FilledButton.icon(
              onPressed: () => showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                builder: (_) => _StockAdjustmentSheet(product: product),
              ),
              icon: const Icon(Icons.inventory_2_outlined),
              label: const Text('Adjust Stock'),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () async {
                await Navigator.push<void>(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AddProductScreen(product: product),
                  ),
                );
              },
              icon: const Icon(Icons.edit_outlined),
              label: const Text('Edit Product'),
            ),
          ],
        ],
      ),
    );
  }
}

class _ArchivedProductNotice extends StatelessWidget {
  const _ArchivedProductNotice();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.gold.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.gold.withValues(alpha: 0.3)),
      ),
      child: const Row(
        children: [
          Icon(Icons.archive_outlined, color: AppTheme.gold),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'This product is archived. Restore it from the Archived inventory list before editing or adjusting stock.',
            ),
          ),
        ],
      ),
    );
  }
}

class _StockHistoryCard extends ConsumerWidget {
  final int productId;

  const _StockHistoryCard({required this.productId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(stockAdjustmentsProvider(productId));

    return _InfoCard(
      title: 'Stock history',
      child: historyAsync.when(
        loading: () => const Center(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
        error: (error, _) => _StateMessage(
          icon: Icons.error_outline,
          message: 'Could not load stock history.',
          action: TextButton(
            onPressed: () =>
                ref.invalidate(stockAdjustmentsProvider(productId)),
            child: const Text('Retry'),
          ),
        ),
        data: (adjustments) {
          if (adjustments.isEmpty) {
            return const _StateMessage(
              icon: Icons.history,
              message: 'No manual stock changes recorded yet.',
            );
          }

          final dateFormat = DateFormat('MMM d, yyyy • h:mm a');
          return Column(
            children: [
              for (final adjustment in adjustments)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    backgroundColor: adjustment.quantityDelta > 0
                        ? AppTheme.primaryTeal.withValues(alpha: 0.12)
                        : AppTheme.coral.withValues(alpha: 0.12),
                    child: Icon(
                      adjustment.quantityDelta > 0
                          ? Icons.arrow_upward
                          : Icons.arrow_downward,
                      color: adjustment.quantityDelta > 0
                          ? AppTheme.primaryTeal
                          : AppTheme.coral,
                      size: 18,
                    ),
                  ),
                  title: Text(
                    '${adjustment.quantityDelta > 0 ? '+' : ''}${adjustment.quantityDelta} units',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    '${adjustment.reason}\n${dateFormat.format(adjustment.date)}',
                  ),
                  isThreeLine: true,
                ),
            ],
          );
        },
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

class _InfoCard extends StatelessWidget {
  final String title;
  final Widget child;

  const _InfoCard({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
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
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  /// True for figures privacy mode should blur (cost price and margin; the
  /// selling price is public, so it stays readable).
  final bool isPrivate;

  const _DetailRow({
    required this.label,
    required this.value,
    this.isPrivate = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          const SizedBox(width: 16),
          Flexible(
            child: isPrivate
                ? PrivateAmount(
                    child: Text(
                      value,
                      textAlign: TextAlign.end,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  )
                : Text(
                    value,
                    textAlign: TextAlign.end,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
          ),
        ],
      ),
    );
  }
}

class _StateMessage extends StatelessWidget {
  final IconData icon;
  final String message;
  final Widget? action;

  const _StateMessage({required this.icon, required this.message, this.action});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: AppTheme.secondaryText, size: 32),
            const SizedBox(height: 8),
            Text(message, textAlign: TextAlign.center),
            if (action != null) action!,
          ],
        ),
      ),
    );
  }
}