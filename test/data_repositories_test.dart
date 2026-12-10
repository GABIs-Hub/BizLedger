import 'package:drift/native.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:bizledger/data/local/app_database.dart';
import 'package:bizledger/data/backup/backup_service.dart';
import 'package:bizledger/data/repositories/debt_payment_repository.dart';
import 'package:bizledger/data/repositories/debt_repository.dart';
import 'package:bizledger/data/repositories/product_repository.dart';
import 'package:bizledger/data/repositories/report_repository.dart';
import 'package:bizledger/data/repositories/sale_repository.dart';
import 'package:bizledger/features/sales/providers/sale_providers.dart';

void main() {
  late AppDatabase database;
  late ProductRepository products;
  late DebtRepository debts;
  late DebtPaymentRepository payments;
  late SaleRepository sales;

  setUp(() {
    database = AppDatabase.forTesting(NativeDatabase.memory());
    products = ProductRepository(database);
    debts = DebtRepository(database);
    payments = DebtPaymentRepository(database);
    sales = SaleRepository(database, debts, payments);
  });

  tearDown(() async {
    await database.close();
  });

  test(
    'sale snapshots cost and selling price and reduces stock atomically',
    () async {
      final product = await products.createProduct(
        name: 'Bread',
        sellingPrice: 700,
        costPrice: 500,
        quantity: 20,
        threshold: 5,
      );

      final sale = await sales.createSale(
        items: [CartItem(product: product, quantity: 3)],
        paymentType: 'cash',
      );

      final savedProduct = await (database.select(
        database.products,
      )..where((p) => p.id.equals(product.id))).getSingle();
      final item = await (database.select(
        database.saleItems,
      )..where((i) => i.saleId.equals(sale.id))).getSingle();

      expect(savedProduct.quantity, 17);
      expect(item.sellingPrice, 700);
      expect(item.costPrice, 500);
    },
  );

  test('sale fails and rolls back when stock is insufficient', () async {
    final product = await products.createProduct(
      name: 'Milk',
      sellingPrice: 800,
      costPrice: 600,
      quantity: 2,
      threshold: 1,
    );

    expect(
      () => sales.createSale(
        items: [CartItem(product: product, quantity: 3)],
        paymentType: 'cash',
      ),
      throwsA(isA<StateError>()),
    );

    expect(await database.select(database.sales).get(), isEmpty);
    expect(await database.select(database.saleItems).get(), isEmpty);
    final savedProduct = await (database.select(
      database.products,
    )..where((p) => p.id.equals(product.id))).getSingle();
    expect(savedProduct.quantity, 2);
  });

  test(
    'product names are unique regardless of capitalization and whitespace',
    () async {
      await products.createProduct(
        name: '  Bread ',
        sellingPrice: 700,
        costPrice: 500,
        quantity: 10,
        threshold: 2,
      );

      expect(
        () => products.createProduct(
          name: 'BREAD',
          sellingPrice: 750,
          costPrice: 500,
          quantity: 10,
          threshold: 2,
        ),
        throwsA(isA<Exception>()),
      );
    },
  );

  test(
    'updating product details preserves quantity and rejects duplicate names',
    () async {
      final bread = await products.createProduct(
        name: 'Bread',
        sellingPrice: 700,
        costPrice: 500,
        quantity: 20,
        threshold: 5,
      );
      final milk = await products.createProduct(
        name: 'Milk',
        sellingPrice: 800,
        costPrice: 600,
        quantity: 12,
        threshold: 3,
      );

      await products.updateProduct(
        bread.copyWith(
          name: 'Whole Wheat Bread',
          sellingPrice: 850,
          costPrice: const Value<double?>(550),
          threshold: 6,
          category: 'Bakery',
        ),
      );

      final updated = await (database.select(
        database.products,
      )..where((p) => p.id.equals(bread.id))).getSingle();
      expect(updated.name, 'Whole Wheat Bread');
      expect(updated.sellingPrice, 850);
      expect(updated.costPrice, 550);
      expect(updated.threshold, 6);
      expect(updated.category, 'Bakery');
      expect(updated.quantity, 20);

      expect(
        () =>
            products.updateProduct(milk.copyWith(name: ' whole wheat bread ')),
        throwsA(isA<Exception>()),
      );
    },
  );

  test('partial debt payments report the remaining balance', () async {
    final debt = await debts.addDebt(
      customerName: 'Ada',
      amount: 25000,
      description: 'Credit sale',
    );

    await payments.recordPayment(debtId: debt.id, amount: 10000);

    expect(await debts.getTotalUnpaidAmount(), 15000);
    expect(
      () => payments.recordPayment(debtId: debt.id, amount: 16000),
      throwsA(isA<ArgumentError>()),
    );
  });

  test('product editing preserves an unknown cost price', () async {
    final product = await products.createProduct(
      name: 'Notebook',
      sellingPrice: 1200,
      quantity: 8,
      threshold: 2,
    );

    await products.updateProduct(product.copyWith(sellingPrice: 1300));

    final updated = await (database.select(
      database.products,
    )..where((p) => p.id.equals(product.id))).getSingle();
    expect(updated.sellingPrice, 1300);
    expect(updated.costPrice, isNull);
  });

  test(
    'deleting a debt payment reopens the debt and restores its balance',
    () async {
      final debt = await debts.addDebt(
        customerName: 'Ada',
        amount: 25000,
        description: 'Credit sale',
      );

      await payments.recordPayment(debtId: debt.id, amount: 25000);
      expect(await debts.getTotalUnpaidAmount(), 0);
      final paidDebt = await (database.select(
        database.debts,
      )..where((d) => d.id.equals(debt.id))).getSingle();
      expect(paidDebt.isPaid, isTrue);

      final payment = await (database.select(
        database.debtPayments,
      )..where((p) => p.debtId.equals(debt.id))).getSingle();
      await payments.deletePayment(payment.id);

      expect(await debts.getTotalUnpaidAmount(), 25000);
      final savedDebt = await (database.select(
        database.debts,
      )..where((d) => d.id.equals(debt.id))).getSingle();
      expect(savedDebt.isPaid, isFalse);
    },
  );

  test('gross profit uses the sale-time cost snapshot', () async {
    final product = await products.createProduct(
      name: 'Rice',
      sellingPrice: 700,
      costPrice: 500,
      quantity: 20,
      threshold: 5,
    );
    final sale = await sales.createSale(
      items: [CartItem(product: product, quantity: 2)],
      paymentType: 'cash',
    );

    await products.updateProduct(
      product.copyWith(costPrice: const Value<double?>(650)),
    );

    final report = ReportRepository(database);
    final profit = await report
        .watchGrossProfit(
          sale.date.subtract(const Duration(minutes: 1)),
          sale.date.add(const Duration(minutes: 1)),
        )
        .first;

    expect(profit, 400);
  });

  test('top-selling products report returns only the top three', () async {
    final productsWithSales = <Product>[];
    for (final entry in [
      ('Top One', 4),
      ('Top Two', 3),
      ('Top Three', 2),
      ('Outside Top Three', 1),
    ]) {
      productsWithSales.add(
        await products.createProduct(
          name: entry.$1,
          sellingPrice: 1000,
          costPrice: 700,
          quantity: 10,
          threshold: 1,
        ),
      );
      await sales.createSale(
        items: [CartItem(product: productsWithSales.last, quantity: entry.$2)],
        paymentType: 'cash',
      );
    }

    final report = ReportRepository(database);
    final results = await report
        .watchTopSellingProducts(
          DateTime.now().subtract(const Duration(minutes: 1)),
          DateTime.now().add(const Duration(minutes: 1)),
        )
        .first;

    expect(results, hasLength(3));
    expect(results.map((product) => product.productName), [
      'Top One',
      'Top Two',
      'Top Three',
    ]);
  });

  test(
    'cart identifies sales below cost and reports the expected loss',
    () async {
      final product = await products.createProduct(
        name: 'Sugar',
        sellingPrice: 400,
        costPrice: 500,
        quantity: 10,
        threshold: 2,
      );

      final item = CartItem(product: product, quantity: 3);

      expect(item.isBelowCost, isTrue);
      expect(item.grossProfit, -300);
    },
  );

  test('cart supports direct quantity updates and removes at zero', () async {
    final product = await products.createProduct(
      name: 'Pasta',
      sellingPrice: 1200,
      costPrice: 900,
      quantity: 10,
      threshold: 2,
    );
    final cart = CartNotifier();

    cart.addProduct(product);
    cart.updateQuantity(product, 6);
    expect(cart.state.single.quantity, 6);
    expect(cart.total, 7200);

    cart.updateQuantity(product, 0);
    expect(cart.state, isEmpty);

    cart.addProduct(product);
    cart.updateQuantity(product, -1);
    expect(cart.state, isEmpty);
    cart.dispose();
  });

  test(
    'sales allow exact available stock but reject over-stock quantities',
    () async {
      final product = await products.createProduct(
        name: 'Yoghurt',
        sellingPrice: 900,
        costPrice: 600,
        quantity: 3,
        threshold: 1,
      );

      await sales.createSale(
        items: [CartItem(product: product, quantity: 3)],
        paymentType: 'cash',
      );

      final depleted = await (database.select(
        database.products,
      )..where((p) => p.id.equals(product.id))).getSingle();
      expect(depleted.quantity, 0);

      await products.addStock(product.id, 1);
      final current = await (database.select(
        database.products,
      )..where((p) => p.id.equals(product.id))).getSingle();

      expect(
        () => sales.createSale(
          items: [CartItem(product: current, quantity: 2)],
          paymentType: 'cash',
        ),
        throwsA(isA<StateError>()),
      );
    },
  );

  test(
    'sales sorting orders by date and amount without mutating the source',
    () async {
      await database
          .into(database.sales)
          .insert(
            SalesCompanion.insert(
              date: Value(DateTime(2026, 1, 1)),
              total: 500,
              paymentType: 'cash',
            ),
          );
      await database
          .into(database.sales)
          .insert(
            SalesCompanion.insert(
              date: Value(DateTime(2026, 1, 3)),
              total: 100,
              paymentType: 'cash',
            ),
          );
      await database
          .into(database.sales)
          .insert(
            SalesCompanion.insert(
              date: Value(DateTime(2026, 1, 2)),
              total: 900,
              paymentType: 'cash',
            ),
          );

      final source = await database.select(database.sales).get();
      final originalOrder = source.map((sale) => sale.total).toList();
      final newest = sortSales(source, SalesSort.newest);
      final highest = sortSales(source, SalesSort.highestAmount);

      expect(newest.map((sale) => sale.total), [100, 900, 500]);
      expect(highest.map((sale) => sale.total), [900, 500, 100]);
      expect(source.map((sale) => sale.total), originalOrder);
    },
  );

  test(
    'deleting a cash sale restores stock before removing its records',
    () async {
      final product = await products.createProduct(
        name: 'Beans',
        sellingPrice: 1000,
        costPrice: 800,
        quantity: 10,
        threshold: 2,
      );
      final sale = await sales.createSale(
        items: [CartItem(product: product, quantity: 4)],
        paymentType: 'cash',
      );

      await sales.deleteSale(sale.id);

      final savedProduct = await (database.select(
        database.products,
      )..where((p) => p.id.equals(product.id))).getSingle();
      expect(savedProduct.quantity, 10);
      expect(await database.select(database.sales).get(), isEmpty);
      expect(await database.select(database.saleItems).get(), isEmpty);
    },
  );

  test('sales sorting breaks equal-amount ties by sale id', () async {
    final firstId = await database
        .into(database.sales)
        .insert(
          SalesCompanion.insert(
            date: Value(DateTime(2026, 2, 1)),
            total: 1000,
            paymentType: 'cash',
          ),
        );
    final secondId = await database
        .into(database.sales)
        .insert(
          SalesCompanion.insert(
            date: Value(DateTime(2026, 2, 1)),
            total: 1000,
            paymentType: 'cash',
          ),
        );
    final source = await database.select(database.sales).get();

    final highest = sortSales(source, SalesSort.highestAmount);
    final lowest = sortSales(source, SalesSort.lowestAmount);

    expect(highest.map((sale) => sale.id), [secondId, firstId]);
    expect(lowest.map((sale) => sale.id), [firstId, secondId]);
  });

  test(
    'credit sales cannot be deleted without debt reversal support',
    () async {
      final product = await products.createProduct(
        name: 'Soap',
        sellingPrice: 1000,
        costPrice: 800,
        quantity: 10,
        threshold: 2,
      );
      final sale = await sales.createSale(
        items: [CartItem(product: product, quantity: 1)],
        paymentType: 'credit',
        customerName: 'Ada',
      );

      expect(() => sales.deleteSale(sale.id), throwsA(isA<StateError>()));
      expect(await database.select(database.sales).get(), hasLength(1));
      expect(await debts.getTotalUnpaidAmount(), 1000);
    },
  );

  test('archiving a product hides it without deleting its record', () async {
    final product = await products.createProduct(
      name: 'Tea',
      sellingPrice: 500,
      costPrice: 300,
      quantity: 10,
      threshold: 2,
    );

    await products.deleteProduct(product.id);

    expect(await products.watchAllProducts().first, isEmpty);
    final archived = await (database.select(
      database.products,
    )..where((p) => p.id.equals(product.id))).getSingle();
    expect(archived.isArchived, isTrue);
  });

  test('archived products cannot receive stock adjustments', () async {
    final product = await products.createProduct(
      name: 'Archived Juice',
      sellingPrice: 700,
      costPrice: 400,
      quantity: 5,
      threshold: 1,
    );

    await products.deleteProduct(product.id);

    expect(() => products.addStock(product.id, 1), throwsA(isA<StateError>()));
    expect(
      () => products.reduceStock(product.id, 1),
      throwsA(isA<StateError>()),
    );
  });

  test('backup export and restore round-trip ledger data', () async {
    final product = await products.createProduct(
      name: 'Backup Bread',
      sellingPrice: 700,
      costPrice: 500,
      quantity: 10,
      threshold: 2,
    );

    final sale = await sales.createSale(
      items: [CartItem(product: product, quantity: 2)],
      paymentType: 'cash',
    );

    await products.addStock(
      product.id,
      3,
      reason: 'Physical count correction',
    );

    final backupService = BackupService(database);
    final backup = await backupService.exportJson();

    await sales.deleteSale(sale.id);
    await products.deleteProduct(product.id);

    expect(await database.select(database.sales).get(), isEmpty);

    await backupService.restoreJson(backup);

    final restoredProduct = await (database.select(
      database.products,
    )..where((p) => p.id.equals(product.id))).getSingle();

    final restoredSale = await (database.select(
      database.sales,
    )..where((s) => s.id.equals(sale.id))).getSingle();

    final adjustments = await (database.select(
      database.stockAdjustments,
    )..where((a) => a.productId.equals(product.id))).get();

    expect(restoredProduct.isArchived, isFalse);

    // 10 (original) - 2 (sold) + 3 (added) = 11
    expect(restoredProduct.quantity, 11);

    expect(restoredSale.total, 1400);

    // The manual stock adjustment must be restored.
    expect(adjustments, hasLength(1));

    expect(
      adjustments.map((a) => a.quantityDelta).toList(),
      containsAll([3]),
    );

    expect(
      adjustments.map((a) => a.reason).toList(),
      containsAll(['Physical count correction']),
    );
  });

  test('invalid backup is rejected before changing current data', () async {
    final product = await products.createProduct(
      name: 'Protected Product',
      sellingPrice: 1000,
      quantity: 4,
      threshold: 1,
    );
    final backupService = BackupService(database);
    final backup = await backupService.exportJson();
    final invalidBackup = backup.replaceFirst(
      '"schemaVersion": 4',
      '"schemaVersion": 999',
    );

    expect(
      () => backupService.restoreJson(invalidBackup),
      throwsA(isA<FormatException>()),
    );

    final current = await (database.select(
      database.products,
    )..where((p) => p.id.equals(product.id))).getSingle();
    expect(current.name, 'Protected Product');
  });

  test(
    'restoring an archived product returns it to active inventory unchanged',
    () async {
      final product = await products.createProduct(
        name: 'Oil',
        sellingPrice: 1800,
        costPrice: 1400,
        quantity: 7,
        threshold: 2,
      );

      await products.deleteProduct(product.id);
      expect(await products.watchArchivedProducts().first, hasLength(1));

      await products.restoreProduct(product.id);

      final restored = await (database.select(
        database.products,
      )..where((p) => p.id.equals(product.id))).getSingle();
      expect(restored.isArchived, isFalse);
      expect(restored.quantity, 7);
      expect(restored.sellingPrice, 1800);
      expect(restored.costPrice, 1400);
      expect(await products.watchArchivedProducts().first, isEmpty);
      expect(await products.watchAllProducts().first, hasLength(1));
    },
  );

  test('manual stock changes record a signed adjustment and reason', () async {
    final product = await products.createProduct(
      name: 'Flour',
      sellingPrice: 1000,
      costPrice: 700,
      quantity: 10,
      threshold: 2,
    );

    await products.addStock(product.id, 5, reason: 'Physical count correction');
    await products.reduceStock(product.id, 2, reason: 'Damaged');

    final adjustments = await products.watchStockAdjustments(product.id).first;
    expect(adjustments, hasLength(2));
    expect(adjustments[0].quantityDelta, -2);
    expect(adjustments[0].reason, 'Damaged');
    expect(adjustments[1].quantityDelta, 5);
    expect(adjustments[1].reason, 'Physical count correction');
  });

  test(
    'stock adjustment history is scoped to the product and newest first',
    () async {
      final flour = await products.createProduct(
        name: 'Flour',
        sellingPrice: 1000,
        costPrice: 700,
        quantity: 10,
        threshold: 2,
      );
      final rice = await products.createProduct(
        name: 'Rice',
        sellingPrice: 1500,
        costPrice: 1100,
        quantity: 10,
        threshold: 2,
      );

      await products.addStock(flour.id, 5, reason: 'Other');
      await products.addStock(rice.id, 3, reason: 'Other');
      await products.reduceStock(flour.id, 2, reason: 'Damaged');

      final flourAdjustments = await products
          .watchStockAdjustments(flour.id)
          .first;
      final riceAdjustments = await products
          .watchStockAdjustments(rice.id)
          .first;

      expect(flourAdjustments, hasLength(2));
      expect(flourAdjustments[0].quantityDelta, -2);
      expect(flourAdjustments[1].quantityDelta, 5);
      expect(riceAdjustments, hasLength(1));
      expect(riceAdjustments.single.quantityDelta, 3);
    },
  );
}
