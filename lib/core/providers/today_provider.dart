// lib/core/providers/today_provider.dart
import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bizledger/core/utils/date_range.dart';

/// The app's source of "now".
///
/// Every provider that needs the time reads it from here instead of calling
/// `DateTime.now()` directly. Production uses the real clock; tests override
/// this provider to travel to midnight without waiting for it.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// The current calendar day as a half-open `[start, end)` range, kept fresh.
///
/// THE BUG THIS REPLACES: each "today" query used to compute its midnight
/// boundaries once, when its provider was first created. Android keeps an
/// app's process alive for days, so after midnight the dashboard kept
/// querying yesterday, and new sales (dated today) fell outside that window
/// and never appeared until the app was force-closed.
///
/// Now every "today" provider watches THIS provider. When the day changes
/// it recomputes, its dependents see a new range, and their queries are
/// rebuilt on the new day. It can notice the day change in two ways, and
/// both are needed:
///
///  1. A timer set for the next midnight, for when the app is open then.
///  2. A check when the app returns to the foreground. A [Timer] counts
///     time the way the device's monotonic clock does, and that clock can
///     stand still while the phone sleeps, so after a night in a pocket
///     the timer may not fire at midnight, or may never fire. The resume
///     check compares against the real wall clock and always catches it.
final todayRangeProvider = Provider<(DateTime, DateTime)>((ref) {
  final now = ref.read(clockProvider)();
  final range = DateRangeUtils.today(now: now);
  final endOfToday = range.$2;

  // One extra second so the timer never fires just BEFORE midnight, which
  // would recompute the same day and immediately schedule another timer.
  final timer = Timer(
    endOfToday.difference(now) + const Duration(seconds: 1),
    ref.invalidateSelf,
  );

  final observer = _ResumeObserver(() {
    if (!ref.read(clockProvider)().isBefore(endOfToday)) {
      ref.invalidateSelf();
    }
  });
  WidgetsBinding.instance.addObserver(observer);

  // Runs when the provider recomputes or is disposed: without this, every
  // midnight would leak a timer and an observer.
  ref.onDispose(() {
    timer.cancel();
    WidgetsBinding.instance.removeObserver(observer);
  });

  return range;
});

/// Calls [_onResume] whenever the app returns to the foreground.
class _ResumeObserver with WidgetsBindingObserver {
  _ResumeObserver(this._onResume);

  final VoidCallback _onResume;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _onResume();
  }
}