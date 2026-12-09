// lib/shared/widgets/private_amount.dart
import 'dart:ui' show ImageFilter, TileMode;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bizledger/core/providers/settings_provider.dart';

/// Blurs [child] while privacy mode is on. Wrap a money figure in this and it
/// is hidden from anyone looking over the owner's shoulder.
///
/// THE RULE for what to wrap: privacy mode hides what the business has
/// earned, spent and is owed (totals and records of money). It never hides
/// the numbers needed to do a job, such as the cart total while a customer is
/// paying, so the New Sale screen and input fields are deliberately not
/// wrapped.
///
/// A blur is only visual. Without the Semantics below, a screen reader would
/// still read the hidden number aloud, so while hidden it announces "Amount
/// hidden" instead and ignores the real text.
class PrivateAmount extends ConsumerWidget {
  const PrivateAmount({super.key, required this.child, this.sigma = 8});

  final Widget child;

  /// Blur strength. Larger text needs more to become unreadable: the default
  /// suits body text, and about 12 suits the big headline figures.
  final double sigma;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hidden = ref.watch(privacyModeProvider);

    return Semantics(
      label: hidden ? 'Amount hidden' : null,
      excludeSemantics: hidden,
      child: TweenAnimationBuilder<double>(
        // Animates between sharp and blurred, so toggling feels smooth.
        tween: Tween<double>(end: hidden ? sigma : 0),
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        builder: (context, blur, child) {
          // Fully revealed: no filter layer at all, so every amount on screen
          // costs nothing while privacy mode is off.
          if (blur < 0.1) return child!;
          return ImageFiltered(
            imageFilter: ImageFilter.blur(
              sigmaX: blur,
              sigmaY: blur,
              // `decal` fades the blur out at the edges instead of smearing
              // the last row of pixels outward.
              tileMode: TileMode.decal,
            ),
            child: child,
          );
        },
        child: child,
      ),
    );
  }
}

/// The eye button that switches privacy mode on and off.
class PrivacyToggleButton extends ConsumerWidget {
  const PrivacyToggleButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hidden = ref.watch(privacyModeProvider);

    return IconButton(
      tooltip: hidden ? 'Show amounts' : 'Hide amounts',
      icon: Icon(
        hidden ? Icons.visibility_off_outlined : Icons.visibility_outlined,
      ),
      onPressed: () => ref.read(privacyModeProvider.notifier).toggle(),
    );
  }
}