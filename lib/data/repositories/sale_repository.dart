// lib/data/repositories/sale_repository.dart
import 'package:drift/drift.dart';
import 'package:bizledger/data/local/app_database.dart';
import 'package:bizledger/features/sales/providers/sale_providers.dart'; // for CartItem

class SaleRepository {
  final AppDatabase _db;
  SaleRepository(this._db);

  Stream<List<Sale>> watchAllSales() {
    final query = _db.select(_db.sales)
      ..orderBy([(s) => OrderingTerm(expression: s.date, mode: OrderingMode.desc)]);
    return query.watch();
  }

  Stream<List<Sale>> watchTodaysSales() {
    final start = DateTime.now();
    final startOfDay = DateTime(start.year, start.month, start.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));
    return (_db.select(_db.sales)
      ..where((s) =>
      s.date.isBiggerOrEqualValue(startOfDay) &
      s.date.isSmallerThanValue(endOfDay))
      ..orderBy([(s) => OrderingTerm(expression: s.date, mode: OrderingMode.desc)]))
        .watch();
  }

  Future<double> getTodayTotal() async {
    final start = DateTime.now();
    final startOfDay = DateTime(start.year, start.month, start.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));
    final todays = await (_db.select(_db.sales)
      ..where((s) =>
      s.date.isBiggerOrEqualValue(startOfDay) &
      s.date.isSmallerThanValue(endOfDay)))
        .get();
    return todays.fold<double>(0.0, (sum, e) => sum + e.total);
  }

  /// In the Isar model, `sale.items` traveled attached to the Sale
  /// object automatically (an `@embedded` value list). In Drift's
  /// relational world, items are a genuinely separate table — there is
  /// no "Sale with items baked in." Any screen that needs the line-item
  /// breakdown for a specific sale calls this method separately.
  Stream<List<SaleItem>> watchItemsForSale(int saleId) {
    return (_db.select(_db.saleItems)..where((i) => i.saleId.equals(saleId))).watch();
  }

  /// Creates a sale, its line items, and reduces stock for every
  /// product sold — inside one transaction.
  ///
  /// Why a transaction specifically: this is 1 sale-row insert + N
  /// item-row inserts + N stock updates, and they must all succeed or
  /// all fail together. Without `_db.transaction()`, a crash mid-loop
  /// could leave you with a sale recorded but stock never reduced — or
  /// stock reduced with no sale record explaining why. For a
  /// bookkeeping app, that's the kind of silent data corruption that's
  /// far worse than a visible crash.
  Future<Sale> createSale({
    required List<CartItem> items,
    required String paymentType,
    String? customerName,
  }) async {
    if (items.isEmpty) {
      throw Exception('Cannot create sale with no items');
    }

    final total = items.fold(0.0, (sum, item) => sum + item.subtotal);

    return _db.transaction(() async {
      final saleId = await _db.into(_db.sales).insert(
        SalesCompanion.insert(
          total: total,
          paymentType: paymentType,
          customerName: Value(customerName),
        ),
      );

      for (final item in items) {
        await _db.into(_db.saleItems).insert(
          SaleItemsCompanion.insert(
            saleId: saleId,
            productId: item.product.id,
            productName: item.product.name,
            quantity: item.quantity,
            price: item.product.sellingPrice,
          ),
        );

        await (_db.update(_db.products)..where((p) => p.id.equals(item.product.id)))
            .write(
          ProductsCompanion.custom(
            quantity: _db.products.quantity - Variable(item.quantity),
          ),
        );
      }

      return (_db.select(_db.sales)..where((s) => s.id.equals(saleId))).getSingle();
    });
  }

  Future<void> deleteSale(int id) async {
    // Drift doesn't cascade-delete related rows automatically. Deleting
    // only the Sale row would leave its SaleItems orphaned in the table
    // forever — harmless in the sense that they won't crash anything,
    // but they'd quietly pollute the data and mess up any future report
    // that scans the whole SaleItems table. Delete both, in one transaction.
    await _db.transaction(() async {
      await (_db.delete(_db.saleItems)..where((i) => i.saleId.equals(id))).go();
      await (_db.delete(_db.sales)..where((s) => s.id.equals(id))).go();
    });
  }
}