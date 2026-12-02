// lib/core/utils/thousands_input_formatter.dart
import 'package:flutter/services.dart';
import 'package:bizledger/core/utils/number_input.dart';

/// Shows digits with thousands separators as the user types: "10000" becomes
/// "10,000".
///
/// Use `maxDecimals: 2` for money and leave it at 0 for whole numbers
/// (quantities, stock levels).
///
/// This class is only a thin adapter. All the logic lives in [NumberInput],
/// which has no Flutter dependency and is unit-tested directly.
///
/// REMEMBER: a field using this formatter holds text like "10,000", which
/// `double.parse` cannot read. Read it back with `NumberInput.parseAmount`,
/// `tryParseAmount`, `parseWhole` or `tryParseWhole`, and pre-fill it with
/// `NumberInput.formatAmount` / `formatWhole`.
class ThousandsSeparatorInputFormatter extends TextInputFormatter {
  const ThousandsSeparatorInputFormatter({this.maxDecimals = 0});

  /// How many digits are allowed after the decimal point. 0 means whole
  /// numbers only (the point key is ignored).
  final int maxDecimals;

  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue,
      TextEditingValue newValue,
      ) {
    final caret = newValue.selection.isValid
        ? newValue.selection.extentOffset
        : newValue.text.length;

    final edit = NumberInput.applyEdit(
      oldText: oldValue.text,
      newText: newValue.text,
      newCaret: caret,
      maxDecimals: maxDecimals,
    );

    // null means "reject this keystroke": keep exactly what was there.
    if (edit == null) return oldValue;

    return TextEditingValue(
      text: edit.text,
      selection: TextSelection.collapsed(offset: edit.caret),
    );
  }
}