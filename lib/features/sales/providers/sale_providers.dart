import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';
import 'package:bizledger/data/models/sale.dart';
import 'package:bizledger/data/models/product.dart';
import 'package:bizledger/data/repositories/sale_repository.dart';
import 'package:bizledger/data/repositories/product_repository.dart';
import 'package:bizledger/features/products/providers/product_providers.dart';

// Repository provider
final saleRepositoryProvider = Provider<SaleRepository>((ref) {
  final repo = SaleRepository();
  repo.init();
  return repo;
});

// Stream provider for all sales
final salesStreamProvider = StreamProvider<List<Sale>>((ref) {
  final repository = ref.watch(saleRepositoryProvider);
  return repository.watchAllSales();
});

// Stream provider for today's sales
final todaysSalesProvider = StreamProvider<List<Sale>>((ref) {
  final repository = ref.watch(saleRepositoryProvider);
  return repository.watchTodaysSales();
});

// Provider for today's total
final todaysTotalProvider = FutureProvider<double>((ref) async {
  final repository = ref.watch(saleRepositoryProvider);
  return await repository.getTodaysTotal();
});

// Provider for sale actions
final saleActionsProvider = Provider((ref) {
  final saleRepo = ref.watch(saleRepositoryProvider);
  final productRepo = ref.watch(productRepositoryProvider);
  return SaleActions(saleRepo, productRepo);
});

// Provider for managing cart items (items being added to current sale)
final cartProvider = StateNotifierProvider<CartNotifier, List<CartItem>>((ref) {
  return CartNotifier();
});

// Cart item model
class CartItem {
  final Product product;
  final int quantity;

  CartItem({required this.product, required this.quantity});

  double get subtotal => product.price * quantity;

  CartItem copyWith({int? quantity}) {
    return CartItem(
      product: product,
      quantity: quantity ?? this.quantity,
    );
  }
}

// Cart state manager
class CartNotifier extends StateNotifier<List<CartItem>> {
  CartNotifier() : super([]);

  // Add product to cart
  void addProduct(Product product) {
    final existingIndex = state.indexWhere((item) => item.product.id == product.id);

    if (existingIndex >= 0) {
      // Product already in cart - increase quantity
      final existing = state[existingIndex];
      state = [
        ...state.sublist(0, existingIndex),
        existing.copyWith(quantity: existing.quantity + 1),
        ...state.sublist(existingIndex + 1),
      ];
    } else {
      // New product - add to cart
      state = [...state, CartItem(product: product, quantity: 1)];
    }
  }

  // Update quantity
  void updateQuantity(Product product, int quantity) {
    if (quantity <= 0) {
      removeProduct(product);
      return;
    }

    final index = state.indexWhere((item) => item.product.id == product.id);
    if (index >= 0) {
      state = [
        ...state.sublist(0, index),
        state[index].copyWith(quantity: quantity),
        ...state.sublist(index + 1),
      ];
    }
  }

  // Remove product from cart
  void removeProduct(Product product) {
    state = state.where((item) => item.product.id != product.id).toList();
  }

  // Clear cart
  void clear() {
    state = [];
  }

  // Get total
  double get total => state.fold(0.0, (sum, item) => sum + item.subtotal);
}

// Sale actions
class SaleActions {
  final SaleRepository _saleRepository;
  final ProductRepository _productRepository;

  SaleActions(this._saleRepository, this._productRepository);

  Future<Sale> completeSale({
    required List<CartItem> items,
    required String paymentType,
    String? customerName,
  }) async {
    if (items.isEmpty) {
      throw Exception('Cannot create sale with no items');
    }

    // Convert cart items to sale items
    final saleItems = items.map((cartItem) {
      return SaleItemData()
        ..productId = cartItem.product.id
        ..productName = cartItem.product.name
        ..quantity = cartItem.quantity
        ..price = cartItem.product.price;
    }).toList();

    // Calculate total
    final total = items.fold(0.0, (sum, item) => sum + item.subtotal);

    // Create sale
    final sale = Sale(
      total: total,
      paymentType: paymentType,
      items: saleItems,
      customerName: customerName,
    );

    // Save to database (this will also reduce stock)
    return await _saleRepository.createSale(sale);
  }

  Future<void> deleteSale(Id id) async {
    await _saleRepository.deleteSale(id);
  }
}