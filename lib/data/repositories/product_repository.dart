import 'package:isar/isar.dart';
import '../models/product.dart';
import '../local/isar_service.dart';

class ProductRepository {
  late Isar _isar;

  // Initialize repository
  Future<void> init() async {
    _isar = await IsarService.getIsar();
  }

  // Create a new product
  Future<Product> createProduct(Product product) async {
    await _isar.writeTxn(() async {
      await _isar.products.put(product);
    });
    return product;
  }

  // Get all products
  Future<List<Product>> getAllProducts() async {
    return await _isar.products.where().findAll();
  }

  // Get product by ID
  Future<Product?> getProductById(Id id) async {
    return await _isar.products.get(id);
  }

  // Update product
  Future<Product> updateProduct(Product product) async {
    await _isar.writeTxn(() async {
      await _isar.products.put(product);
    });
    return product;
  }

  // Delete product
  Future<bool> deleteProduct(Id id) async {
    return await _isar.writeTxn(() async {
      return await _isar.products.delete(id);
    });
  }

  // Get low stock products
  Future<List<Product>> getLowStockProducts() async {
    final allProducts = await getAllProducts();
    return allProducts.where((p) => p.isLowStock).toList();
  }

  // Get products by category
  Future<List<Product>> getProductsByCategory(String category) async {
    return await _isar.products
        .filter()
        .categoryEqualTo(category)
        .findAll();
  }

  // Search products by name
  Future<List<Product>> searchProducts(String query) async {
    return await _isar.products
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
    return _isar.products.where().watch(fireImmediately: true);
  }

  // Watch low stock products
  Stream<List<Product>> watchLowStockProducts() async* {
    await for (final products in watchAllProducts()) {
      yield products.where((p) => p.isLowStock).toList();
    }
  }
}