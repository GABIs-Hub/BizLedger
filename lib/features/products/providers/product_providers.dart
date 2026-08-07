import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bizledger/data/local/database_provider.dart';
import 'package:bizledger/data/local/app_database.dart';
import 'package:bizledger/data/repositories/product_repository.dart';

enum ProductListFilter { active, archived }

final productRepositoryProvider = Provider<ProductRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return ProductRepository(db);
});

final productsStreamProvider = StreamProvider<List<Product>>((ref) {
  return ref.watch(productRepositoryProvider).watchAllProducts();
});

final archivedProductsStreamProvider = StreamProvider<List<Product>>((ref) {
  return ref.watch(productRepositoryProvider).watchArchivedProducts();
});

final productListFilterProvider = StateProvider<ProductListFilter>(
  (ref) => ProductListFilter.active,
);

final productStreamProvider = StreamProvider.family<Product?, int>((
  ref,
  productId,
) {
  return ref.watch(productRepositoryProvider).watchProduct(productId);
});

final lowStockProductsProvider = StreamProvider<List<Product>>((ref) {
  return ref.watch(productRepositoryProvider).watchLowStockProducts();
});

final stockAdjustmentsProvider =
    StreamProvider.family<List<StockAdjustment>, int>((ref, productId) {
      return ref
          .watch(productRepositoryProvider)
          .watchStockAdjustments(productId);
    });

final productActionsProvider = Provider((ref) {
  final repository = ref.watch(productRepositoryProvider);
  return ProductActions(repository);
});

class ProductActions {
  final ProductRepository _repository;
  ProductActions(this._repository);

  Future<Product> addProduct({
    required String name,
    required double sellingPrice,
    double? costPrice,
    required int quantity,
    required int threshold,
    String category = 'General',
  }) async {
    return await _repository.createProduct(
      name: name,
      sellingPrice: sellingPrice,
      costPrice: costPrice,
      quantity: quantity,
      threshold: threshold,
      category: category,
    );
  }

  Future<void> updateProduct(Product product) async {
    await _repository.updateProduct(product);
  }

  Future<void> deleteProduct(int id) async {
    await _repository.deleteProduct(id);
  }

  Future<void> restoreProduct(int id) async {
    await _repository.restoreProduct(id);
  }

  Future<void> reduceStock(
    Product product,
    int amount, {
    String reason = 'Other',
  }) async {
    await _repository.reduceStock(product.id, amount, reason: reason);
  }

  Future<void> addStock(
    Product product,
    int amount, {
    String reason = 'Other',
  }) async {
    await _repository.addStock(product.id, amount, reason: reason);
  }
}
