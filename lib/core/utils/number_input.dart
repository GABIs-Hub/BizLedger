// lib/core/utils/number_input.dart

/// The result of reformatting a text field after an edit: the new text and
/// where the caret (cursor) should sit in it.
typedef FormattedEdit = ({String text, int caret});

/// Thousands-separator formatting for numeric text fields, and the matching
/// parsers.
///
/// This file is deliberately plain Dart with no Flutter import, so the tricky
/// part (keeping the caret in the right place while commas appear and
/// disappear) can be unit-tested directly. The Flutter-facing wrapper is
/// `ThousandsSeparatorInputFormatter`.
///
/// THE RULE THIS FILE EXISTS TO ENFORCE: once a field shows "10,000", its
/// text is no longer a number Dart can parse. `double.parse('10,000')`
/// throws. So every read of a formatted field MUST go through [parseAmount] /
/// [parseWhole] (or their `try` versions), which strip the commas first.
abstract final class NumberInput {
  /// Longest whole-number part accepted (999,999,999,999). Beyond this a
  /// `double` can no longer hold kobo exactly, and no real shop needs it.
  static const int maxIntegerDigits = 12;

  // ---------------------------------------------------------------- parsing

  static String _withoutCommas(String text) => text.replaceAll(',', '').trim();

  /// Parses an amount such as "1,234.50". Throws [FormatException] if it is
  /// not a finite number, exactly like `double.parse`.
  static double parseAmount(String text) {
    final value = double.parse(_withoutCommas(text));
    if (!value.isFinite) {
      throw FormatException('Amount must be a finite number', text);
    }
    return value;
  }

  /// Like [parseAmount] but returns null instead of throwing. Also rejects
  /// "NaN" and "Infinity", which `double.tryParse` happily accepts and which
  /// would poison every later total.
  static double? tryParseAmount(String text) {
    final value = double.tryParse(_withoutCommas(text));
    return (value != null && value.isFinite) ? value : null;
  }

  /// Parses a whole number such as "1,500". Throws [FormatException] if invalid.
  static int parseWhole(String text) => int.parse(_withoutCommas(text));

  /// Like [parseWhole] but returns null instead of throwing.
  static int? tryParseWhole(String text) => int.tryParse(_withoutCommas(text));

  // ------------------------------------------------- formatting for display

  /// "10,000.00": for pre-filling an amount field programmatically.
  /// (Setting `controller.text` directly does NOT run the input formatter,
  /// so pre-filled text must already be formatted.)
  static String formatAmount(double value) {
    final fixed = value.abs().toStringAsFixed(2);
    final dot = fixed.indexOf('.');
    final sign = value < 0 ? '-' : '';
    return '$sign${_group(fixed.substring(0, dot))}${fixed.substring(dot)}';
  }

  /// "1,500": for pre-filling a whole-number field.
  static String formatWhole(int value) {
    final sign = value < 0 ? '-' : '';
    return '$sign${_group(value.abs().toString())}';
  }

  /// Inserts a comma between every group of three digits, from the right.
  static String _group(String digits) {
    final out = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) out.write(',');
      out.write(digits[i]);
    }
    return out.toString();
  }

  // ------------------------------------------------------ live input editing

  /// Reformats a field after the user edited it.
  ///
  /// [oldText] is the text before the edit, [newText] the raw text after it,
  /// and [newCaret] the caret offset within [newText]. [maxDecimals] is 0 for
  /// whole-number fields and 2 for money.
  ///
  /// Returns the formatted text with a corrected caret, or null to REJECT the
  /// edit (the caller keeps the old text): used when it would exceed
  /// [maxIntegerDigits].
  static FormattedEdit? applyEdit({
    required String oldText,
    required String newText,
    required int newCaret,
    int maxDecimals = 0,
  }) {
    var text = newText;
    var caret = newCaret < 0 || newCaret > text.length
        ? text.length
        : newCaret;

    // Backspacing over a thousands comma. Without special handling the
    // comma is simply re-inserted by the formatting below and the cursor
    // appears stuck. Delete the digit to its left instead, which is what
    // the user meant.
    final deletedAComma =
        text.length == oldText.length - 1 &&
            caret > 0 &&
            caret < oldText.length &&
            oldText[caret] == ',' &&
            oldText.substring(0, caret) + oldText.substring(caret + 1) == text;
    if (deletedAComma) {
      text = text.substring(0, caret - 1) + text.substring(caret);
      caret -= 1;
    }

    // 1. Keep only digits and the first decimal point, tracking how many
    //    of the kept characters sit before the caret.
    final kept = StringBuffer();
    var keptBeforeCaret = 0;
    var seenDot = false;
    for (var i = 0; i < text.length; i++) {
      final ch = text[i];
      final unit = ch.codeUnitAt(0);
      final isDigit = unit >= 0x30 && unit <= 0x39; // '0'..'9'
      final isFirstDot = ch == '.' && maxDecimals > 0 && !seenDot;
      if (!isDigit && !isFirstDot) continue;
      if (isFirstDot) seenDot = true;
      kept.write(ch);
      if (i < caret) keptBeforeCaret++;
    }
    final cleaned = kept.toString();
    if (cleaned.isEmpty) return (text: '', caret: 0);

    // 2. Split into the whole part and the decimals.
    final dot = cleaned.indexOf('.');
    final hasDot = dot != -1;
    var integerPart = hasDot ? cleaned.substring(0, dot) : cleaned;
    var decimalPart = hasDot ? cleaned.substring(dot + 1) : '';
    var cleanedCaret = keptBeforeCaret;

    // 3. Drop decimals beyond the limit (they sit at the end of the text).
    if (decimalPart.length > maxDecimals) {
      final removed = decimalPart.length - maxDecimals;
      decimalPart = decimalPart.substring(0, maxDecimals);
      final newLength = cleaned.length - removed;
      if (cleanedCaret > newLength) cleanedCaret = newLength;
    }

    // 4. Normalise leading zeros: "007" -> "7", "000" -> "0", ".5" -> "0.5".
    if (integerPart.isEmpty) {
      integerPart = '0';
      cleanedCaret += 1;
    } else {
      var strip = 0;
      while (strip < integerPart.length - 1 && integerPart[strip] == '0') {
        strip++;
      }
      if (strip > 0) {
        integerPart = integerPart.substring(strip);
        cleanedCaret = cleanedCaret - strip < 0 ? 0 : cleanedCaret - strip;
      }
    }

    if (integerPart.length > maxIntegerDigits) return null;

    // 5. Rebuild with commas.
    final formatted =
        '${_group(integerPart)}${hasDot ? '.' : ''}$decimalPart';

    // 6. Put the caret after the same number of digits/dot as before; the
    //    commas in between do not count. Stopping as soon as that many have
    //    been passed keeps the caret in front of any comma that follows.
    var seen = 0;
    var position = 0;
    while (position < formatted.length && seen < cleanedCaret) {
      if (formatted[position] != ',') seen++;
      position++;
    }
    return (text: formatted, caret: position);
  }
}