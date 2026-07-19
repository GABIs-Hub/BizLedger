// lib/shared/providers/navigation_provider.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Tracks which tab is active in the bottom navigation bar.
///
/// A plain StateProvider is all this needs — no async work, no
/// persistence (the app should always open on Dashboard), just
/// "which index is currently selected."
final selectedTabIndexProvider = StateProvider<int>((ref) => 0);