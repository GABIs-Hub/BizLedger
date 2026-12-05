// lib/features/onboarding/screens/onboarding_screen.dart
import 'package:bizledger/core/theme/app_theme.dart';
import 'package:bizledger/features/onboarding/models/onboarding_state.dart';
import 'package:bizledger/features/onboarding/providers/onboarding_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  // One controller per step, created once in initState — NOT rebuilt
  // every time the widget rebuilds. This matters: if these lived
  // inside `build()`, every rebuild would create fresh, empty
  // controllers and silently wipe whatever the user had typed.
  late final Map<OnboardingStep, TextEditingController> _controllers;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _controllers = {
      for (final step in OnboardingStep.values) step: TextEditingController(),
    };
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _handleNext() async {
    final controller = ref.read(onboardingControllerProvider.notifier);
    final currentStep = ref.read(onboardingControllerProvider).currentStep;

    // Push whatever's in the visible text field into provider state
    // BEFORE validating or advancing — otherwise validateCurrentStep()
    // would check stale data from before the user's last keystroke.
    _commitCurrentField(currentStep, controller);

    if (!controller.validateCurrentStep()) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Please enter your business name to continue',
            style: GoogleFonts.spaceGrotesk(),
          ),
          backgroundColor: AppTheme.coral,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final isLastStep = ref.read(onboardingControllerProvider).isLastStep;
    if (isLastStep) {
      await _submit(controller);
    } else {
      controller.nextStep();
    }
  }

  void _commitCurrentField(
    OnboardingStep step,
    OnboardingController controller,
  ) {
    final text = _controllers[step]!.text;
    switch (step) {
      case OnboardingStep.businessName:
        controller.updateBusinessName(text);
      case OnboardingStep.businessCategory:
        controller.updateBusinessCategory(text);
      case OnboardingStep.ownerName:
        controller.updateOwnerName(text);
      case OnboardingStep.businessField:
        controller.updateBusinessField(text);
    }
  }

  Future<void> _submit(OnboardingController controller) async {
    setState(() => _isSubmitting = true);
    await controller.submit();
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/dashboard');
  }

  void _handleBack() {
    final _ = ref.read(onboardingControllerProvider).currentStep;
    ref.read(onboardingControllerProvider.notifier).previousStep();
    // Repopulate the (now-visible) previous step's field with whatever
    // was already typed, since AnimatedSwitcher would otherwise show
    // an empty TextField even though the provider has the value.
    setState(() {}); // trivial rebuild; field values are read in build()
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(onboardingControllerProvider);
    // Keep the visible TextField in sync with provider state whenever
    // we land on a step (covers back-navigation and first entry).
    _controllers[state.currentStep]!.text = _valueFor(
      state.data,
      state.currentStep,
    );

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _StepIndicator(currentIndex: state.stepIndex),
              const SizedBox(height: 32),

              // The "morphing card": same Container, same position —
              // AnimatedSwitcher only swaps the child inside it. The
              // ValueKey on each step's content is what tells
              // AnimatedSwitcher "this is a genuinely different widget,
              // animate the transition" rather than "this is the same
              // widget with updated props, just rebuild in place."
              // Without a distinct key per step, AnimatedSwitcher can't
              // tell the steps apart and won't animate anything.
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  transitionBuilder: (child, animation) {
                    final slideIn = Tween<Offset>(
                      begin: const Offset(0.15, 0),
                      end: Offset.zero,
                    ).animate(animation);
                    return FadeTransition(
                      opacity: animation,
                      child: SlideTransition(position: slideIn, child: child),
                    );
                  },
                  child: _StepCard(
                    key: ValueKey(state.currentStep),
                    step: state.currentStep,
                    controller: _controllers[state.currentStep]!,
                  ),
                ),
              ),

              const SizedBox(height: 24),
              Row(
                children: [
                  if (!state.isFirstStep)
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _isSubmitting ? null : _handleBack,
                        child: Text('Back', style: GoogleFonts.spaceGrotesk()),
                      ),
                    ),
                  if (!state.isFirstStep) const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: _isSubmitting ? null : _handleNext,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryTeal,
                      ),
                      child: _isSubmitting
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : Text(
                              state.isLastStep ? 'Get Started' : 'Next',
                              style: GoogleFonts.spaceGrotesk(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _valueFor(OnboardingFormData data, OnboardingStep step) {
    switch (step) {
      case OnboardingStep.businessName:
        return data.businessName;
      case OnboardingStep.businessCategory:
        return data.businessCategory;
      case OnboardingStep.ownerName:
        return data.ownerName;
      case OnboardingStep.businessField:
        return data.businessField;
    }
  }
}

/// Row of dots above the card. Purely presentational — reads the
/// current step index and lights up dots at or before it.
class _StepIndicator extends StatelessWidget {
  final int currentIndex;
  const _StepIndicator({required this.currentIndex});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(OnboardingStep.values.length, (i) {
        final isActive = i <= currentIndex;
        return Expanded(
          child: Container(
            height: 4,
            margin: EdgeInsets.only(
              right: i == OnboardingStep.values.length - 1 ? 0 : 6,
            ),
            decoration: BoxDecoration(
              color: isActive
                  ? AppTheme.primaryTeal
                  : AppTheme.primaryTeal.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        );
      }),
    );
  }
}

/// The card content for a single step. This is where the "same
/// textbox/button position across steps" requirement actually lives —
/// every step renders through this exact same layout, just with
/// different copy and a different controller/hint bound in.
class _StepCard extends StatelessWidget {
  final OnboardingStep step;
  final TextEditingController controller;

  const _StepCard({super.key, required this.step, required this.controller});

  @override
  Widget build(BuildContext context) {
    final config = _stepConfig(step);

    return Column(
      key: key,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.softTeal,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Icon(config.icon, size: 40, color: AppTheme.primaryTeal),
        ),
        const SizedBox(height: 28),
        Text(
          config.title,
          style: GoogleFonts.spaceGrotesk(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          config.subtitle,
          style: GoogleFonts.spaceGrotesk(
            fontSize: 15,
            color: Colors.grey.shade500,
          ),
        ),
        const SizedBox(height: 32),
        TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          style: GoogleFonts.spaceGrotesk(fontSize: 15),
          decoration: InputDecoration(
            hintText: config.hint,
            hintStyle: GoogleFonts.spaceGrotesk(color: Colors.grey.shade400),
            prefixIcon: Icon(
              config.icon,
              color: AppTheme.primaryTeal,
              size: 20,
            ),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: Colors.grey.shade200),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(
                color: AppTheme.primaryTeal,
                width: 1.5,
              ),
            ),
          ),
        ),
        if (config.isOptional) ...[
          const SizedBox(height: 8),
          Text(
            'Optional — you can skip this and add it later',
            style: GoogleFonts.spaceGrotesk(
              fontSize: 12,
              color: Colors.grey.shade400,
            ),
          ),
        ],
      ],
    );
  }

  _StepConfig _stepConfig(OnboardingStep step) {
    switch (step) {
      case OnboardingStep.businessName:
        return _StepConfig(
          icon: Icons.store_rounded,
          title: 'Welcome to\nBizLedger',
          subtitle: "Let's start with your business name.",
          hint: 'e.g. Mama Put Kitchen',
          isOptional: false,
        );
      case OnboardingStep.businessCategory:
        return _StepConfig(
          icon: Icons.category_rounded,
          title: 'What kind of\nbusiness is it?',
          subtitle: 'This helps us tailor reports to your industry.',
          hint: 'e.g. Restaurant, Retail, Salon',
          isOptional: true,
        );
      case OnboardingStep.ownerName:
        return _StepConfig(
          icon: Icons.person_rounded,
          title: 'Who\'s running\nthe show?',
          subtitle: 'Your name as the business owner.',
          hint: 'e.g. Adaeze Okafor',
          isOptional: true,
        );
      case OnboardingStep.businessField:
        return _StepConfig(
          icon: Icons.work_rounded,
          title: 'One more\ndetail',
          subtitle: 'Anything else that describes your business.',
          hint: 'e.g. Campus vendor, Home-based',
          isOptional: true,
        );
    }
  }
}

class _StepConfig {
  final IconData icon;
  final String title;
  final String subtitle;
  final String hint;
  final bool isOptional;

  const _StepConfig({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.hint,
    required this.isOptional,
  });
}
