// lib/data/repositories/business_profile_repository.dart
import 'package:drift/drift.dart';
import 'package:bizledger/data/local/app_database.dart';

/// The row id BusinessProfile always uses. There is exactly one
/// business per install, so rather than looking up "the" row by some
/// query, every read/write targets this fixed id directly.
const int kBusinessProfileId = 1;

class BusinessProfileRepository {
  final AppDatabase _db;
  BusinessProfileRepository(this._db);

  /// Null until onboarding has actually written a profile — screens
  /// that watch this must handle the "not onboarded yet" case rather
  /// than assuming a row always exists.
  Stream<BusinessProfileData?> watchProfile() {
    final query = _db.select(_db.businessProfile)
      ..where((p) => p.id.equals(kBusinessProfileId));
    return query.watchSingleOrNull();
  }

  Future<BusinessProfileData?> getProfile() async {
    final query = _db.select(_db.businessProfile)
      ..where((p) => p.id.equals(kBusinessProfileId));
    return query.getSingleOrNull();
  }

  /// Insert-or-update in one call (`InsertMode.insertOrReplace`) since
  /// callers never need to distinguish "creating the profile for the
  /// first time" from "editing it later" — onboarding and the Profile
  /// screen's edit flow both just want "make it say this now."
  Future<void> saveProfile({
    required String businessName,
    String? businessCategory,
    String? ownerName,
    String? businessType,
  }) async {
    await _db
        .into(_db.businessProfile)
        .insertOnConflictUpdate(
          BusinessProfileCompanion(
            id: const Value(kBusinessProfileId),
            businessName: Value(businessName),
            businessCategory: Value(businessCategory),
            ownerName: Value(ownerName),
            businessType: Value(businessType),
          ),
        );
  }
}
