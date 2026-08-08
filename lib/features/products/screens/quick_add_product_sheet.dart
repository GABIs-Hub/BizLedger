import 'package:bizledger/core/theme/app_theme.dart';
// import 'package:bizledger/data/local/app_database.dart';
import 'package:bizledger/features/products/providers/product_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

/// A deliberately minimal creation form, surfaced mid-sale. Unlike
/// AddProductScreen — which asks for cost, selling price, quantity,
/// low-stock threshold, and category — this only asks what's needed
/// to finish the sale RIGHT NOW: name, selling price, and how many
/// units are physically in front of the cashier. Everything else
/// (category, threshold, and possibly cost price) can be filled in
/// properly later from Inventory. Speed at the point of sale is the
/// entire point of Milestone 5 — a 6-field form here would defeat it.
class QuickAddProductSheet extends ConsumerStatefulWidget {
  final String initialName;
  const QuickAddProductSheet({super.key, this.initialName = ''});

  @override
  ConsumerState<QuickAddProductSheet> createState() =>
      _QuickAddProductSheetState();
}

class _QuickAddProductSheetState extends ConsumerState<QuickAddProductSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  final _sellingPriceController = TextEditingController();
  final _costPriceController = TextEditingController();
  final _quantityController = TextEditingController(text: '1');
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    // Pre-fills with whatever the cashier already typed in the search
    // bar — no reason to make them retype the name they just searched
    // for and got zero matches on.
    _nameController = TextEditingController(text: widget.initialName);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _sellingPriceController.dispose();
    _costPriceController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    try {
      final actions = ref.read(productActionsProvider);
      final product = await actions.addProduct(
        name: _nameController.text.trim(),
        sellingPrice: double.parse(_sellingPriceController.text.trim()),
        costPrice: _costPriceController.text.trim().isEmpty
            ? null
            : double.parse(_costPriceController.text.trim()),
        quantity: int.parse(_quantityController.text.trim()),
        // threshold: 1 is a sane, harmless default — a product created
        // this way hasn't had a real restock policy thought through
        // yet. It just means "warn me once this exact unit runs out,"
        // which is strictly better than no warning at all. Whoever
        // manages Inventory can raise it properly later.
        threshold: 1,
      );

      // Returning the created Product via Navigator.pop's result lets
      // the caller (NewSaleScreen) add it straight to the cart without
      // needing a second lookup — the repository already handed us
      // back the fully-formed row, id and all.
      if (mounted) Navigator.pop(context, product);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: AppTheme.coral,
            behavior: SnackBarBehavior.floating,
          ),
        );
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Quick Add Product',
              style: GoogleFonts.spaceGrotesk(fontSize: 20),
            ),
            const SizedBox(height: 4),
            Text(
              'Just enough to complete this sale — add full details later from Inventory.',
              style: GoogleFonts.spaceGrotesk(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _nameController,
              autofocus: widget.initialName.isEmpty,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Product Name',
                prefixIcon: Icon(Icons.inventory_2_outlined),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _sellingPriceController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(
                        RegExp(r'^\d+\.?\d{0,2}'),
                      ),
                    ],
                    decoration: const InputDecoration(
                      labelText: 'Selling Price (₦)',
                    ),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return 'Required';
                      final p = double.tryParse(v.trim());
                      if (p == null || p <= 0) return 'Invalid';
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _costPriceController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(
                        RegExp(r'^\d+\.?\d{0,2}'),
                      ),
                    ],
                    decoration: const InputDecoration(
                      labelText: 'Cost (optional)',
                    ),
                    validator: (v) {
                      // Genuinely optional — empty is valid. Only
                      // reject it if something was typed and it's junk.
                      if (v == null || v.trim().isEmpty) return null;
                      final p = double.tryParse(v.trim());
                      if (p == null || p < 0) return 'Invalid';
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _quantityController,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                labelText: 'Quantity in Stock',
                prefixIcon: Icon(Icons.numbers),
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Required';
                final q = int.tryParse(v.trim());
                if (q == null || q <= 0) return 'Must be greater than 0';
                return null;
              },
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: _isSaving ? null : _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryTeal,
                ),
                child: _isSaving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : Text(
                        'Add & Continue Sale',
                        style: GoogleFonts.spaceGrotesk(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
