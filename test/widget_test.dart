import 'package:flutter_test/flutter_test.dart';
import 'package:bizledger/data/models/product.dart';
import 'package:bizledger/features/sales/providers/sale_providers.dart';

void main() {
  test('CartNotifier caps quantity to available stock', () {
    final notifier = CartNotifier();
    final product = Product(
      name: 'Rice',
      price: 1000,
      quantity: 2,
      threshold: 1,
    );

    notifier.addProduct(product);
    notifier.addProduct(product);
    notifier.addProduct(product); // should be ignored (stock cap)

    expect(notifier.state.length, 1);
    expect(notifier.state.first.quantity, 2);
  });

    // Verify that our counter starts at 0.
  test('CartNotifier removes item when quantity is set to zero', () {
    final notifier = CartNotifier();
    final product = Product(
      name: 'Beans',
      price: 800,
      quantity: 5,
      threshold: 1,
    );

  notifier.addProduct(product);
  notifier.updateQuantity(product, 0);

    expect(notifier.state, isEmpty);
  });
}
