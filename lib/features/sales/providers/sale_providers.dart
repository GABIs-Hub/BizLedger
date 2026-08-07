import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bizledger/data/local/database_provider.dart';
import 'package:bizledger/data/local/app_database.dart';
import 'package:bizledger/data/repositories/sale_repository.dart';
import 'package:bizledger/features/debts/providers/debt_provider.dart';

final saleRepositoryProvider = Provider<SaleRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  final debtRepository = ref.watch(debtRepositoryProvider);
  final debtPaymentRepository = ref.watch(debtPaymentRepositoryProvider);
  return SaleRepository(db, debtRepository, debtPaymentRepository);
});

final salesStreamProvider = StreamProvider<List<Sale>>((ref) {
  return ref.watch(saleRepositoryProvider).watchAllSales();
});

final todaysSalesProvider = StreamProvider<List<Sale>>((ref) {
  return ref.watch(saleRepositoryProvider).watchTodaysSales();
});

final todaysTotalProvider = FutureProvider<double>((ref) async {
  return await ref.watch(saleRepositoryProvider).getTodayTotal();
});

final saleActionsProvider = Provider((ref) {
  return SaleActions(ref.watch(saleRepositoryProvider));
});

final cartProvider = StateNotifierProvider<CartNotifier, List<CartItem>>((ref) {
  return CartNotifier();
});

class CartItem {
  final Product product;
  final int quantity;

  CartItem({required this.product, required this.quantity});

  double get subtotal => product.sellingPrice * quantity;

  double? get grossProfit => product.costPrice == null
      ? null
      : (product.sellingPrice - product.costPrice!) * quantity;

  bool get isBelowCost => grossProfit != null && grossProfit! < 0;

  CartItem copyWith({int? quantity}) {
    return CartItem(product: product, quantity: quantity ?? this.quantity);
  }
}

class CartNotifier extends StateNotifier<List<CartItem>> {
  CartNotifier() : super([]);

  void addProduct(Product product) {
    final existingIndex = state.indexWhere(
      (item) => item.product.id == product.id,
    );
    if (existingIndex >= 0) {
      final existing = state[existingIndex];
      state = [
        ...state.sublist(0, existingIndex),
        existing.copyWith(quantity: existing.quantity + 1),
        ...state.sublist(existingIndex + 1),
      ];
    } else {
      state = [...state, CartItem(product: product, quantity: 1)];
    }
  }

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

  void removeProduct(Product product) {
    state = state.where((item) => item.product.id != product.id).toList();
  }

  void clear() => state = [];

  double get total => state.fold(0.0, (sum, item) => sum + item.subtotal);
}

class SaleActions {
  final SaleRepository _saleRepository;
  SaleActions(this._saleRepository);

  Future<Sale> completeSale({
    required List<CartItem> items,
    required String paymentType,
    String? customerName,
    double? partPaymentAmount,
  }) async {
    if (items.isEmpty) {
      throw Exception('Cannot create sale with no items');
    }
    return await _saleRepository.createSale(
      items: items,
      paymentType: paymentType,
      customerName: customerName,
      partPaymentAmount: partPaymentAmount,
    );
  }

  Future<void> deleteSale(int id) async {
    await _saleRepository.deleteSale(id);
  }
}

final saleItemsProvider = StreamProvider.family<List<SaleItem>, int>((
  ref,
  saleId,
) {
  return ref.watch(saleRepositoryProvider).watchItemsForSale(saleId);
});
