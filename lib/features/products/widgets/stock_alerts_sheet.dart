// lib/features/products/widgets/stock_alerts_sheet.dart
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bizledger/core/theme/app_theme.dart';
import 'package:bizledger/data/local/app_database.dart';
import 'package:bizledger/data/models/product_extensions.dart';
import 'package:bizledger/features/products/providers/stock_alert_providers.dart';
import 'package:bizledger/features/products/screens/product_details_screen.dart';

/// The bell in the Products app bar: a badge with the number of products that
/// need attention, opening the list of them.
class StockAlertBell extends ConsumerWidget {
  const StockAlertBell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(stockAlertCountProvider);

    return IconButton(
      tooltip: count == 0 ? 'Stock alerts' : '$count stock alerts',
      icon: Badge(
        isLabelVisible: count > 0,
        label: Text('$count'),
        child: const Icon(Icons.notifications_outlined),
      ),
      onPressed: () => showStockAlertsSheet(context),
    );
  }
}

/// Opens the alert list. Pass the [context] of a widget inside the Products
/// screen: tapping a product opens its details on THAT context's navigator
/// (the current tab), so the bottom bar stays visible, even though the sheet
/// itself sits on the app's root navigator.
Future<void> showStockAlertsSheet(BuildContext context) {
  final tabNavigator = Navigator.of(context);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (sheetContext) => _StockAlertsSheet(
      onOpenProduct: (product) {
        Navigator.pop(sheetContext);
        tabNavigator.push(
          MaterialPageRoute<void>(
            builder: (_) => ProductDetailsScreen(product: product),
          ),
        );
      },
    ),
  );
}

class _StockAlertsSheet extends ConsumerWidget {
  const _StockAlertsSheet({required this.onOpenProduct});

  final void Function(Product product) onOpenProduct;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final alertsAsync = ref.watch(stockAlertsProvider);

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.7,
      ),
      child: Padding(
        padding: EdgeInsets.only(
          top: 16,
          bottom: MediaQuery.paddingOf(context).bottom + 8,
        ),
        child: alertsAsync.when(
          loading: () => const SizedBox(
            height: 160,
            child: Center(
              child: CircularProgressIndicator(color: AppTheme.primaryTeal),
            ),
          ),
          error: (error, stack) => const SizedBox(
            height: 160,
            child: Center(child: Text('Could not load stock alerts')),
          ),
          data: (alerts) {
            if (alerts.isEmpty) return const _AllStockedUp();

            final outCount = alerts.where((p) => p.isOutOfStock).length;
            final lowCount = alerts.length - outCount;

            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Stock alerts',
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        [
                          if (outCount > 0) '$outCount out of stock',
                          if (lowCount > 0) '$lowCount running low',
                        ].join(' · '),
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppTheme.secondaryText,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: alerts.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final product = alerts[index];
                      return _AlertTile(
                        product: product,
                        onTap: () => onOpenProduct(product),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _AlertTile extends StatelessWidget {
  const _AlertTile({required this.product, required this.onTap});

  final Product product;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isOut = product.isOutOfStock;
    final color = isOut ? AppTheme.coral : const Color(0xFFB58900);

    return ListTile(
      onTap: onTap,
      leading: CircleAvatar(
        backgroundColor: (isOut ? AppTheme.coral : AppTheme.gold).withValues(
          alpha: 0.15,
        ),
        child: Icon(
          isOut
              ? Icons.remove_shopping_cart_outlined
              : Icons.warning_amber_rounded,
          color: color,
        ),
      ),
      title: Text(
        product.name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        isOut
            ? 'Out of stock'
            : 'Only ${product.quantity} left · alert at ${product.threshold}',
        style: TextStyle(color: color),
      ),
      trailing: const Icon(Icons.chevron_right),
    );
  }
}

class _AllStockedUp extends StatelessWidget {
  const _AllStockedUp();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.check_circle_outline,
            size: 56,
            color: AppTheme.primaryTeal,
          ),
          const SizedBox(height: 12),
          Text(
            'All stocked up',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 4),
          Text(
            'Nothing needs restocking right now.',
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: AppTheme.secondaryText),
          ),
        ],
      ),
    );
  }
}