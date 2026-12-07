import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bizledger/data/local/app_database.dart';
import 'package:bizledger/data/local/database_provider.dart';
import 'package:bizledger/data/repositories/product_repository.dart';
import 'package:bizledger/features/products/providers/stock_alert_providers.dart';

Future<void> _pumpUntil(bool Function() condition) async {
  for (var i = 0; i < 200 && !condition(); i++) {
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
}

void main() {
  late AppDatabase database;
  late ProductRepository products;
  late ProviderContainer container;

  setUp(() async {
    database = AppDatabase.forTesting(NativeDatabase.memory());
    products = ProductRepository(database);
    container = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(database)],
    );
    addTearDown(() async {
      container.dispose();
      await database.close();
    });
    container.listen(stockAlertsProvider, (_, _) {});
  });

  Future<Product> add(String name, int quantity, {int threshold = 5}) {
    return products.createProduct(
      name: name,
      sellingPrice: 100,
      quantity: quantity,
      threshold: threshold,
    );
  }

  List<String> alertNames() {
    final alerts = container.read(stockAlertsProvider).valueOrNull ?? [];
    return alerts.map((p) => p.name).toList();
  }

  test('lists out-of-stock first, then the fewest left, A to Z on ties', () async {
    await add('Rice', 0);
    await add('Beans', 2);
    await add('Garri', 1);
    await add('Salt', 20); // healthy: not an alert
    await add('Ant', 0);
    await add('Oil', 5); // exactly at its threshold counts as low
    await _pumpUntil(() => alertNames().length == 5);

    expect(alertNames(), ['Ant', 'Rice', 'Garri', 'Beans', 'Oil']);
    expect(container.read(stockAlertCountProvider), 5);
  });

  test('includes products at zero (the existing low-stock query does not)', () async {
    await add('Rice', 0);
    await _pumpUntil(() => alertNames().isNotEmpty);

    expect(alertNames(), ['Rice']);
  });

  test('respects each product\'s own threshold', () async {
    await add('Bulk item', 40, threshold: 50); // low for ITS threshold
    await add('Small item', 4, threshold: 3); // fine for ITS threshold
    await _pumpUntil(() => alertNames().isNotEmpty);

    expect(alertNames(), ['Bulk item']);
  });

  test('archived products never raise an alert', () async {
    final old = await add('Old stock', 1);
    await add('Rice', 0);
    await _pumpUntil(() => alertNames().length == 2);

    await products.deleteProduct(old.id); // archives it

    await _pumpUntil(() => alertNames().length == 1);
    expect(alertNames(), ['Rice']);
  });

  test('restocking clears the alert, live', () async {
    final garri = await add('Garri', 1);
    await _pumpUntil(() => alertNames().isNotEmpty);

    await products.updateProduct(garri.copyWith(quantity: 50));

    await _pumpUntil(() => alertNames().isEmpty);
    expect(alertNames(), isEmpty);
    expect(container.read(stockAlertCountProvider), 0);
  });

  test('nothing to report when every product is well stocked', () async {
    await add('Salt', 20);
    await _pumpUntil(() => container.read(stockAlertsProvider).hasValue);

    expect(alertNames(), isEmpty);
  });
}