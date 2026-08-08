import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:bizledger/data/local/app_database.dart';

/// Creates and restores portable, versioned backups of the local ledger.
///
/// The payload is parsed and validated completely before the restore
/// transaction begins. A failed or incompatible backup therefore cannot
/// partially replace the user's current data.
class BackupService {
  static const currentBackupVersion = 1;

  final AppDatabase _db;

  BackupService(this._db);

  Future<String> exportJson() async {
    final payload = {
      'backupVersion': currentBackupVersion,
      'schemaVersion': _db.schemaVersion,
      'exportedAt': DateTime.now().toUtc().toIso8601String(),
      'tables': {
        'products': (await _db.select(_db.products).get())
            .map(_productToJson)
            .toList(),
        'sales': (await _db.select(_db.sales).get()).map(_saleToJson).toList(),
        'saleItems': (await _db.select(_db.saleItems).get())
            .map(_saleItemToJson)
            .toList(),
        'expenses': (await _db.select(_db.expenses).get())
            .map(_expenseToJson)
            .toList(),
        'stockAdjustments': (await _db.select(_db.stockAdjustments).get())
            .map(_stockAdjustmentToJson)
            .toList(),
        'debts': (await _db.select(_db.debts).get()).map(_debtToJson).toList(),
        'debtPayments': (await _db.select(_db.debtPayments).get())
            .map(_debtPaymentToJson)
            .toList(),
        'businessProfile': (await _db.select(_db.businessProfile).get())
            .map(_businessProfileToJson)
            .toList(),
        'settings': (await _db.select(_db.settings).get())
            .map(_settingsToJson)
            .toList(),
      },
    };

    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  Future<void> exportToFile(File file) async {
    await file.writeAsString(await exportJson());
  }

  Future<void> restoreFromFile(File file) async {
    await restoreJson(await file.readAsString());
  }

  Future<void> restoreJson(String json) async {
    final parsed = jsonDecode(json);
    final backup = _asMap(parsed, 'backup');

    if (_asInt(backup['backupVersion'], 'backup.backupVersion') !=
        currentBackupVersion) {
      throw const FormatException('Unsupported backup version.');
    }
    if (_asInt(backup['schemaVersion'], 'backup.schemaVersion') !=
        _db.schemaVersion) {
      throw const FormatException('Backup schema version is not supported.');
    }

    final tables = _asMap(backup['tables'], 'backup.tables');
    final products = _rows(tables['products'], 'products');
    final sales = _rows(tables['sales'], 'sales');
    final saleItems = _rows(tables['saleItems'], 'saleItems');
    final expenses = _rows(tables['expenses'], 'expenses');
    final stockAdjustments = _rows(
      tables['stockAdjustments'],
      'stockAdjustments',
    );
    final debts = _rows(tables['debts'], 'debts');
    final debtPayments = _rows(tables['debtPayments'], 'debtPayments');
    final businessProfile = _rows(tables['businessProfile'], 'businessProfile');
    final settings = _rows(tables['settings'], 'settings');

    _validateReferences(
      products: products,
      sales: sales,
      saleItems: saleItems,
      stockAdjustments: stockAdjustments,
      debts: debts,
      debtPayments: debtPayments,
    );

    await _db.transaction(() async {
      await _db.delete(_db.debtPayments).go();
      await _db.delete(_db.saleItems).go();
      await _db.delete(_db.stockAdjustments).go();
      await _db.delete(_db.debts).go();
      await _db.delete(_db.sales).go();
      await _db.delete(_db.expenses).go();
      await _db.delete(_db.products).go();
      await _db.delete(_db.businessProfile).go();
      await _db.delete(_db.settings).go();

      for (final row in products) {
        await _db.into(_db.products).insert(_productFromJson(row));
      }
      for (final row in sales) {
        await _db.into(_db.sales).insert(_saleFromJson(row));
      }
      for (final row in saleItems) {
        await _db.into(_db.saleItems).insert(_saleItemFromJson(row));
      }
      for (final row in expenses) {
        await _db.into(_db.expenses).insert(_expenseFromJson(row));
      }
      for (final row in stockAdjustments) {
        await _db
            .into(_db.stockAdjustments)
            .insert(_stockAdjustmentFromJson(row));
      }
      for (final row in debts) {
        await _db.into(_db.debts).insert(_debtFromJson(row));
      }
      for (final row in debtPayments) {
        await _db.into(_db.debtPayments).insert(_debtPaymentFromJson(row));
      }
      for (final row in businessProfile) {
        await _db
            .into(_db.businessProfile)
            .insert(_businessProfileFromJson(row));
      }
      for (final row in settings) {
        await _db.into(_db.settings).insert(_settingsFromJson(row));
      }
    });
  }

  Map<String, dynamic> _productToJson(Product row) => {
    'id': row.id,
    'name': row.name,
    'sellingPrice': row.sellingPrice,
    'costPrice': row.costPrice,
    'quantity': row.quantity,
    'category': row.category,
    'threshold': row.threshold,
    'isArchived': row.isArchived,
    'isSynced': row.isSynced,
    'supabaseId': row.supabaseId,
  };

  ProductsCompanion _productFromJson(Map<String, dynamic> row) =>
      ProductsCompanion.insert(
        id: Value(_asInt(row['id'], 'products.id')),
        name: _asString(row['name'], 'products.name'),
        sellingPrice: _asDouble(row['sellingPrice'], 'products.sellingPrice'),
        costPrice: Value(
          _asNullableDouble(row['costPrice'], 'products.costPrice'),
        ),
        quantity: _asInt(row['quantity'], 'products.quantity'),
        category: Value(_asString(row['category'], 'products.category')),
        threshold: _asInt(row['threshold'], 'products.threshold'),
        isArchived: Value(_asBool(row['isArchived'], 'products.isArchived')),
        isSynced: Value(_asBool(row['isSynced'], 'products.isSynced')),
        supabaseId: Value(
          _asNullableString(row['supabaseId'], 'products.supabaseId'),
        ),
      );

  Map<String, dynamic> _saleToJson(Sale row) => {
    'id': row.id,
    'date': row.date.toIso8601String(),
    'total': row.total,
    'paymentType': row.paymentType,
    'customerName': row.customerName,
    'isSynced': row.isSynced,
    'supabaseId': row.supabaseId,
  };

  SalesCompanion _saleFromJson(Map<String, dynamic> row) =>
      SalesCompanion.insert(
        id: Value(_asInt(row['id'], 'sales.id')),
        date: Value(_asDateTime(row['date'], 'sales.date')),
        total: _asDouble(row['total'], 'sales.total'),
        paymentType: _asString(row['paymentType'], 'sales.paymentType'),
        customerName: Value(
          _asNullableString(row['customerName'], 'sales.customerName'),
        ),
        isSynced: Value(_asBool(row['isSynced'], 'sales.isSynced')),
        supabaseId: Value(
          _asNullableString(row['supabaseId'], 'sales.supabaseId'),
        ),
      );

  Map<String, dynamic> _saleItemToJson(SaleItem row) => {
    'id': row.id,
    'saleId': row.saleId,
    'productId': row.productId,
    'productName': row.productName,
    'quantity': row.quantity,
    'sellingPrice': row.sellingPrice,
    'costPrice': row.costPrice,
  };

  SaleItemsCompanion _saleItemFromJson(Map<String, dynamic> row) =>
      SaleItemsCompanion.insert(
        id: Value(_asInt(row['id'], 'saleItems.id')),
        saleId: _asInt(row['saleId'], 'saleItems.saleId'),
        productId: _asInt(row['productId'], 'saleItems.productId'),
        productName: _asString(row['productName'], 'saleItems.productName'),
        quantity: _asInt(row['quantity'], 'saleItems.quantity'),
        sellingPrice: _asDouble(row['sellingPrice'], 'saleItems.sellingPrice'),
        costPrice: Value(
          _asNullableDouble(row['costPrice'], 'saleItems.costPrice'),
        ),
      );

  Map<String, dynamic> _expenseToJson(Expense row) => {
    'id': row.id,
    'amount': row.amount,
    'category': row.category,
    'description': row.description,
    'paymentMethod': row.paymentMethod,
    'date': row.date.toIso8601String(),
    'isSynced': row.isSynced,
    'supabaseId': row.supabaseId,
  };

  ExpensesCompanion _expenseFromJson(Map<String, dynamic> row) =>
      ExpensesCompanion.insert(
        id: Value(_asInt(row['id'], 'expenses.id')),
        amount: _asDouble(row['amount'], 'expenses.amount'),
        category: _asString(row['category'], 'expenses.category'),
        description: Value(
          _asNullableString(row['description'], 'expenses.description'),
        ),
        paymentMethod: Value(
          _asNullableString(row['paymentMethod'], 'expenses.paymentMethod'),
        ),
        date: Value(_asDateTime(row['date'], 'expenses.date')),
        isSynced: Value(_asBool(row['isSynced'], 'expenses.isSynced')),
        supabaseId: Value(
          _asNullableString(row['supabaseId'], 'expenses.supabaseId'),
        ),
      );

  Map<String, dynamic> _stockAdjustmentToJson(StockAdjustment row) => {
    'id': row.id,
    'productId': row.productId,
    'quantityDelta': row.quantityDelta,
    'reason': row.reason,
    'date': row.date.toIso8601String(),
  };

  StockAdjustmentsCompanion _stockAdjustmentFromJson(
    Map<String, dynamic> row,
  ) => StockAdjustmentsCompanion.insert(
    id: Value(_asInt(row['id'], 'stockAdjustments.id')),
    productId: _asInt(row['productId'], 'stockAdjustments.productId'),
    quantityDelta: _asInt(
      row['quantityDelta'],
      'stockAdjustments.quantityDelta',
    ),
    reason: _asString(row['reason'], 'stockAdjustments.reason'),
    date: Value(_asDateTime(row['date'], 'stockAdjustments.date')),
  );

  Map<String, dynamic> _debtToJson(Debt row) => {
    'id': row.id,
    'customerName': row.customerName,
    'amount': row.amount,
    'description': row.description,
    'dateCreated': row.dateCreated.toIso8601String(),
    'dateDue': row.dateDue?.toIso8601String(),
    'isPaid': row.isPaid,
    'datePaid': row.datePaid?.toIso8601String(),
  };

  DebtsCompanion _debtFromJson(Map<String, dynamic> row) =>
      DebtsCompanion.insert(
        id: Value(_asInt(row['id'], 'debts.id')),
        customerName: _asString(row['customerName'], 'debts.customerName'),
        amount: _asDouble(row['amount'], 'debts.amount'),
        description: _asString(row['description'], 'debts.description'),
        dateCreated: Value(
          _asDateTime(row['dateCreated'], 'debts.dateCreated'),
        ),
        dateDue: Value(_asNullableDateTime(row['dateDue'], 'debts.dateDue')),
        isPaid: Value(_asBool(row['isPaid'], 'debts.isPaid')),
        datePaid: Value(_asNullableDateTime(row['datePaid'], 'debts.datePaid')),
      );

  Map<String, dynamic> _debtPaymentToJson(DebtPayment row) => {
    'id': row.id,
    'debtId': row.debtId,
    'amount': row.amount,
    'date': row.date.toIso8601String(),
    'note': row.note,
  };

  DebtPaymentsCompanion _debtPaymentFromJson(Map<String, dynamic> row) =>
      DebtPaymentsCompanion.insert(
        id: Value(_asInt(row['id'], 'debtPayments.id')),
        debtId: _asInt(row['debtId'], 'debtPayments.debtId'),
        amount: _asDouble(row['amount'], 'debtPayments.amount'),
        date: Value(_asDateTime(row['date'], 'debtPayments.date')),
        note: Value(_asNullableString(row['note'], 'debtPayments.note')),
      );

  Map<String, dynamic> _businessProfileToJson(BusinessProfileData row) => {
    'id': row.id,
    'businessName': row.businessName,
    'businessCategory': row.businessCategory,
    'ownerName': row.ownerName,
    'businessType': row.businessType,
  };

  BusinessProfileCompanion _businessProfileFromJson(Map<String, dynamic> row) =>
      BusinessProfileCompanion.insert(
        id: Value(_asInt(row['id'], 'businessProfile.id')),
        businessName: _asString(
          row['businessName'],
          'businessProfile.businessName',
        ),
        businessCategory: Value(
          _asNullableString(
            row['businessCategory'],
            'businessProfile.businessCategory',
          ),
        ),
        ownerName: Value(
          _asNullableString(row['ownerName'], 'businessProfile.ownerName'),
        ),
        businessType: Value(
          _asNullableString(
            row['businessType'],
            'businessProfile.businessType',
          ),
        ),
      );

  Map<String, dynamic> _settingsToJson(Setting row) => {
    'id': row.id,
    'blurAmounts': row.blurAmounts,
    'darkMode': row.darkMode,
    'currency': row.currency,
    'notifications': row.notifications,
    'biometricLock': row.biometricLock,
  };

  SettingsCompanion _settingsFromJson(Map<String, dynamic> row) =>
      SettingsCompanion.insert(
        id: _asInt(row['id'], 'settings.id'),
        blurAmounts: _asBool(row['blurAmounts'], 'settings.blurAmounts'),
        darkMode: _asBool(row['darkMode'], 'settings.darkMode'),
        currency: _asString(row['currency'], 'settings.currency'),
        notifications: _asBool(row['notifications'], 'settings.notifications'),
        biometricLock: _asBool(row['biometricLock'], 'settings.biometricLock'),
      );

  void _validateReferences({
    required List<Map<String, dynamic>> products,
    required List<Map<String, dynamic>> sales,
    required List<Map<String, dynamic>> saleItems,
    required List<Map<String, dynamic>> stockAdjustments,
    required List<Map<String, dynamic>> debts,
    required List<Map<String, dynamic>> debtPayments,
  }) {
    final productIds = products
        .map((row) => _asInt(row['id'], 'products.id'))
        .toSet();
    final saleIds = sales.map((row) => _asInt(row['id'], 'sales.id')).toSet();
    final debtIds = debts.map((row) => _asInt(row['id'], 'debts.id')).toSet();

    for (final row in saleItems) {
      if (!saleIds.contains(_asInt(row['saleId'], 'saleItems.saleId')) ||
          !productIds.contains(
            _asInt(row['productId'], 'saleItems.productId'),
          )) {
        throw const FormatException(
          'Backup contains an invalid sale reference.',
        );
      }
    }
    for (final row in stockAdjustments) {
      if (!productIds.contains(
        _asInt(row['productId'], 'stockAdjustments.productId'),
      )) {
        throw const FormatException(
          'Backup contains an invalid stock reference.',
        );
      }
    }
    for (final row in debtPayments) {
      if (!debtIds.contains(_asInt(row['debtId'], 'debtPayments.debtId'))) {
        throw const FormatException(
          'Backup contains an invalid payment reference.',
        );
      }
    }
  }

  List<Map<String, dynamic>> _rows(dynamic value, String path) {
    if (value is! List) {
      throw FormatException('$path must be a list.');
    }
    return value.map((row) => _asMap(row, '$path[]')).toList();
  }

  Map<String, dynamic> _asMap(dynamic value, String path) {
    if (value is! Map) {
      throw FormatException('$path must be an object.');
    }
    return Map<String, dynamic>.from(value);
  }

  String _asString(dynamic value, String path) {
    if (value is! String) throw FormatException('$path must be text.');
    return value;
  }

  String? _asNullableString(dynamic value, String path) {
    if (value == null) return null;
    return _asString(value, path);
  }

  int _asInt(dynamic value, String path) {
    if (value is int) return value;
    throw FormatException('$path must be an integer.');
  }

  double _asDouble(dynamic value, String path) {
    if (value is num) return value.toDouble();
    throw FormatException('$path must be numeric.');
  }

  double? _asNullableDouble(dynamic value, String path) {
    if (value == null) return null;
    return _asDouble(value, path);
  }

  bool _asBool(dynamic value, String path) {
    if (value is bool) return value;
    throw FormatException('$path must be boolean.');
  }

  DateTime _asDateTime(dynamic value, String path) {
    if (value is! String) throw FormatException('$path must be an ISO date.');
    return DateTime.parse(value);
  }

  DateTime? _asNullableDateTime(dynamic value, String path) {
    if (value == null) return null;
    return _asDateTime(value, path);
  }
}
