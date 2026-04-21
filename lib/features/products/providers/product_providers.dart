import 'package:bizledger/data/local/isar_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';
import '../../../data/models/product.dart';
import '../../../data/repositories/product_repository.dart';

// Repository provider
final productRepositoryProvider = Provider<ProductRepository>((ref) {
  final isarService = ref.watch(isarServiceProvider);
  return ProductRepository(isarService);
});

// Stream provider for all products
final productsStreamProvider = StreamProvider<List<Product>>((ref) {
  final repository = ref.watch(productRepositoryProvider);
  return repository.watchAllProducts();
});

// Stream provider for low stock products
final lowStockProductsProvider = StreamProvider<List<Product>>((ref) {
  final repository = ref.watch(productRepositoryProvider);
  return repository.watchLowStockProducts();
});

// Provider for product operations
final productActionsProvider = Provider((ref) {
  final repository = ref.watch(productRepositoryProvider);
  return ProductActions(repository);
});

// Product actions class
class ProductActions {
  final ProductRepository _repository;

  ProductActions(this._repository);

  Future<Product> addProduct({
    required String name,
    required double price,
    required int quantity,
    required int threshold,
    String category = 'General',
  }) async {
    final product = Product(
      name: name,
      price: price,
      quantity: quantity,
      threshold: threshold,
      category: category,
    );
    return await _repository.createProduct(product);
  }

  Future<void> updateProduct(Product product) async {
    await _repository.updateProduct(product);
  }

  Future<void> deleteProduct(Id id) async {
    await _repository.deleteProduct(id);
  }

  Future<void> reduceStock(Product product, int amount) async {
    product.reduceStock(amount);
    await _repository.updateProduct(product);
  }

  Future<void> addStock(Product product, int amount) async {
    product.addStock(amount);
    await _repository.updateProduct(product);
  }
}