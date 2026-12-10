// lib/core/utils/money.dart

/// Exact money arithmetic for naira amounts.
///
/// Why this exists: amounts are STORED as `double` (Drift `RealColumn`) and
/// DISPLAYED through `CurrencyFormatter`, but a `double` must never be
/// SUMMED or COMPARED when the result decides whether a debt is settled.
/// Binary floating point cannot represent most decimal fractions exactly
/// (16407.42 is stored as something like 16407.419999999984 after a
/// subtraction), so `paid >= owed` can be false when the customer has paid
/// every last kobo.
///
/// The fix is to do the arithmetic on whole numbers. One naira is 100 kobo,
/// and integers are exact, so `1640742 + 29734645 == 31375387` always holds.
/// Convert to kobo at the moment of arithmetic, convert back for storage and
/// display. No schema change, no migration.
abstract final class Money {
  static const int _koboPerNaira = 100;

  /// Converts a naira amount to whole kobo, rounding to the nearest kobo.
  ///
  /// Throws [ArgumentError] for NaN or infinity. `NaN < 0` and `NaN <= 0`
  /// are both false, so a plain "reject negatives" check lets NaN through
  /// and it would poison every later total.
  static int toKobo(double naira) {
    if (!naira.isFinite) {
      throw ArgumentError.value(
        naira,
        'naira',
        'Amount must be a finite number.',
      );
    }
    return (naira * _koboPerNaira).round();
  }

  /// Converts whole kobo back to a naira `double` for storage or display.
  static double fromKobo(int kobo) => kobo / _koboPerNaira;

  /// What is still owed on a debt: [owed] minus [paidKobo], in whole kobo,
  /// and never below zero.
  ///
  /// THE rule for "remaining balance". Every screen and total that shows
  /// what a customer still owes must call this, instead of repeating the
  /// subtraction. A screen that forgets the subtraction shows the original
  /// amount as if nothing had been paid, which is exactly what the Falcon
  /// report's F-01 found on the Dashboard.
  static int remainingKobo(double owed, int paidKobo) {
    final remaining = toKobo(owed) - paidKobo;
    return remaining < 0 ? 0 : remaining;
  }

  /// Sums naira amounts exactly by adding them as whole kobo.
  static int sumToKobo(Iterable<double> amounts) {
    return amounts.fold<int>(0, (sum, amount) => sum + toKobo(amount));
  }
}