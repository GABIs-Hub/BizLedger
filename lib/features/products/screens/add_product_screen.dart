import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bizledger/features/products/providers/product_providers.dart';
import 'package:bizledger/core/theme/app_theme.dart';

class AddProductScreen extends ConsumerStatefulWidget {
  const AddProductScreen({super.key});

  @override
  ConsumerState<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends ConsumerState<AddProductScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _sellingPriceController = TextEditingController();
  final _costPriceController = TextEditingController();
  final _quantityController = TextEditingController();
  final _thresholdController = TextEditingController();
  final _categoryController = TextEditingController();

  bool _isLoading = false;
  static const double _defaultProfitMargin = 0.30;
  bool _sellingPriceEdited = false;

  @override
  void initState() {
    super.initState();

    _costPriceController.addListener(_updateSellingPrice);

    // _sellingPriceController.addListener(() {
    //   if (_sellingPriceController.text.isNotEmpty) {
    //     _sellingPriceEdited = true;
    //   }
    // });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _sellingPriceController.dispose();
    _costPriceController.dispose();
    _quantityController.dispose();
    _thresholdController.dispose();
    _categoryController.dispose();
    super.dispose();
  }

  void _updateSellingPrice() {
    if (_sellingPriceEdited) return;

    final cost = double.tryParse(_costPriceController.text);

    if (cost == null) {
      _sellingPriceController.clear();
      return;
    }

    final sellingPrice = cost * (1 + _defaultProfitMargin);

    _sellingPriceController.text = sellingPrice.toStringAsFixed(2);
  }

  Future<void> _saveProduct() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final actions = ref.read(productActionsProvider);

      await actions.addProduct(
        name: _nameController.text.trim(),
        sellingPrice: double.parse(_sellingPriceController.text),
        costPrice: double.parse(_costPriceController.text),
        quantity: int.parse(_quantityController.text),
        threshold: int.parse(_thresholdController.text),
        category: _categoryController.text.trim().isEmpty
            ? 'General'
            : _categoryController.text.trim(),
      );

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.white),
                const SizedBox(width: 12),
                Text('${_nameController.text} added successfully!'),
              ],
            ),
            backgroundColor: AppTheme.primaryTeal,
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
                Expanded(
                  child: Text(e.toString().replaceFirst(('Exception: '), '')),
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
        title: const Text('Add Product'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Header
            Text(
              'Product Details',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: AppTheme.primaryText,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Fill in the information below to add a new product',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: AppTheme.secondaryText),
            ),
            const SizedBox(height: 24),

            // Product Name
            _buildLabel('Product Name'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                hintText: 'e.g., Rice, Beans, Oil',
                prefixIcon: Icon(
                  Icons.inventory_2_outlined,
                  color: AppTheme.primaryTeal,
                ),
              ),
              textCapitalization: TextCapitalization.words,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter product name';
                }
                return null;
              },
            ),
            const SizedBox(height: 20),

            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildLabel('Cost Price'),
                      const SizedBox(height: 8),

                      TextFormField(
                        controller: _costPriceController,
                        decoration: const InputDecoration(
                          hintText: '0.00',
                          prefixText: '₦ ',
                          prefixIcon: Icon(
                            Icons.shopping_cart_outlined,
                            color: AppTheme.primaryTeal,
                          ),
                        ),
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                            RegExp(r'^\d+\.?\d{0,2}'),
                          ),
                        ],
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Required';
                          }

                          final cost = double.tryParse(value);

                          if (cost == null) {
                            return 'Invalid';
                          }

                          if (cost <= 0) {
                            return 'Must be > 0';
                          }

                          return null;
                        },
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 16),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildLabel('Selling Price'),
                      const SizedBox(height: 8),

                      TextFormField(
                        onChanged: (_) {
                          _sellingPriceEdited = true;
                        },
                        controller: _sellingPriceController,
                        decoration: const InputDecoration(
                          hintText: '0.00',
                          prefixText: '₦ ',
                          prefixIcon: Icon(
                            Icons.sell_outlined,
                            color: AppTheme.gold,
                          ),
                        ),
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                            RegExp(r'^\d+\.?\d{0,2}'),
                          ),
                        ],
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Required';
                          }

                          final sellingPrice = double.tryParse(value);

                          if (sellingPrice == null) {
                            return 'Invalid';
                          }

                          if (sellingPrice <= 0) {
                            return 'Must be > 0';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            _buildProfitHelperCard(),

            const SizedBox(height: 24),

            // Quantity and Threshold Row
            Row(
              children: [
                // Quantity
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildLabel('Quantity'),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _quantityController,
                        decoration: const InputDecoration(
                          hintText: '0',
                          prefixIcon: Icon(
                            Icons.numbers,
                            color: AppTheme.primaryTeal,
                          ),
                        ),
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Required';
                          }
                          if (int.tryParse(value) == null) {
                            return 'Invalid';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),

                // Low Stock Threshold
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildLabel('Alert At'),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _thresholdController,
                        decoration: const InputDecoration(
                          hintText: '5',
                          prefixIcon: Icon(
                            Icons.warning_amber_rounded,
                            color: AppTheme.coral,
                          ),
                        ),
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Required';
                          }
                          if (int.tryParse(value) == null) {
                            return 'Invalid';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Helper text for threshold
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.skyBlue.withValues(),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppTheme.skyBlue.withValues()),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.info_outline,
                    size: 20,
                    color: AppTheme.skyBlue,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'You\'ll get a low stock warning when quantity falls below the alert threshold',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppTheme.skyBlue,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Category
            _buildLabel('Category (Optional)'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _categoryController,
              decoration: const InputDecoration(
                hintText: 'e.g., Food, Drinks, Supplies',
                prefixIcon: Icon(
                  Icons.category_outlined,
                  color: AppTheme.primaryTeal,
                ),
              ),
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: 8),
            Text(
              'Leave empty to use "General" category',
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: AppTheme.secondaryText),
            ),
            const SizedBox(height: 32),

            // Save Button
            SizedBox(
              height: 56,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _saveProduct,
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
                          const Icon(Icons.add_circle_outline),
                          const SizedBox(width: 8),
                          Text(
                            'Add Product',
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

  Widget _buildProfitHelperCard() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.softTeal,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.primaryTeal.withValues(alpha: 0.25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.price_check_rounded,
            color: AppTheme.primaryTeal,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppTheme.primaryText,
                  height: 1.4,
                ),
                children: [
                  const TextSpan(
                    text: 'Smart Pricing\n',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  TextSpan(
                    text:
                        'Selling price is automatically calculated using the default '
                        '${(_defaultProfitMargin * 100).toInt()}% profit margin. '
                        'You can still edit it before saving. If the selling price is below cost, BizLedger will ask you to confirm the loss before continuing.',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
