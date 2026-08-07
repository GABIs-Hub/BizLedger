// lib/features/onboarding/providers/onboarding_provider.dart
import 'package:bizledger/core/providers/business_profile_provider.dart';
import 'package:bizledger/core/providers/settings_provider.dart';
import 'package:bizledger/features/onboarding/models/onboarding_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Owns wizard navigation (next/previous/jump) and the final commit to
/// storage. Note what this class does NOT do: it never writes to the
/// database mid-flow. Every `updateX` call only touches in-memory
/// state. The only write happens in `submit()`, on the very last step.
/// That's a deliberate product decision from your roadmap: "a user
/// backing out mid-flow doesn't leave partial data." If we wrote to
/// Drift after every keystroke or every step, closing the app halfway
/// through onboarding would leave a half-filled BusinessProfile row
/// sitting in the database forever, and next launch you'd need extra
/// logic to detect and resume/discard it. Committing once, atomically,
/// at the end sidesteps that whole class of bug.
class OnboardingController extends StateNotifier<OnboardingControllerState> {
  final Ref _ref;

  OnboardingController(this._ref) : super(const OnboardingControllerState());

  void updateBusinessName(String value) {
    state = state.copyWith(data: state.data.copyWith(businessName: value));
  }

  void updateBusinessCategory(String value) {
    state = state.copyWith(data: state.data.copyWith(businessCategory: value));
  }

  void updateOwnerName(String value) {
    state = state.copyWith(data: state.data.copyWith(ownerName: value));
  }

  void updateBusinessField(String value) {
    state = state.copyWith(data: state.data.copyWith(businessField: value));
  }

  void nextStep() {
    if (!state.isLastStep) {
      state = state.copyWith(stepIndex: state.stepIndex + 1);
    }
  }

  void previousStep() {
    if (!state.isFirstStep) {
      state = state.copyWith(stepIndex: state.stepIndex - 1);
    }
  }

  /// Validates whatever the *current* step requires before letting the
  /// UI advance. Only business name is hard-required (empty category/
  /// owner/field are acceptable — they're marked optional in the UI).
  bool validateCurrentStep() {
    switch (state.currentStep) {
      case OnboardingStep.businessName:
        return state.data.businessName.trim().length >= 2;
      case OnboardingStep.businessCategory:
      case OnboardingStep.ownerName:
      case OnboardingStep.businessField:
        return true;
    }
  }

  /// Final commit. Writes to two places on purpose:
  ///
  /// 1. `BusinessProfileRepository` (Drift) — the durable, queryable
  ///    record. This is what Milestone 0.3 built specifically so this
  ///    data could eventually sync to Supabase and be filtered/queried.
  ///
  /// 2. `SettingsService` (SharedPreferences) — because `businessNameProvider`
  ///    already exists and is read synchronously all over the app
  ///    (drawer header, dashboard app bar, profile screen) without an
  ///    `AsyncValue.when()` wrapper. Ripping that out today would mean
  ///    touching every one of those call sites in the same PR as this
  ///    onboarding rewrite — too much surface area for one change.
  ///    Writing to both is a deliberate compatibility bridge: the
  ///    SharedPreferences copy stays the "fast, always-available"
  ///    source for the business name specifically, while the Drift
  ///    table becomes the source of truth for everything else. A
  ///    follow-up task (not this sprint) is migrating those UI call
  ///    sites over to `businessProfileProvider` and then deleting the
  ///    SharedPreferences copy entirely.
  Future<void> submit() async {
    final trimmedName = state.data.businessName.trim();

    await _ref
        .read(businessProfileRepositoryProvider)
        .saveProfile(
          businessName: trimmedName,
          businessCategory: _nullIfEmpty(state.data.businessCategory),
          ownerName: _nullIfEmpty(state.data.ownerName),
          businessType: _nullIfEmpty(state.data.businessField),
        );

    final settings = _ref.read(settingsServiceProvider);
    await settings.saveBusinessName(trimmedName);
    await settings.completeOnboarding();
  }

  String? _nullIfEmpty(String value) {
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
}

final onboardingControllerProvider =
    StateNotifierProvider<OnboardingController, OnboardingControllerState>(
      (ref) => OnboardingController(ref),
    );
