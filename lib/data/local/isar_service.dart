import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import '../models/product.dart';
import '../models/sale.dart';

class IsarService {
  static Isar? _isar;

  // Get Isar instance (singleton pattern)
  static Future<Isar> getIsar() async {
    if (_isar != null && _isar!.isOpen) {
      return _isar!;
    }

    final dir = await getApplicationDocumentsDirectory();

    _isar = await Isar.open(
      [
        ProductSchema,
      SaleSchema,
      ], // Add more schemas here as we create them
      directory: dir.path,
      inspector: true, // Enables Isar Inspector for debugging
    );

    return _isar!;
  }

  // Close Isar (call this when app closes)
  static Future<void> close() async {
    await _isar?.close();
    _isar = null;
  }
}