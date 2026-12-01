/// Centralizes "today, as a half-open [start, end) range" — start of
/// today at midnight through start of tomorrow. A few repositories
/// already hand-roll this inline (SaleRepository.watchTodaysSales, for
/// one); this exists so new code doesn't have to repeat that
/// three-line dance every time it needs "just today."
class DateRangeUtils {
  DateRangeUtils._();

  static (DateTime, DateTime) today() {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day);
    final end = start.add(const Duration(days: 1));
    return (start, end);
  }

  static (DateTime, DateTime) calendarDay(DateTime date) {
    final start = DateTime(date.year, date.month, date.day);
    return (start, start.add(const Duration(days: 1)));
  }
}
