// lib/features/onboarding/models/onboarding_state.dart

/// The ordered steps in the onboarding wizard. Because this is a plain
/// Dart enum, `OnboardingStep.values` already gives us the ordered
/// list and `.index` gives us position — no need to hand-roll either.
enum OnboardingStep {
  businessName,
  businessCategory,
  ownerName,
  businessField,
}

/// The answers collected across all steps so far.
///
/// This is deliberately immutable (all fields `final`) with a
/// `copyWith`. Why immutable rather than a mutable class with setters?
/// Because Riverpod's `StateNotifier` detects changes by comparing the
/// *old state object* to the *new state object* — if you mutated a
/// field in place, the "old" and "new" state would literally be the
/// same object reference, and nothing watching this provider would
/// know to rebuild. Immutability isn't a style preference here; it's
/// what makes the reactive system work at all.
class OnboardingFormData {
  final String businessName;
  final String businessCategory;
  final String ownerName;
  final String businessField;

  const OnboardingFormData({
    this.businessName = '',
    this.businessCategory = '',
    this.ownerName = '',
    this.businessField = '',
  });

  OnboardingFormData copyWith({
    String? businessName,
    String? businessCategory,
    String? ownerName,
    String? businessField,
  }) {
    return OnboardingFormData(
      businessName: businessName ?? this.businessName,
      businessCategory: businessCategory ?? this.businessCategory,
      ownerName: ownerName ?? this.ownerName,
      businessField: businessField ?? this.businessField,
    );
  }
}

/// The full state of the wizard: which step we're on, plus everything
/// collected so far. Bundling both into one object (rather than two
/// separate providers) means a single `ref.watch` in the UI gives you
/// everything you need to decide what to render.
class OnboardingControllerState {
  final int stepIndex;
  final OnboardingFormData data;

  const OnboardingControllerState({
    this.stepIndex = 0,
    this.data = const OnboardingFormData(),
  });

  OnboardingStep get currentStep => OnboardingStep.values[stepIndex];
  bool get isFirstStep => stepIndex == 0;
  bool get isLastStep => stepIndex == OnboardingStep.values.length - 1;

  OnboardingControllerState copyWith({
    int? stepIndex,
    OnboardingFormData? data,
  }) {
    return OnboardingControllerState(
      stepIndex: stepIndex ?? this.stepIndex,
      data: data ?? this.data,
    );
  }
}