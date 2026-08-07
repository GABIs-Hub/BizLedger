// lib/data/repositories/product_repository.dart
import 'package:drift/drift.dart';
import 'package:bizledger/data/local/app_database.dart';

class ProductRepository {
  final AppDatabase _db;
  ProductRepository(this._db);

  Stream<List<Product>> watchAllProducts() {
    return _db.select(_db.products).watch();
  }

  /// "Low stock" used to be a computed getter on the Isar model
  /// (`product.isLowStock`), evaluated in Dart after loading every row.
  /// Here it's a genuine WHERE clause — SQLite filters at the database
  /// level, only handing back rows that already qualify. For a handful
  /// of products this makes no practical difference; it's still the
  /// more correct place for the filter to live once inventories grow.
  Stream<List<Product>> watchLowStockProducts() {
    return (_db.select(_db.products)..where(
          (p) =>
              p.quantity.isSmallerOrEqual(p.threshold) &
              p.quantity.isBiggerThanValue(0),
        ))
        .watch();
  }

  Future<Product> createProduct({
    required String name,
    required double sellingPrice,
    double? costPrice,
    required int quantity,
    required int threshold,
    String category = 'General',
  }) async {
    final normalizedName = _normalizeName(name);
    if (normalizedName.isEmpty) {
      throw ArgumentError('Product name is required.');
    }
    _validateProductValues(
      sellingPrice: sellingPrice,
      costPrice: costPrice,
      quantity: quantity,
      threshold: threshold,
    );

    final existing = await _findByNormalizedName(normalizedName);

    if (existing != null) {
      throw Exception('A product named "${existing.name}" already exists.');
    }
    final id = await _db
        .into(_db.products)
        .insert(
          ProductsCompanion.insert(
            name: name.trim(),
            sellingPrice: sellingPrice,
            costPrice: Value(costPrice),
            quantity: quantity,
            threshold: threshold,
            category: Value(category),
          ),
        );
    return (_db.select(
      _db.products,
    )..where((p) => p.id.equals(id))).getSingle();
  }

  Future<void> updateProduct(Product product) async {
    _validateProductValues(
      sellingPrice: product.sellingPrice,
      costPrice: product.costPrice,
      quantity: product.quantity,
      threshold: product.threshold,
    );
    final existing = await _findByNormalizedName(_normalizeName(product.name));

    if (existing != null && existing.id != product.id) {
      throw Exception('A product named "${existing.name}" already exists.');
    }

    await _db
        .update(_db.products)
        .replace(product.copyWith(name: product.name.trim()));
  }

  Future<void> deleteProduct(int id) async {
    await (_db.delete(_db.products)..where((p) => p.id.equals(id))).go();
  }

  /// Previously: `product.reduceStock(amount); await repository.updateProduct(product);`
  /// — mutate a Dart object in memory, then write the whole thing back.
  ///
  /// That pattern is gone, and it's gone for a structural reason, not a
  /// style choice: Drift's generated `Product` class is an immutable
  /// value object (this is standard for all Drift/Freezed-style
  /// generated data classes) — there's no `reduceStock()` method to
  /// call on it, and no way to mutate its `quantity` field in place.
  ///
  /// Instead, the repository performs an atomic SQL UPDATE directly:
  /// `quantity = quantity - amount`, computed by the database itself in
  /// one step. This is actually a meaningful correctness improvement,
  /// not just a syntax change — the old pattern (read quantity into
  /// Dart, subtract, write back) has a race condition if two sales
  /// somehow reduced the same product's stock concurrently; whichever
  /// write landed last would silently overwrite the other's decrement.
  /// An atomic SQL expression can't lose an update that way.
  Future<void> reduceStock(int productId, int amount) async {
    if (amount <= 0) {
      throw ArgumentError('Stock reduction must be greater than zero.');
    }
    final updated =
        await (_db.update(_db.products)..where(
              (p) =>
                  p.id.equals(productId) &
                  p.quantity.isBiggerOrEqualValue(amount),
            ))
            .write(
              ProductsCompanion.custom(
                quantity: _db.products.quantity - Variable(amount),
              ),
            );
    if (updated != 1) {
      throw StateError('Insufficient stock or product not found.');
    }
  }

  Future<void> addStock(int productId, int amount) async {
    if (amount <= 0) {
      throw ArgumentError('Stock addition must be greater than zero.');
    }
    await (_db.update(
      _db.products,
    )..where((p) => p.id.equals(productId))).write(
      ProductsCompanion.custom(
        quantity: _db.products.quantity + Variable(amount),
      ),
    );
  }

  String _normalizeName(String name) => name.trim().toLowerCase();

  Future<Product?> _findByNormalizedName(String normalizedName) async {
    final products = await _db.select(_db.products).get();
    for (final product in products) {
      if (_normalizeName(product.name) == normalizedName) {
        return product;
      }
    }
    return null;
  }

  void _validateProductValues({
    required double sellingPrice,
    required double? costPrice,
    required int quantity,
    required int threshold,
  }) {
    if (sellingPrice < 0 || (costPrice != null && costPrice < 0)) {
      throw ArgumentError('Prices cannot be negative.');
    }
    if (quantity < 0 || threshold < 0) {
      throw ArgumentError('Stock and threshold cannot be negative.');
    }
  }
}
