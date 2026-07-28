import 'package:flutter/material.dart';
import 'package:bizledger/data/local/app_database.dart';
import 'package:bizledger/core/theme/app_theme.dart';

class ProductDetailsScreen extends StatelessWidget {
  final Product product;

  const ProductDetailsScreen({
    super.key,
    required this.product,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(product.name),
      ),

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
                    style: Theme.of(context)
                        .textTheme
                        .headlineMedium
                        ?.copyWith(
                      color: AppTheme.primaryTeal,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    product.quantity == 0
                        ? 'Out of stock'
                        : 'Available',
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),


            _buildInfoCard(
              context,
              title: 'Pricing',
              child: Column(
                children: [

                  _priceRow(
                    'Cost Price',
                    product.costPrice,
                  ),

                  _priceRow(
                    'Selling Price',
                    product.sellingPrice,
                  ),

                ],
              ),
            ),

            const SizedBox(height: 24),


            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  // Add stock
                },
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
          crossAxisAlignment:
          CrossAxisAlignment.start,
          children: [

            Text(
              title,
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            child,

          ],
        ),
      ),
    );
  }



  Widget _priceRow(
      String label,
      double? value,
      ) {

    return Padding(
      padding:
      const EdgeInsets.symmetric(vertical: 6),

      child: Row(
        mainAxisAlignment:
        MainAxisAlignment.spaceBetween,

        children: [

          Text(label),

          Text(
            value == null
                ? 'Not set'
                : '₦${value.toStringAsFixed(2)}',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),

        ],
      ),
    );
  }
}