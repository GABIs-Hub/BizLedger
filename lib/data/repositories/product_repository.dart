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
    return (_db.select(_db.products)
      ..where((p) => p.quantity.isSmallerOrEqualValue(p.threshold as int)))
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
    final existing = await findByName(name);

    if (existing != null) {
      throw Exception(
        'A product named "${existing.name}" already exists.',
      );
    }
    final id = await _db.into(_db.products).insert(
      ProductsCompanion.insert(
        name: name,
        sellingPrice: sellingPrice,
        costPrice: Value(costPrice),
        quantity: quantity,
        threshold: threshold,
        category: Value(category),
      ),
    );
    return (_db.select(_db.products)..where((p) => p.id.equals(id)))
        .getSingle();
  }

  Future<void> updateProduct(Product product) async {
    final existing = await findByName(product.name);

    if (existing != null && existing.id != product.id) {
      throw Exception(
        'A product named "${existing.name}" already exists.',
      );
    }

    await _db.update(_db.products).replace(product);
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
    await (_db.update(_db.products)..where((p) => p.id.equals(productId)))
        .write(
      ProductsCompanion.custom(
        quantity: _db.products.quantity - Variable(amount),
      ),
    );
  }

  Future<void> addStock(int productId, int amount) async {
    await (_db.update(_db.products)..where((p) => p.id.equals(productId)))
        .write(
      ProductsCompanion.custom(
        quantity: _db.products.quantity + Variable(amount),
      ),
    );
  }
}

Future<Product?> findByName(String name) async {
  final normalized = name.trim().toLowerCase();

  var _db; //FIX THIS: _db is not defined in this context. You need to pass the database instance to this function or make it a method of ProductRepository.
  final products = await _db.select(_db.products).get();

  for (final product in products) {
    if (product.name.trim().toLowerCase() == normalized) {
      return product;
    }
  }

  return null;
}