import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bizledger/core/navigation/shell_navigation.dart';
import 'package:bizledger/core/providers/settings_provider.dart';
import 'package:bizledger/core/utils/number_input.dart';
import 'package:bizledger/core/utils/thousands_input_formatter.dart';
import 'package:bizledger/data/local/app_database.dart';
import 'package:bizledger/data/models/product_extensions.dart';
import 'package:bizledger/features/products/providers/product_providers.dart';
import 'package:bizledger/features/products/screens/quick_add_product_sheet.dart';
import 'package:bizledger/features/sales/providers/sale_providers.dart';
import 'package:bizledger/core/theme/app_theme.dart';
import 'package:bizledger/core/utils/currency_formatter.dart';
import 'package:bizledger/shared/widgets/app_route_leading.dart';

class NewSaleScreen extends ConsumerStatefulWidget {
  const NewSaleScreen({super.key});

  @override
  ConsumerState<NewSaleScreen> createState() => _NewSaleScreenState();
}

class _NewSaleScreenState extends ConsumerState<NewSaleScreen> {
  String _paymentType = 'cash';
  final _customerNameController = TextEditingController();
  final _searchController = TextEditingController();
  bool _isProcessing = false;
  bool _isPartPayment = false;
  final _partPaymentController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Rebuilds the screen on every keystroke in the search bar so the
    // filtered product list (and the "no matches" prompt) stay in
    // sync as the user types — same reasoning as the onboarding
    // screen's controller-driven rebuilds from Sprint 2.
    _searchController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _customerNameController.dispose();
    _searchController.dispose();
    _partPaymentController.dispose();
    super.dispose();
  }

  Future<void> _completeSale() async {
    final cart = ref.read(cartProvider);
    final saleTotal = cart.fold<double>(
      0.0,
      (sum, item) => sum + item.subtotal,
    );

    if (cart.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Cart is empty. Add some products first!'),
          backgroundColor: AppTheme.coral,
        ),
      );
      return;
    }

    // The Credit chip is locked while the setting is off, but this screen can
    // outlive a settings change made on another tab, so check again here.
    if (_paymentType == 'credit' && !ref.read(creditSalesEnabledProvider)) {
      _showCreditLockedHint();
      return;
    }

    // Validate customer name for credit sales
    if (_paymentType == 'credit' &&
        _customerNameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter customer name for credit sales'),
          backgroundColor: AppTheme.coral,
        ),
      );
      return;
    }

    // A part payment only makes sense on a credit sale — this whole
    // block is a no-op (partPaymentAmount stays null) for cash/transfer.
    double? partPaymentAmount;
    if (_paymentType == 'credit' && _isPartPayment) {
      final parsed = NumberInput.tryParseAmount(_partPaymentController.text.trim());
      if (parsed == null || parsed <= 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Enter a valid part payment amount'),
            backgroundColor: AppTheme.coral,
          ),
        );
        return;
      }
      if (parsed > saleTotal) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Part payment cannot exceed the sale total'),
            backgroundColor: AppTheme.coral,
          ),
        );
        return;
      }
      partPaymentAmount = parsed;
    }

    final belowCostItems = cart.where((item) => item.isBelowCost).toList();
    if (belowCostItems.isNotEmpty) {
      final expectedLoss = belowCostItems.fold<double>(
        0,
        (total, item) => total + item.grossProfit!.abs(),
      );
      final confirmed = await _confirmBelowCostSale(
        belowCostItems,
        expectedLoss,
      );
      if (!confirmed || !mounted) return;
    }

    setState(() {
      _isProcessing = true;
    });

    try {
      final actions = ref.read(saleActionsProvider);

      await actions.completeSale(
        items: cart,
        paymentType: _paymentType,
        customerName: _paymentType == 'credit'
            ? _customerNameController.text.trim()
            : null,
        partPaymentAmount: partPaymentAmount,
      );

      ref.read(cartProvider.notifier).clear();

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.white),
                const SizedBox(width: 12),
                Text('Sale of ${saleTotal.toNaira} completed'),
              ],
            ),
            backgroundColor: AppTheme.primaryTeal,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: AppTheme.coral),
        );
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  Future<bool> _confirmBelowCostSale(
    List<CartItem> items,
    double expectedLoss,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Sale below cost'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'You are selling some products below their recorded cost price.',
            ),
            const SizedBox(height: 12),
            for (final item in items)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  '${item.product.name}: expected loss ${item.grossProfit!.abs().toNaira}',
                ),
              ),
            const SizedBox(height: 8),
            Text(
              'Expected total loss: ${expectedLoss.toNaira}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Proceed'),
          ),
        ],
      ),
    );
    return confirmed == true;
  }

  /// Shown when the owner taps the locked Credit chip. A silent dead button
  /// looks like a bug, so say why and offer the way to fix it. "Turn on"
  /// switches to the Profile tab; this screen stays open underneath, so the
  /// cart is still here when they come back.
  void _showCreditLockedHint() {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text('Credit sales are turned off.'),
          behavior: SnackBarBehavior.floating,
          action: SnackBarAction(
            label: 'TURN ON',
            onPressed: () => ref.selectTab(profileTabIndex),
          ),
        ),
      );
  }

  /// Opens the quick-add sheet, and — if a product actually got
  /// created — adds it straight to the cart and clears the search bar.
  /// Returning `null` (user backed out of the sheet) does nothing,
  /// which is correct: no product was created, so there's nothing to
  /// add and no reason to disturb what the user had typed.
  Future<void> _openQuickAdd(String initialName) async {
    final product = await showModalBottomSheet<Product>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => QuickAddProductSheet(initialName: initialName),
    );

    if (product != null && mounted) {
      ref.read(cartProvider.notifier).addProduct(product);
      _searchController.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final productsAsync = ref.watch(productsStreamProvider);
    final cart = ref.watch(cartProvider);
    final cartNotifier = ref.read(cartProvider.notifier);
    final query = _searchController.text.trim().toLowerCase();
    final creditEnabled = ref.watch(creditSalesEnabledProvider);

    // If Credit is switched off (from the Profile tab) while it is the
    // selected method, fall back to Cash instead of keeping a stale choice.
    ref.listen<bool>(creditSalesEnabledProvider, (previous, enabled) {
      if (!enabled && _paymentType == 'credit') {
        setState(() {
          _paymentType = 'cash';
          _isPartPayment = false;
          _partPaymentController.clear();
        });
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('New Sale'),
        leading: const AppRouteLeading(),
        actions: [
          if (cart.isNotEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.gold,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${cart.length} items',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search products or type a new name...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () => _searchController.clear(),
                      )
                    : null,
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Expanded(
            child: productsAsync.when(
              loading: () => const Center(
                child: CircularProgressIndicator(color: AppTheme.primaryTeal),
              ),
              error: (error, stack) =>
                  Center(child: Text('Error loading products: $error')),
              data: (products) {
                if (products.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.inventory_2_outlined,
                          size: 80,
                          color: AppTheme.secondaryText.withValues(alpha: 0.5),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          'No products available',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Add products first to make a sale',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: AppTheme.secondaryText),
                        ),
                      ],
                    ),
                  );
                }

                // The client-side filter this whole feature hinges on.
                // `products` here is already the live, reactive list
                // from productsStreamProvider — filtering it in Dart
                // rather than re-querying Drift keeps this instant and
                // avoids a second DB round-trip on every keystroke.
                final filtered = query.isEmpty
                    ? products
                    : products
                          .where((p) => p.name.toLowerCase().contains(query))
                          .toList();

                final showQuickAddPrompt = query.isNotEmpty && filtered.isEmpty;

                return ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    if (showQuickAddPrompt)
                      _QuickAddPrompt(
                        query: _searchController.text.trim(),
                        onTap: () =>
                            _openQuickAdd(_searchController.text.trim()),
                      ),
                    for (final product in filtered)
                      Builder(
                        builder: (context) {
                          final inCart = cart.any(
                            (item) => item.product.id == product.id,
                          );
                          final cartItem = cart.firstWhere(
                            (item) => item.product.id == product.id,
                            orElse: () =>
                                CartItem(product: product, quantity: 0),
                          );

                          return ProductSelectionCard(
                            product: product,
                            inCart: inCart,
                            quantity: cartItem.quantity,
                            onAdd: () => cartNotifier.addProduct(product),
                            onIncrement: () => cartNotifier.updateQuantity(
                              product,
                              cartItem.quantity + 1,
                            ),
                            onDecrement: () => cartNotifier.updateQuantity(
                              product,
                              cartItem.quantity - 1,
                            ),
                            onQuantityChanged: (quantity) =>
                                cartNotifier.updateQuantity(product, quantity),
                            onRemove: () => cartNotifier.removeProduct(product),
                          );
                        },
                      ),
                  ],
                );
              },
            ),
          ),
          if (cart.isNotEmpty)
            Container(
              decoration: BoxDecoration(
                color: AppTheme.white,
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primaryText.withValues(alpha: 0.1),
                    blurRadius: 8,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    constraints: const BoxConstraints(maxHeight: 150),
                    child: ListView.builder(
                      shrinkWrap: true,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      itemCount: cart.length,
                      itemBuilder: (context, index) {
                        final item = cart[index];
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${item.product.name} x${item.quantity}',
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ),
                              Text(
                                item.subtotal.toNaira,
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  const Divider(height: 1),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Total',
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          cartNotifier.total.toNaira,
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: AppTheme.primaryTeal,
                              ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Payment Method',
                          style: Theme.of(context).textTheme.labelLarge,
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: _PaymentTypeChip(
                                label: 'Cash',
                                icon: Icons.payments_outlined,
                                color: AppTheme.primaryTeal,
                                isSelected: _paymentType == 'cash',
                                onTap: () => setState(() {
                                  _paymentType = 'cash';
                                  _isPartPayment = false;
                                  _partPaymentController.clear();
                                }),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _PaymentTypeChip(
                                label: 'Transfer',
                                icon: Icons.account_balance_outlined,
                                color: AppTheme.skyBlue,
                                isSelected: _paymentType == 'transfer',
                                onTap: () => setState(() {
                                  _paymentType = 'transfer';
                                  _isPartPayment = false;
                                  _partPaymentController.clear();
                                }),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _PaymentTypeChip(
                                label: 'Credit',
                                icon: Icons.credit_card_outlined,
                                color: AppTheme.gold,
                                isSelected: _paymentType == 'credit',
                                isLocked: !creditEnabled,
                                onTap: creditEnabled
                                    ? () => setState(() {
                                        _paymentType = 'credit';
                                        _isPartPayment = false;
                                        _partPaymentController.clear();
                                      })
                                    : _showCreditLockedHint,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  // Customer name (for credit sales) and part payment amount (if applicable)
                  if (_paymentType == 'credit') ...[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                      child: TextFormField(
                        controller: _customerNameController,
                        decoration: const InputDecoration(
                          labelText: 'Customer Name',
                          hintText: 'Enter customer name',
                          prefixIcon: Icon(Icons.person_outline),
                        ),
                        textCapitalization: TextCapitalization.words,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Is this a part payment?',
                            style: Theme.of(context).textTheme.labelLarge,
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: _YesNoChip(
                                  label: 'Yes',
                                  isSelected: _isPartPayment,
                                  onTap: () =>
                                      setState(() => _isPartPayment = true),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: _YesNoChip(
                                  label: 'No',
                                  isSelected: !_isPartPayment,
                                  onTap: () => setState(() {
                                    _isPartPayment = false;
                                    _partPaymentController.clear();
                                  }),
                                ),
                              ),
                            ],
                          ),
                          // Only asked once "Yes" is picked — this is
                          // the subsection you described: the amount
                          // field doesn't exist in the tree at all
                          // (not just hidden) until it's relevant.
                          if (_isPartPayment) ...[
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _partPaymentController,
                              autofocus: true,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              inputFormatters: const [
                                ThousandsSeparatorInputFormatter(maxDecimals: 2),
                              ],
                              decoration: const InputDecoration(
                                labelText: 'Amount Paid Now (₦)',
                                prefixIcon: Icon(Icons.payments_outlined),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: _isProcessing ? null : _completeSale,
                        child: _isProcessing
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
                                  const Icon(Icons.check_circle_outline),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Complete Sale',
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
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// The affordance that replaces "type it and hope it exists" with
/// "type it, and if it doesn't exist yet, create it in one tap." Only
/// rendered when the search box has text AND nothing matched it.
class _QuickAddPrompt extends StatelessWidget {
  final String query;
  final VoidCallback onTap;
  const _QuickAddPrompt({required this.query, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: AppTheme.softTeal,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Icon(
                  Icons.add_circle_outline,
                  color: AppTheme.primaryTeal,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: RichText(
                    text: TextSpan(
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppTheme.primaryText,
                      ),
                      children: [
                        const TextSpan(text: 'No product found for '),
                        TextSpan(
                          text: '"$query"',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const TextSpan(text: '. Tap to add it.'),
                      ],
                    ),
                  ),
                ),
                const Icon(Icons.chevron_right, color: AppTheme.primaryTeal),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ProductSelectionCard extends StatelessWidget {
  final Product product;
  final bool inCart;
  final int quantity;
  final VoidCallback onAdd;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final ValueChanged<int> onQuantityChanged;
  final VoidCallback onRemove;

  const ProductSelectionCard({
    super.key,
    required this.product,
    required this.inCart,
    required this.quantity,
    required this.onAdd,
    required this.onIncrement,
    required this.onDecrement,
    required this.onQuantityChanged,
    required this.onRemove,
  });

  Future<void> _editQuantity(BuildContext context) async {
    final controller = TextEditingController(
      text: NumberInput.formatWhole(quantity),
    );
    String? errorText;

    final editedQuantity = await showDialog<int>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text('Quantity for ${product.name}'),
          content: TextField(
            controller: controller,
            autofocus: true,
            keyboardType: TextInputType.number,
            inputFormatters: const [ThousandsSeparatorInputFormatter()],
            decoration: InputDecoration(
              labelText: 'Quantity',
              helperText: 'Available stock: ${product.quantity}',
              errorText: errorText,
            ),
            onSubmitted: (_) => _submitQuantity(
              dialogContext,
              controller,
              setState,
              (value) => errorText = value,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => _submitQuantity(
                dialogContext,
                controller,
                setState,
                (value) => errorText = value,
              ),
              child: const Text('Update'),
            ),
          ],
        ),
      ),
    );
    controller.dispose();

    if (editedQuantity != null) {
      onQuantityChanged(editedQuantity);
    }
  }

  void _submitQuantity(
    BuildContext dialogContext,
    TextEditingController controller,
    StateSetter setState,
    ValueChanged<String?> setError,
  ) {
    final value = NumberInput.tryParseWhole(controller.text.trim());
    if (value == null || value <= 0) {
      setError('Enter a positive whole number.');
      setState(() {});
      return;
    }
    if (value > product.quantity) {
      setError('Quantity cannot exceed available stock.');
      setState(() {});
      return;
    }
    Navigator.pop(dialogContext, value);
  }

  @override
  Widget build(BuildContext context) {
    final isOutOfStock = product.quantity <= 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(16),
        border: inCart
            ? Border.all(color: AppTheme.primaryTeal, width: 2)
            : null,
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
            onTap: isOutOfStock ? null : (inCart ? null : onAdd),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          product.name,
                          style: Theme.of(context).textTheme.bodyLarge
                              ?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: isOutOfStock
                                    ? AppTheme.secondaryText
                                    : AppTheme.primaryText,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Text(
                              product.sellingPrice.toNaira,
                              style: Theme.of(context).textTheme.bodyLarge
                                  ?.copyWith(
                                    color: AppTheme.primaryTeal,
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              '${product.quantity} in stock',
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    color: isOutOfStock
                                        ? AppTheme.coral
                                        : product.isLowStock
                                        ? AppTheme.gold
                                        : AppTheme.secondaryText,
                                  ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (isOutOfStock)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.coral.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Out of Stock',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppTheme.coral,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    )
                  else if (!inCart)
                    ElevatedButton(
                      onPressed: onAdd,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        minimumSize: const Size(0, 0),
                      ),
                      child: const Text('Add'),
                    )
                  else
                    Row(
                      children: [
                        IconButton(
                          onPressed: onDecrement,
                          icon: const Icon(Icons.remove_circle_outline),
                          color: AppTheme.coral,
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryTeal.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: InkWell(
                            onTap: () => _editQuantity(context),
                            borderRadius: BorderRadius.circular(8),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 2,
                              ),
                              child: Text(
                                quantity.toString(),
                                style: Theme.of(context).textTheme.bodyLarge
                                    ?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: AppTheme.primaryTeal,
                                    ),
                              ),
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: quantity >= product.quantity
                              ? null
                              : onIncrement,
                          icon: const Icon(Icons.add_circle_outline),
                          color: AppTheme.primaryTeal,
                        ),
                      ],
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

/// A minimal binary chip — kept separate from `_PaymentTypeChip`
/// (which requires an icon) rather than bending that widget's
/// signature to make icons optional just for this one use.
class _YesNoChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _YesNoChip({
    required this.label,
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
              ? AppTheme.primaryTeal.withValues(alpha: 0.1)
              : AppTheme.background,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppTheme.primaryTeal : AppTheme.border,
            width: isSelected ? 2 : 1,
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? AppTheme.primaryTeal : AppTheme.secondaryText,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}

class _PaymentTypeChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final bool isSelected;
  final VoidCallback onTap;

  /// A locked chip is dimmed and shows a padlock. It still receives taps, so
  /// the screen can explain why it is locked instead of looking broken.
  final bool isLocked;

  const _PaymentTypeChip({
    required this.label,
    required this.icon,
    required this.color,
    required this.isSelected,
    required this.onTap,
    this.isLocked = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Opacity(
        opacity: isLocked ? 0.55 : 1.0,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected
                ? color.withValues(alpha: 0.1)
                : AppTheme.background,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? color : AppTheme.border,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Column(
            children: [
              Icon(
                isLocked ? Icons.lock_outline : icon,
                color: isSelected ? color : AppTheme.secondaryText,
                size: 24,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: isSelected ? color : AppTheme.secondaryText,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}