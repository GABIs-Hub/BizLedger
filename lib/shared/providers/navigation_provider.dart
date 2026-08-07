import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Tracks which tab is active in the bottom navigation bar.
final selectedTabIndexProvider = StateProvider<int>((ref) => 1);
