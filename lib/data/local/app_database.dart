// lib/data/local/app_database.dart (tables section)
import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

class Products extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  RealColumn get price => real()();
  IntColumn get quantity => integer()();
  TextColumn get category => text().withDefault(const Constant('General'))();
  IntColumn get threshold => integer()();
  BoolColumn get isSynced => boolean().withDefault(const Constant(false))();
  TextColumn get supabaseId => text().nullable()();
}

class Sales extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get date => dateTime().withDefault(currentDateAndTime)();
  RealColumn get total => real()();
  TextColumn get paymentType => text()();
  TextColumn get customerName => text().nullable()();
  BoolColumn get isSynced => boolean().withDefault(const Constant(false))();
  TextColumn get supabaseId => text().nullable()();
}

/// THE key structural change in this whole migration.
///
/// In Isar, `Sale.items` was a `List<SaleItemData>` stored directly
/// *inside* the Sale document via `@embedded` — no separate table, no
/// foreign key, just a nested value list. Drift is relational: there's
/// no concept of "a list embedded in a row." Each sale item becomes its
/// own row in its own table, linked back to its parent Sale by
/// `saleId`. This is the standard relational pattern for "one sale has
/// many line items" — the same shape a `sale_items` table would take
/// in any SQL database, including eventually Neon/Postgres.
class SaleItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get saleId => integer().references(Sales, #id)();
  IntColumn get productId => integer()();
  TextColumn get productName => text()();
  IntColumn get quantity => integer()();
  RealColumn get price => real()(); // unit price at time of sale
}

class Expenses extends Table {
  IntColumn get id => integer().autoIncrement()();
  RealColumn get amount => real()();
  TextColumn get category => text()();
  TextColumn get description => text().nullable()();
  TextColumn get paymentMethod => text().nullable()();
  DateTimeColumn get date => dateTime().withDefault(currentDateAndTime)();
  BoolColumn get isSynced => boolean().withDefault(const Constant(false))();
  TextColumn get supabaseId => text().nullable()();
}

class Debts extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get customerName => text()();
  RealColumn get amount => real()();
  TextColumn get description => text()();
  DateTimeColumn get dateCreated => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get dateDue => dateTime().nullable()();
  BoolColumn get isPaid => boolean().withDefault(const Constant(false))();
  DateTimeColumn get datePaid => dateTime().nullable()();
}

@DriftDatabase(tables: [Products, Sales, SaleItems, Expenses, Debts])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;

  static QueryExecutor _openConnection() {
    return LazyDatabase(() async {
      final dir = await getApplicationDocumentsDirectory();
      final file = File(p.join(dir.path, 'bizledger.sqlite'));
      return NativeDatabase.createInBackground(file);
    });
  }
}