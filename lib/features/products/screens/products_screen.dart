import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bizledger/data/local/app_database.dart';
import 'package:bizledger/data/models/product_extensions.dart';
import 'package:bizledger/features/products/providers/product_providers.dart';
import 'package:bizledger/core/theme/app_theme.dart';
import 'add_product_screen.dart';
import 'product_details_screen.dart';
import 'package:bizledger/shared/widgets/app_drawer.dart';
import 'package:bizledger/core/utils/currency_formatter.dart';
import 'package:bizledger/shared/widgets/app_route_leading.dart';

class ProductsScreen extends ConsumerWidget {
  const ProductsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedFilter = ref.watch(productListFilterProvider);
    final showArchived = selectedFilter == ProductListFilter.archived;
    final productsAsync = ref.watch(
      showArchived ? archivedProductsStreamProvider : productsStreamProvider,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Products'),
        leading: const AppRouteLeading(hasDrawer: true),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {
              // TODO: Show notifications
            },
          ),
        ],
      ),
      drawer: const AppDrawer(),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: SegmentedButton<ProductListFilter>(
              segments: const [
                ButtonSegment(
                  value: ProductListFilter.active,
                  label: Text('Active'),
                  icon: Icon(Icons.inventory_2_outlined),
                ),
                ButtonSegment(
                  value: ProductListFilter.archived,
                  label: Text('Archived'),
                  icon: Icon(Icons.archive_outlined),
                ),
              ],
              selected: {selectedFilter},
              onSelectionChanged: (selection) =>
                  ref.read(productListFilterProvider.notifier).state =
                      selection.first,
            ),
          ),
          Expanded(
            child: productsAsync.when(
              loading: () => const Center(
                child: CircularProgressIndicator(color: AppTheme.primaryTeal),
              ),
              error: (error, stack) => Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.error_outline, size: 64, color: AppTheme.coral),
                    const SizedBox(height: 16),
                    Text(
                      'Something went wrong',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      error.toString(),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppTheme.secondaryText,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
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
                          showArchived
                              ? 'No archived products'
                              : 'No products yet',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          showArchived
                              ? 'Archived products will appear here'
                              : 'Add your first product to get started',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: AppTheme.secondaryText),
                        ),
                      ],
                    ),
                  );
                }

                // Count low stock products
                final lowStockCount = showArchived
                    ? 0
                    : products.where((p) => p.isLowStock).length;

                return Column(
                  children: [
                    // Low stock warning banner
                    if (lowStockCount > 0)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                        decoration: BoxDecoration(
                          color: AppTheme.coral.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppTheme.coral.withValues(alpha: 0.2),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.warning_amber_rounded,
                              color: AppTheme.coral,
                              size: 24,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                '$lowStockCount ${lowStockCount == 1 ? "product is" : "products are"} running low on stock',
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(
                                      color: AppTheme.coral,
                                      fontWeight: FontWeight.w600,
                                    ),
                              ),
                            ),
                          ],
                        ),
                      ),

                    // Products list
                    Expanded(
                      child: ListView.builder(
                        itemCount: products.length,
                        padding: const EdgeInsets.all(16),
                        itemBuilder: (context, index) {
                          final product = products[index];
                          return ProductCard(
                            product: product,
                            isArchived: showArchived,
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: showArchived
          ? null
          : FloatingActionButton.extended(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AddProductScreen(),
                  ),
                );
              },
              icon: const Icon(Icons.add),
              label: const Text('Add Product'),
            ),
    );
  }
}

class ProductCard extends ConsumerWidget {
  final Product product;
  final bool isArchived;

  const ProductCard({
    super.key,
    required this.product,
    this.isArchived = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final actions = ref.read(productActionsProvider);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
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
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ProductDetailsScreen(product: product),
                ),
              );
            },
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  // Stock indicator
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: product.isOutOfStock
                          ? AppTheme.secondaryText.withValues(alpha: 0.1)
                          : product.isLowStock
                          ? AppTheme.coral.withValues(alpha: 0.1)
                          : AppTheme.primaryTeal.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          product.quantity.toString(),
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(
                                color: product.isOutOfStock
                                    ? AppTheme.secondaryText
                                    : product.isLowStock
                                    ? AppTheme.coral
                                    : AppTheme.primaryTeal,
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        Text(
                          'stock',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                fontSize: 10,
                                color: product.isOutOfStock
                                    ? AppTheme.secondaryText
                                    : product.isLowStock
                                    ? AppTheme.coral
                                    : AppTheme.primaryTeal,
                              ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),

                  // Product info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          product.name,
                          style: Theme.of(context).textTheme.bodyLarge
                              ?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: AppTheme.primaryText,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppTheme.softTeal,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                product.category,
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(
                                      color: AppTheme.darkTeal,
                                      fontWeight: FontWeight.w500,
                                      fontSize: 11,
                                    ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            if (product.isLowStock)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: AppTheme.coral.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.warning_amber_rounded,
                                      size: 12,
                                      color: AppTheme.coral,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      'Low Stock',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            color: AppTheme.coral,
                                            fontWeight: FontWeight.w600,
                                            fontSize: 11,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          product.sellingPrice.toNaira,
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(
                                color: AppTheme.primaryTeal,
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                      ],
                    ),
                  ),

                  // Archived products can be restored without changing their
                  // quantity, pricing, or historical references.
                  IconButton(
                    icon: Icon(
                      isArchived
                          ? Icons.unarchive_outlined
                          : Icons.archive_outlined,
                    ),
                    color: isArchived ? AppTheme.primaryTeal : AppTheme.coral,
                    onPressed: () async {
                      final confirmed = await showDialog<bool>(
                        context: context,
                        builder: (context) => AlertDialog(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          title: Text(
                            isArchived ? 'Restore Product' : 'Archive Product',
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          content: Text(
                            isArchived
                                ? 'Restore ${product.name} to active inventory? Its stock, pricing, and history will be preserved.'
                                : 'Archive ${product.name}? It will be removed from active inventory, but historical sales will be preserved.',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          actions: [
                            OutlinedButton(
                              onPressed: () => Navigator.pop(context, false),
                              child: const Text('Cancel'),
                            ),
                            ElevatedButton(
                              onPressed: () => Navigator.pop(context, true),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: isArchived
                                    ? AppTheme.primaryTeal
                                    : AppTheme.coral,
                              ),
                              child: Text(isArchived ? 'Restore' : 'Archive'),
                            ),
                          ],
                        ),
                      );

                      if (confirmed == true) {
                        if (isArchived) {
                          await actions.restoreProduct(product.id);
                        } else {
                          await actions.deleteProduct(product.id);
                        }
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                isArchived
                                    ? '${product.name} restored'
                                    : '${product.name} archived',
                              ),
                              backgroundColor: AppTheme.primaryTeal,
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          );
                        }
                      }
                    },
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
