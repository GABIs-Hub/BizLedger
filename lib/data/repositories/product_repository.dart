import 'package:isar/isar.dart';
import '../models/product.dart';
import '../local/isar_service.dart';

class ProductRepository {
   Isar? _isar;

  // Initialize repository
  Future<Isar>  _db() async {
    _isar  ??= await IsarService.getIsar();
    return _isar!;
  }

  // Create a new product
  Future<Product> createProduct(Product product) async {
    final isar = await _db();
    await isar.writeTxn(() async {
      await isar.products.put(product);
    });
    return product;
  }

  // Get all products
  Future<List<Product>> getAllProducts() async {
    final isar = await _db();
    return await  isar.products.where().findAll();
  }

  // Get product by ID
  Future<Product?> getProductById(Id id) async {
    final isar = await _db();
    return await  isar.products.get(id);
  }

  // Update product
  Future<Product> updateProduct(Product product) async {
    final isar = await _db();
    await isar.writeTxn(() async {
      await  isar.products.put(product);
    });
    return product;
  }

  // Delete product
  Future<bool> deleteProduct(Id id) async {
    final isar = await _db();
    return await  isar.writeTxn(() async {
      return await  isar.products.delete(id);
    });
  }

  // Get low stock products
  Future<List<Product>> getLowStockProducts() async {
    final allProducts = await getAllProducts();
    return allProducts.where((p) => p.isLowStock).toList();
  }

  // Get products by category
  Future<List<Product>> getProductsByCategory(String category) async {
    final isar = await _db();
    return await  isar.products
        .filter()
        .categoryEqualTo(category)
        .findAll();
  }

  // Search products by name
  Future<List<Product>> searchProducts(String query) async {
    final isar = await _db();
    return await  isar.products
        .filter()
        .nameContains(query, caseSensitive: false)
        .findAll();
  }

  // Get all unique categories
  Future<List<String>> getAllCategories() async {
    final products = await getAllProducts();
    return products.map((p) => p.category).toSet().toList();
  }

  // Watch all products (real-time updates)
  Stream<List<Product>> watchAllProducts() {
    return Stream.fromFuture(_db()).asyncExpand(
          (isar) => isar.products.where().watch(fireImmediately: true),
    );
  }

  // Watch low stock products
  Stream<List<Product>> watchLowStockProducts() async* {
    await for (final products in watchAllProducts()) {
      yield products.where((p) => p.isLowStock).toList();
    }
  }
}