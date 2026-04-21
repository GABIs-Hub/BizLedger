import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import '../models/product.dart';
import '../models/sale.dart';
import '../models/expense.dart';
import '../models/debt.dart';

class IsarService {
  final Isar isar;

  IsarService(this.isar);

  static Future<IsarService> initialize() async {
    final dir = await getApplicationDocumentsDirectory();
    final isar = await Isar.open(
      [
        ProductSchema,
        SaleSchema,
        ExpenseSchema,
        DebtSchema,
      ],
      directory: dir.path,
      inspector: true,
    );
    return IsarService(isar);
  }

  Future<void> close() async {
    await isar.close();
  }
}