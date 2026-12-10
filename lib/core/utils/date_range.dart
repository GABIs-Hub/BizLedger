/// Centralizes "today, as a half-open [start, end) range" — start of
/// today at midnight through start of tomorrow.
///
/// Providers should not call this directly for "the current day": they
/// should watch `todayRangeProvider`, which re-runs this at midnight and
/// when the app returns to the foreground, so the range never goes stale.
class DateRangeUtils {
  DateRangeUtils._();

  /// [now] defaults to the real clock. Passing it makes the result
  /// deterministic (tests) and lets a caller reuse one reading of the clock.
  static (DateTime, DateTime) today({DateTime? now}) {
    final current = now ?? DateTime.now();
    final start = DateTime(current.year, current.month, current.day);
    // Built from calendar fields rather than start.add(Duration(days: 1)):
    // adding 24 hours lands an hour off on a daylight-saving change day.
    final end = DateTime(current.year, current.month, current.day + 1);
    return (start, end);
  }
}