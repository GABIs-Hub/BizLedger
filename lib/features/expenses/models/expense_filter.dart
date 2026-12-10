// lib/features/expenses/models/expense_filter.dart

/// The date presets offered by the expense filter.
enum ExpenseDateFilter {
  allTime('All time'),
  today('Today'),
  thisWeek('This week'),
  thisMonth('This month');

  const ExpenseDateFilter(this.label);

  /// What the chip says.
  final String label;
}

/// What the owner has chosen to show on the Expenses screen: one date
/// preset and any number of categories.
///
/// This file is plain Dart (no Flutter, no database types) on purpose: the
/// matching rules are the part worth testing, and they take plain values
/// (a date and a category) rather than an `Expense`, so they can be run and
/// tested without a database.
class ExpenseFilter {
  const ExpenseFilter({
    this.dateFilter = ExpenseDateFilter.allTime,
    this.categories = const {},
  });

  final ExpenseDateFilter dateFilter;

  /// Categories to include. EMPTY means "every category", not "none".
  final Set<String> categories;

  /// True when anything is narrowing the list.
  bool get isActive =>
      dateFilter != ExpenseDateFilter.allTime || categories.isNotEmpty;

  ExpenseFilter copyWith({
    ExpenseDateFilter? dateFilter,
    Set<String>? categories,
  }) {
    return ExpenseFilter(
      dateFilter: dateFilter ?? this.dateFilter,
      categories: categories ?? this.categories,
    );
  }

  /// The half-open `[start, end)` range a preset covers, or null for
  /// [ExpenseDateFilter.allTime].
  ///
  /// [today] is midnight at the start of today and [tomorrow] midnight at
  /// the start of tomorrow (the app's `todayRangeProvider` supplies both, so
  /// "today" stays correct if the app is left open overnight). Weeks start
  /// on Monday, matching the Reports screen.
  (DateTime, DateTime)? dateRange({
    required DateTime today,
    required DateTime tomorrow,
  }) {
    switch (dateFilter) {
      case ExpenseDateFilter.allTime:
        return null;
      case ExpenseDateFilter.today:
        return (today, tomorrow);
      case ExpenseDateFilter.thisWeek:
        // DateTime.weekday: Monday = 1 ... Sunday = 7. Built from calendar
        // fields instead of subtracting a Duration, which lands an hour off
        // across a daylight-saving change.
        final monday = DateTime(
          today.year,
          today.month,
          today.day - (today.weekday - 1),
        );
        return (monday, tomorrow);
      case ExpenseDateFilter.thisMonth:
        return (DateTime(today.year, today.month, 1), tomorrow);
    }
  }

  /// Whether an expense with this [date] and [category] passes the filter.
  bool matches({
    required DateTime date,
    required String category,
    required DateTime today,
    required DateTime tomorrow,
  }) {
    if (categories.isNotEmpty && !categories.contains(category)) return false;

    final range = dateRange(today: today, tomorrow: tomorrow);
    if (range == null) return true;
    return !date.isBefore(range.$1) && date.isBefore(range.$2);
  }

  @override
  bool operator ==(Object other) =>
      other is ExpenseFilter &&
      other.dateFilter == dateFilter &&
      other.categories.length == categories.length &&
      other.categories.containsAll(categories);

  @override
  int get hashCode => Object.hash(dateFilter, Object.hashAllUnordered(categories));
}