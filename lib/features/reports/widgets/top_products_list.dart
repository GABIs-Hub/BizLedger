// lib/features/reports/widgets/top_products_list.dart
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bizledger/core/theme/app_theme.dart';
import 'package:bizledger/features/reports/providers/report_providers.dart';
import 'report_chart_helpers.dart';

/// A ranked list of the best-selling products (by quantity sold) for
/// the currently selected range, each with a proportional bar showing
/// how it compares to the top seller.
class TopProductsList extends ConsumerWidget {
  const TopProductsList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productsAsync = ref.watch(topSellingProductsProvider);

    return productsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => const ReportEmptyMessage('Could not load products'),
      data: (products) {
        if (products.isEmpty) {
          return const ReportEmptyMessage(
            'No products sold in this period yet',
          );
        }

        final topQuantity = products.first.quantitySold;

        return Column(
          children: products.map((product) {
            final ratio = topQuantity == 0
                ? 0.0
                : product.quantitySold / topQuantity;

            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primaryText.withValues(alpha: 0.04),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          product.productName,
                          style: Theme.of(context).textTheme.bodyLarge
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                      ),
                      Text(
                        '${product.quantitySold} sold',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppTheme.secondaryText,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: ratio,
                      minHeight: 6,
                      backgroundColor: AppTheme.border,
                      valueColor: const AlwaysStoppedAnimation(
                        AppTheme.primaryTeal,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        );
      },
    );
  }
}
