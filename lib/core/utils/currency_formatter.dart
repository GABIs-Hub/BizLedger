// lib/core/utils/currency_formatter.dart
import 'package:intl/intl.dart';

/// The single source of truth for how Naira amounts are displayed.
///
/// Before this file existed, every screen hand-rolled its own version —
/// some used `'₦${x.toStringAsFixed(2)}'` (no thousands separators, so
/// ₦125000.00 instead of ₦125,000.00), others used a fresh
/// `NumberFormat('#,##0.00')` inline. Both work in isolation, but two
/// screens showing the same number two different ways is exactly the
/// kind of small inconsistency that makes an app feel unpolished — and
/// it means fixing the format later means hunting down every call site
/// instead of editing one function.
class CurrencyFormatter {
  CurrencyFormatter._();

  static final NumberFormat _format = NumberFormat.currency(
    locale: 'en_NG',
    symbol: '₦',
    decimalDigits: 2,
  );

  /// e.g. `CurrencyFormatter.format(125000)` → `"₦125,000.00"`
  static String format(double amount) => _format.format(amount);
}

/// Lets call sites read as `total.toNaira` instead of
/// `CurrencyFormatter.format(total)` — small thing, but it reads closer
/// to plain English at the point of use, which is what extension
/// methods are for.
extension NairaFormatting on double {
  String get toNaira => CurrencyFormatter.format(this);
}
