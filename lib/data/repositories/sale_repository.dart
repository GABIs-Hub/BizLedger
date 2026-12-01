// lib/data/repositories/sale_repository.dart
import 'package:drift/drift.dart';
import 'package:bizledger/data/local/app_database.dart';
import 'package:bizledger/data/repositories/debt_repository.dart';
import 'package:bizledger/data/repositories/debt_payment_repository.dart';
import 'package:bizledger/features/sales/providers/sale_providers.dart'; // for CartItem
import 'package:bizledger/core/utils/date_range.dart';

class SaleRepository {
  final AppDatabase _db;
  final DebtRepository _debtRepository;
  final DebtPaymentRepository _debtPaymentRepository;

  SaleRepository(this._db, this._debtRepository, this._debtPaymentRepository);

  Stream<List<Sale>> watchAllSales() {
    final query = _db.select(_db.sales)
      ..orderBy([
        (s) => OrderingTerm(expression: s.date, mode: OrderingMode.desc),
      ]);
    return query.watch();
  }

  Stream<List<Sale>> watchTodaysSales() {
    final (startOfDay, endOfDay) = DateRangeUtils.today();
    return (_db.select(_db.sales)
          ..where(
            (s) =>
                s.date.isBiggerOrEqualValue(startOfDay) &
                s.date.isSmallerThanValue(endOfDay),
          )
          ..orderBy([
            (s) => OrderingTerm(expression: s.date, mode: OrderingMode.desc),
          ]))
        .watch();
  }

  Future<double> getTodayTotal() async {
    final (startOfDay, endOfDay) = DateRangeUtils.today();
    final todays =
        await (_db.select(_db.sales)..where(
              (s) =>
                  s.date.isBiggerOrEqualValue(startOfDay) &
                  s.date.isSmallerThanValue(endOfDay),
            ))
            .get();
    return todays.fold<double>(0.0, (sum, e) => sum + e.total);
  }

  Stream<List<SaleItem>> watchItemsForSale(int saleId) {
    return (_db.select(
      _db.saleItems,
    )..where((i) => i.saleId.equals(saleId))).watch();
  }

  /// Creates a sale, its line items, reduces stock — and, if the sale
  /// is on credit, also creates the corresponding Debt (plus a
  /// DebtPayment if part of it was paid up front). All of it happens
  /// inside ONE transaction.
  ///
  /// Why one transaction across repositories that "belong" to
  /// different tables: a credit sale that succeeds while its debt
  /// record fails to save is strictly worse than the sale never
  /// happening — it means goods left the shop with no trace of who
  /// owes for them. Wrapping everything atomically means either the
  /// full credit transaction (sale + stock + debt + any part payment)
  /// commits together, or none of it does; Drift automatically rolls
  /// back every write in this callback if anything inside it throws.
  Future<Sale> createSale({
    required List<CartItem> items,
    required String paymentType,
    String? customerName,
    double? partPaymentAmount,
  }) async {
    if (items.isEmpty) {
      throw Exception('Cannot create sale with no items');
    }
    if (paymentType == 'credit' &&
        (customerName == null || customerName.trim().isEmpty)) {
      throw Exception('Customer name is required for credit sales');
    }

    final total = items.fold(0.0, (sum, item) => sum + item.subtotal);
    if (items.any((item) => item.quantity <= 0)) {
      throw ArgumentError('Sale quantities must be greater than zero.');
    }
    if (partPaymentAmount != null &&
        (partPaymentAmount <= 0 || partPaymentAmount > total)) {
      throw ArgumentError(
        'Part payment must be greater than zero and no more than the sale total.',
      );
    }

    return _db.transaction(() async {
      final saleId = await _db
          .into(_db.sales)
          .insert(
            SalesCompanion.insert(
              total: total,
              paymentType: paymentType,
              customerName: Value(customerName),
            ),
          );

      for (final item in items) {
        await _db
            .into(_db.saleItems)
            .insert(
              SaleItemsCompanion.insert(
                saleId: saleId,
                productId: item.product.id,
                productName: item.product.name,
                quantity: item.quantity,
                sellingPrice: item.product.sellingPrice,
                costPrice: Value(item.product.costPrice),
              ),
            );

        final updated =
            await (_db.update(_db.products)..where(
                  (p) =>
                      p.id.equals(item.product.id) &
                      p.quantity.isBiggerOrEqualValue(item.quantity),
                ))
                .write(
                  ProductsCompanion.custom(
                    quantity: _db.products.quantity - Variable(item.quantity),
                  ),
                );
        if (updated != 1) {
          throw StateError('Insufficient stock for ${item.product.name}.');
        }
        await _db.into(_db.stockAdjustments).insert(
              StockAdjustmentsCompanion.insert(
                productId: item.product.id,
                quantityDelta: -item.quantity,
                reason: 'Sale #$saleId',
              ),
            );
      }

      if (paymentType == 'credit') {
        // A credit sale IS a debt, by definition — the customer walked
        // away with goods before paying in full. We create it here,
        // automatically, rather than relying on the cashier to
        // separately remember to open the Debts screen afterward.
        final debt = await _debtRepository.addDebt(
          customerName: customerName!,
          amount: total,
          description: _buildCreditSaleDescription(items),
        );

        // A payment made at the point of sale is just a normal
        // DebtPayment against the debt we just created. Reusing
        // DebtPaymentRepository.recordPayment() here — rather than
        // hand-rolling "insert payment, check if fully covered, maybe
        // flip isPaid" again — means that rule lives in exactly one
        // place in the codebase.
        if (partPaymentAmount != null && partPaymentAmount > 0) {
          await _debtPaymentRepository.recordPayment(
            debtId: debt.id,
            amount: partPaymentAmount,
            note: 'Paid at time of sale',
          );
        }
      }

      return (_db.select(
        _db.sales,
      )..where((s) => s.id.equals(saleId))).getSingle();
    });
  }

  String _buildCreditSaleDescription(List<CartItem> items) {
    final summary = items
        .map((i) => '${i.product.name} x${i.quantity}')
        .join(', ');
    return 'Credit sale: $summary';
  }

  Future<void> deleteSale(int id) async {
    await _db.transaction(() async {
      final sale = await (_db.select(
        _db.sales,
      )..where((s) => s.id.equals(id))).getSingle();
      if (sale.paymentType == 'credit') {
        throw StateError(
          'Credit sales cannot be deleted until debt reversal is supported.',
        );
      }

      final items = await (_db.select(
        _db.saleItems,
      )..where((i) => i.saleId.equals(id))).get();
      for (final item in items) {
        final restored =
            await (_db.update(
              _db.products,
            )..where((p) => p.id.equals(item.productId))).write(
              ProductsCompanion.custom(
                quantity: _db.products.quantity + Variable(item.quantity),
              ),
            );
        if (restored != 1) {
          throw StateError(
            'Cannot restore stock for deleted product ${item.productName}.',
          );
        }
        await _db.into(_db.stockAdjustments).insert(
              StockAdjustmentsCompanion.insert(
                productId: item.productId,
                quantityDelta: item.quantity,
                reason: 'Sale #$id reversed',
              ),
            );
      }

      await (_db.delete(_db.saleItems)..where((i) => i.saleId.equals(id))).go();
      await (_db.delete(_db.sales)..where((s) => s.id.equals(id))).go();
    });
  }
}
