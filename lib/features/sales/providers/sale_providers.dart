import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bizledger/core/providers/today_provider.dart';
import 'package:bizledger/core/utils/money.dart';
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

enum SalesSort { newest, oldest, highestAmount, lowestAmount }

extension SalesSortLabel on SalesSort {
  String get label {
    switch (this) {
      case SalesSort.newest:
        return 'Newest first';
      case SalesSort.oldest:
        return 'Oldest first';
      case SalesSort.highestAmount:
        return 'Highest amount';
      case SalesSort.lowestAmount:
        return 'Lowest amount';
    }
  }
}

final selectedSalesSortProvider = StateProvider<SalesSort>(
  (ref) => SalesSort.newest,
);

final sortedSalesStreamProvider = Provider<AsyncValue<List<Sale>>>((ref) {
  final salesAsync = ref.watch(salesStreamProvider);
  final sort = ref.watch(selectedSalesSortProvider);
  return salesAsync.whenData((sales) => sortSales(sales, sort));
});

List<Sale> sortSales(List<Sale> sales, SalesSort sort) {
  final sorted = List<Sale>.of(sales);
  sorted.sort((a, b) {
    switch (sort) {
      case SalesSort.newest:
        return _compareDates(b, a);
      case SalesSort.oldest:
        return _compareDates(a, b);
      case SalesSort.highestAmount:
        return _compareNumbers(b.total, a.total, b.id, a.id);
      case SalesSort.lowestAmount:
        return _compareNumbers(a.total, b.total, a.id, b.id);
    }
  });
  return sorted;
}

int _compareDates(Sale a, Sale b) {
  final byDate = a.date.compareTo(b.date);
  return byDate == 0 ? a.id.compareTo(b.id) : byDate;
}

int _compareNumbers(double a, double b, int aId, int bId) {
  final byAmount = a.compareTo(b);
  return byAmount == 0 ? aId.compareTo(bId) : byAmount;
}

/// Today's sales, live. Watching [todayRangeProvider] means this stream is
/// rebuilt on the new day when midnight passes.
final todaysSalesProvider = StreamProvider<List<Sale>>((ref) {
  final (start, end) = ref.watch(todayRangeProvider);
  return ref.watch(saleRepositoryProvider).watchSalesBetween(start, end);
});

/// Today's revenue, derived from [todaysSalesProvider].
///
/// This used to be a one-shot FutureProvider: it ran its query once and
/// never again, so a new sale did not change the number until the app was
/// restarted. Deriving it from the stream makes it update with every sale,
/// and means the revenue figure and the sales count come from one query
/// and can never disagree. The sum is done in whole kobo (see Money).
final todaysTotalProvider = Provider<AsyncValue<double>>((ref) {
  return ref
      .watch(todaysSalesProvider)
      .whenData(
        (sales) => Money.fromKobo(Money.sumToKobo(sales.map((s) => s.total))),
      );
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