// lib/core/providers/business_profile_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bizledger/data/local/database_provider.dart';
import 'package:bizledger/data/local/app_database.dart';
import 'package:bizledger/data/repositories/business_profile_repository.dart';

final businessProfileRepositoryProvider = Provider<BusinessProfileRepository>((
  ref,
) {
  final db = ref.watch(appDatabaseProvider);
  return BusinessProfileRepository(db);
});

/// Null while no profile has been saved yet (pre-onboarding). Anything
/// that watches this — the new multi-step onboarding flow, the Profile
/// screen's edit dialog — must handle that null case explicitly rather
/// than assuming a row exists.
final businessProfileProvider = StreamProvider<BusinessProfileData?>((ref) {
  return ref.watch(businessProfileRepositoryProvider).watchProfile();
});
