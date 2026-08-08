import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bizledger/data/local/app_database.dart';

void main() {
  test(
    'migrates schema v1 to v4 without losing product or sale data',
    () async {
      final database = _legacyDatabase(1);
      addTearDown(database.close);

      final product = await database.select(database.products).getSingle();
      final saleItem = await database.select(database.saleItems).getSingle();

      expect(product.name, 'Bread');
      expect(product.sellingPrice, 700);
      expect(product.costPrice, isNull);
      expect(product.isArchived, isFalse);
      expect(saleItem.sellingPrice, 700);
      expect(saleItem.costPrice, isNull);
      expect(await database.select(database.stockAdjustments).get(), isEmpty);
    },
  );

  test('migrates schema v2 to v4 and preserves the business profile', () async {
    final database = _legacyDatabase(2);
    addTearDown(database.close);

    final profile = await database.select(database.businessProfile).getSingle();

    expect(profile.businessName, 'Corner Shop');
    expect(profile.businessType, 'Retail');
    expect(await database.select(database.settings).get(), isEmpty);
    expect(await database.select(database.stockAdjustments).get(), isEmpty);
  });

  test(
    'migrates schema v3 to v4 and adds inventory archiving safely',
    () async {
      final database = _legacyDatabase(3);
      addTearDown(database.close);

      final product = await database.select(database.products).getSingle();

      expect(product.name, 'Rice');
      expect(product.isArchived, isFalse);
      expect(await database.select(database.stockAdjustments).get(), isEmpty);
    },
  );
}

AppDatabase _legacyDatabase(int version) {
  return AppDatabase.forTesting(
    NativeDatabase.memory(
      setup: (db) {
        db.execute('PRAGMA user_version = $version');

        if (version == 1) {
          _createV1Schema(db);
        } else if (version == 2) {
          _createV2Schema(db);
        } else {
          _createV3Schema(db);
        }
      },
    ),
  );
}

void _createV1Schema(dynamic db) {
  db.execute('''
    CREATE TABLE products (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      price REAL NOT NULL,
      quantity INTEGER NOT NULL,
      category TEXT NOT NULL DEFAULT 'General',
      threshold INTEGER NOT NULL,
      is_synced INTEGER NOT NULL DEFAULT 0,
      supabase_id TEXT
    )
  ''');
  db.execute('''
    CREATE TABLE sales (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      date INTEGER NOT NULL,
      total REAL NOT NULL,
      payment_type TEXT NOT NULL,
      customer_name TEXT,
      is_synced INTEGER NOT NULL DEFAULT 0,
      supabase_id TEXT
    )
  ''');
  db.execute('''
    CREATE TABLE sale_items (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      sale_id INTEGER NOT NULL,
      product_id INTEGER NOT NULL,
      product_name TEXT NOT NULL,
      quantity INTEGER NOT NULL,
      price REAL NOT NULL
    )
  ''');
  db.execute('''
    CREATE TABLE expenses (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      amount REAL NOT NULL,
      category TEXT NOT NULL,
      description TEXT,
      payment_method TEXT,
      date INTEGER NOT NULL,
      is_synced INTEGER NOT NULL DEFAULT 0,
      supabase_id TEXT
    )
  ''');
  db.execute('''
    CREATE TABLE debts (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      customer_name TEXT NOT NULL,
      amount REAL NOT NULL,
      description TEXT NOT NULL,
      date_created INTEGER NOT NULL,
      date_due INTEGER,
      is_paid INTEGER NOT NULL DEFAULT 0,
      date_paid INTEGER
    )
  ''');
  db.execute(
    "INSERT INTO products (name, price, quantity, threshold) VALUES ('Bread', 700, 10, 2)",
  );
  db.execute(
    "INSERT INTO sales (date, total, payment_type) VALUES (0, 1400, 'cash')",
  );
  db.execute(
    "INSERT INTO sale_items (sale_id, product_id, product_name, quantity, price) VALUES (1, 1, 'Bread', 2, 700)",
  );
}

void _createV2Schema(dynamic db) {
  _createV1Schema(db);
  db.execute('ALTER TABLE products RENAME COLUMN price TO selling_price');
  db.execute('ALTER TABLE products ADD COLUMN cost_price REAL');
  db.execute('''
    CREATE TABLE debt_payments (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      debt_id INTEGER NOT NULL,
      amount REAL NOT NULL,
      date INTEGER NOT NULL,
      note TEXT
    )
  ''');
  db.execute('''
    CREATE TABLE business_profile (
      id INTEGER PRIMARY KEY,
      business_name TEXT NOT NULL,
      business_category TEXT,
      owner_name TEXT,
      business_field TEXT
    )
  ''');
  db.execute(
    "INSERT INTO business_profile (id, business_name, business_field) VALUES (1, 'Corner Shop', 'Retail')",
  );
}

void _createV3Schema(dynamic db) {
  _createV2Schema(db);
  db.execute('ALTER TABLE sale_items RENAME COLUMN price TO selling_price');
  db.execute('ALTER TABLE sale_items ADD COLUMN cost_price REAL');
  db.execute(
    'ALTER TABLE business_profile RENAME COLUMN business_field TO business_type',
  );
  db.execute('''
    CREATE TABLE settings (
      id INTEGER PRIMARY KEY,
      blur_amounts INTEGER NOT NULL,
      dark_mode INTEGER NOT NULL,
      currency TEXT NOT NULL,
      notifications INTEGER NOT NULL,
      biometric_lock INTEGER NOT NULL
    )
  ''');
  db.execute("UPDATE products SET name = 'Rice'");
}
