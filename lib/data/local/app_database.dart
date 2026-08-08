import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

class Products extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();

  /// Renamed from `price`. Once cost price entered the picture, a bare
  /// "price" became ambiguous — is it what the customer pays, or what it
  /// cost the business? Every read site in the app now says explicitly
  /// which one it means.
  RealColumn get sellingPrice => real()();

  /// What the business paid to acquire/produce one unit. Nullable
  /// on purpose: a product added on-the-spot mid-sale (Milestone 5)
  /// often won't have a known cost price yet, and forcing a fake value
  /// in that moment would quietly corrupt every profit report that
  /// reads it later. Null means "cost not recorded" — reports must
  /// treat that as "unknown," never as zero.
  RealColumn get costPrice => real().nullable()();

  IntColumn get quantity => integer()();
  TextColumn get category => text().withDefault(const Constant('General'))();
  IntColumn get threshold => integer()();
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();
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
  RealColumn get sellingPrice => real()(); // unit price at time of sale
  /// Nullable for backwards compatibility with pre-snapshot rows. New sales
  /// must always write the product cost that applied at checkout.
  RealColumn get costPrice => real().nullable()();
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

class StockAdjustments extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get productId => integer().references(Products, #id)();
  IntColumn get quantityDelta => integer()();
  TextColumn get reason => text()();
  DateTimeColumn get date => dateTime().withDefault(currentDateAndTime)();
}

class Debts extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get customerName => text()();
  RealColumn get amount => real()();
  TextColumn get description => text()();
  DateTimeColumn get dateCreated =>
      dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get dateDue => dateTime().nullable()();
  BoolColumn get isPaid => boolean().withDefault(const Constant(false))();
  DateTimeColumn get datePaid => dateTime().nullable()();
}

/// Every partial payment against a debt gets its own row, rather than
/// a single running "amountPaid" total on Debts. This is the option we
/// deliberately chose over the simpler alternative: it costs one extra
/// table and a SUM() query, but it means a customer's debt has an
/// actual, inspectable paper trail ("paid ₦2,000 on the 10th, ₦1,000 on
/// the 15th") instead of just a final number nobody can verify. That
/// paper trail is the entire point of an app whose SRS goal is
/// "replace paper + guesswork with data + insight."
class DebtPayments extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get debtId => integer().references(Debts, #id)();
  RealColumn get amount => real()();
  DateTimeColumn get date => dateTime().withDefault(currentDateAndTime)();
  TextColumn get note => text().nullable()();
}

/// A deliberately single-row table: there is exactly one business per
/// installed app (no multi-tenant login yet), so `id` is always `1`.
/// This lives in Drift rather than SharedPreferences — unlike the
/// onboarding-complete flag, which is pure app state, this is business
/// *data*: it's exactly the kind of record that should eventually be
/// queryable and syncable to Supabase, and starting it in Drift now
/// avoids a SharedPreferences-to-database migration later when Phase 2
/// cloud sync arrives. `businessName` mirrors what's currently in
/// SharedPreferences during the transition; Milestone 1 (onboarding
/// rebuild) is what actually retires the SharedPreferences copy.
@DataClassName('BusinessProfileData')
class BusinessProfile extends Table {
  IntColumn get id => integer()();
  TextColumn get businessName => text()();
  TextColumn get businessCategory => text().nullable()();
  TextColumn get ownerName => text().nullable()();
  TextColumn get businessType => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class Settings extends Table {
  IntColumn get id => integer()();

  BoolColumn get blurAmounts => boolean()();

  BoolColumn get darkMode => boolean()();

  TextColumn get currency => text()();

  BoolColumn get notifications => boolean()();

  BoolColumn get biometricLock => boolean()();
}

@DriftDatabase(
  tables: [
    Products,
    Sales,
    SaleItems,
    Expenses,
    StockAdjustments,
    Debts,
    DebtPayments,
    BusinessProfile,
    Settings,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  /// In-memory constructor for repository and migration tests.
  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 4;

  /// `onCreate` runs for a brand-new install — there's no prior schema
  /// to reconcile, so it just builds everything.
  ///
  /// `onUpgrade` runs on an existing install whose on-disk schema is
  /// older than [schemaVersion]. A production-grade migration would
  /// `ALTER TABLE` column-by-column to preserve existing rows. We
  /// deliberately don't do that here: this is still pre-release, so
  /// there is no real user data anywhere to lose, and hand-writing a
  /// data-preserving migration for data that doesn't exist yet is
  /// wasted effort. Dropping and recreating the tables whose *shape*
  /// changed is the pragmatic choice at this stage. Once BizLedger has
  /// real users on real devices, this method is exactly where a proper
  /// column migration would replace this block — noted here so future
  /// us doesn't forget why this looks "too simple."
  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) async {
      await m.createAll();
    },
    onUpgrade: (Migrator m, int from, int to) async {
      if (from < 2) {
        await m.deleteTable('products');

        await m.deleteTable('sales');

        await m.deleteTable('sale_items');

        await m.deleteTable('expenses');

        await m.deleteTable('debts');

        await m.createAll();
      }
      if (from >= 2 && from < 3) {
        await m.addColumn(saleItems, saleItems.costPrice);
      }
      if (from < 4) {
        await m.addColumn(products, products.isArchived);
        await m.createTable(stockAdjustments);
      }
    },
  );

  static QueryExecutor _openConnection() {
    return LazyDatabase(() async {
      final dir = await getApplicationDocumentsDirectory();
      final file = File(p.join(dir.path, 'bizledger.sqlite'));
      return NativeDatabase.createInBackground(file);
    });
  }
}
