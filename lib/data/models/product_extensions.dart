// lib/data/models/product_extensions.dart
import 'package:bizledger/data/local/app_database.dart';

/// Re-adds the computed stock-status getters that lived directly on
/// the old Isar Product model. An extension is the right tool here
/// specifically because Product is generated code — this file adds
/// behavior without touching (or fighting with) the generator.
extension ProductStockStatus on Product {
  bool get isLowStock => quantity > 0 && quantity <= threshold;
  bool get isOutOfStock => quantity <= 0;
}
