import 'package:isar/isar.dart';
import 'package:bizledger/data/models/sale.dart';
import 'package:bizledger/data/models/product.dart';
import 'package:bizledger/data/local/isar_service.dart';

class SaleRepository {
   Isar? _isar;

   Future<Isar> _db() async {
     _isar ??= await IsarService.getIsar();
     return _isar!;
  }

  // Create a new sale and reduce product stock
  Future<Sale> createSale(Sale sale) async {
     final isar = await _db();
    await  isar.writeTxn(() async {
      // Save the sale
      await  isar.sales.put(sale);

      
      // Reduce stock for each item
      for (final item in sale.items) {
        final product = await  isar.products.get(item.productId);
        if (product != null) {
          product.reduceStock(item.quantity);
          await  isar.products.put(product);
        }
      }
    });
    return sale;
  }

  // Get all sales
  Future<List<Sale>> getAllSales() async {
     final isar = await _db();
    return await  isar.sales.where().sortByDateDesc().findAll();
  }

  // Get sale by ID
  Future<Sale?> getSaleById(Id id) async {
     final isar = await _db();
    return await  isar.sales.get(id);
  }

  // Get sales by date range
  Future<List<Sale>> getSalesByDateRange(DateTime start, DateTime end) async {
     final isar = await _db();
    return await  isar.sales
        .filter()
        .dateBetween(start, end)
        .sortByDateDesc()
        .findAll();
  }

  // Get today's sales
  Future<List<Sale>> getTodaysSales() async {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = DateTime(now.year, now.month, now.day, 23, 59, 59);
    return await getSalesByDateRange(startOfDay, endOfDay);
  }

  // Get sales by payment type
  Future<List<Sale>> getSalesByPaymentType(String paymentType) async {
    final isar = await _db();
     return await isar.sales
        .filter()
        .paymentTypeEqualTo(paymentType)
        .sortByDateDesc()
        .findAll();
  }

  // Get credit sales (debts)
  Future<List<Sale>> getCreditSales() async {
    return await getSalesByPaymentType('credit');
  }

  // Calculate total sales for a date range
  Future<double> getTotalSalesAmount(DateTime start, DateTime end) async {
    final sales = await getSalesByDateRange(start, end);
    double total = 0.0;
    for (final sale in sales) {
      total += sale.total;
    }
    return total;
  }

// Calculate today's total
  Future<double> getTodaysTotal() async {
    final sales = await getTodaysSales();
    double total = 0.0;
    for (final sale in sales) {
      total += sale.total;
    }
    return total;
  }

  // Watch all sales (real-time)
  Stream<List<Sale>> watchAllSales() {
    return Stream.fromFuture(_db()).asyncExpand((isar) {
      return isar.sales.where().sortByDateDesc().watch(fireImmediately: true);
    });
  }

  // Watch today's sales
  Stream<List<Sale>> watchTodaysSales() async* {
    await for (final _ in Stream.periodic(const Duration(seconds: 1))) {
      yield await getTodaysSales();
    }
    Stream<List<Sale>> watchTodaysSales() {
      return watchAllSales().map((sales) {
        final now = DateTime.now();
        final startOfDay = DateTime(now.year, now.month, now.day);
        final endOfDay = DateTime(now.year, now.month, now.day, 23, 59, 59);
        return sales
            .where((sale) =>
        !sale.date.isBefore(startOfDay) && !sale.date.isAfter(endOfDay))
            .toList();
      });
  }

  // Delete sale (careful - doesn't restore stock!)
  Future<bool> deleteSale(Id id) async {
    final isar = await _db();
    return await isar.writeTxn(() async {
      return await isar.sales.delete(id);
    });
  }
}
}