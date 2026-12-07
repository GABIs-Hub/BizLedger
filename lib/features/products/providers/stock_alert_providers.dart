// lib/features/products/providers/stock_alert_providers.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bizledger/data/local/app_database.dart';
import 'package:bizledger/data/models/product_extensions.dart';
import 'package:bizledger/features/products/providers/product_providers.dart';

/// Orders stock alerts by urgency: anything out of stock first, then the
/// fewest left, then A to Z so equal cases keep a stable, predictable order.
int compareStockAlerts(Product a, Product b) {
  if (a.isOutOfStock != b.isOutOfStock) return a.isOutOfStock ? -1 : 1;
  final byQuantity = a.quantity.compareTo(b.quantity);
  if (byQuantity != 0) return byQuantity;
  return a.name.toLowerCase().compareTo(b.name.toLowerCase());
}

/// Active products that need attention: out of stock, or at or below their
/// own alert threshold, most urgent first.
///
/// Built on the shared [ProductStockStatus] getters so "low" and "out" mean
/// the same thing here as everywhere else in the app. It is derived from the
/// active-products stream rather than `watchLowStockProducts`, because that
/// query deliberately leaves out products at zero, and a product that has
/// run out is the most urgent alert of all.
final stockAlertsProvider = Provider<AsyncValue<List<Product>>>((ref) {
  return ref.watch(productsStreamProvider).whenData((products) {
    return products.where((p) => p.isOutOfStock || p.isLowStock).toList()
      ..sort(compareStockAlerts);
  });
});

/// How many products need attention (the badge on the bell).
final stockAlertCountProvider = Provider<int>((ref) {
  return ref.watch(stockAlertsProvider).valueOrNull?.length ?? 0;
});