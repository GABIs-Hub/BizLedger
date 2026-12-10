import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bizledger/core/utils/number_input.dart';
import 'package:bizledger/core/utils/thousands_input_formatter.dart';

/// A tiny stand-in for a text field: text plus caret, driven the way a
/// keyboard drives one.
class _Field {
  _Field(this.maxDecimals, [this.text = '', int? caret])
      : caret = caret ?? text.length;

  final int maxDecimals;
  String text;
  int caret;

  void _commit(String newText, int newCaret) {
    final result = NumberInput.applyEdit(
      oldText: text,
      newText: newText,
      newCaret: newCaret,
      maxDecimals: maxDecimals,
    );
    if (result == null) return; // edit rejected: the field is unchanged
    text = result.text;
    caret = result.caret;
  }

  void type(String chars) {
    for (final c in chars.split('')) {
      _commit(text.substring(0, caret) + c + text.substring(caret), caret + 1);
    }
  }

  void backspace() {
    if (caret == 0) return;
    _commit(text.substring(0, caret - 1) + text.substring(caret), caret - 1);
  }

  void paste(String s) {
    _commit(
      text.substring(0, caret) + s + text.substring(caret),
      caret + s.length,
    );
  }
}

void main() {
  group('typing', () {
    test('adds separators live', () {
      expect((_Field(2)..type('10000')).text, '10,000');
      expect((_Field(2)..type('1234567.89')).text, '1,234,567.89');
      expect((_Field(2)..type('999')).text, '999');
      expect((_Field(2)..type('9999')).text, '9,999');
      expect((_Field(0)..type('1500')).text, '1,500');
    });

    test('keeps the caret at the end while typing', () {
      expect((_Field(2)..type('10000')).caret, 6);
    });

    test('handles the decimal point', () {
      expect((_Field(2)..type('.5')).text, '0.5');
      expect((_Field(2)..type('1.234')).text, '1.23'); // third decimal ignored
      expect((_Field(2)..type('1.2.3')).text, '1.23'); // second point ignored
      expect((_Field(2)..type('5.')).text, '5.'); // kept while typing
      expect((_Field(0)..type('1.5')).text, '15'); // whole fields ignore it
    });

    test('normalises leading zeros', () {
      expect((_Field(2)..type('007')).text, '7');
      expect((_Field(2)..type('000')).text, '0');
      expect((_Field(2)..type('0.50')).text, '0.50');
      final field = _Field(2)..type('05');
      expect((field.text, field.caret), ('5', 1));
    });

    test('rejects a 13th whole-number digit', () {
      final field = _Field(2)..type('999999999999');
      expect(field.text, '999,999,999,999');
      field.type('1');
      expect(field.text, '999,999,999,999');
    });
  });

  group('editing', () {
    test('backspace removes one digit and re-groups', () {
      final field = _Field(2)
        ..type('10000')
        ..backspace();
      expect((field.text, field.caret), ('1,000', 5));
    });

    test('backspace over a comma deletes the digit to its left', () {
      final field = _Field(2, '12,345', 3)..backspace();
      expect((field.text, field.caret), ('1,345', 1));
    });

    test('backspacing a whole number empties the field', () {
      final field = _Field(2)..type('1000000');
      for (var i = 0; i < 7; i++) {
        field.backspace();
      }
      expect(field.text, '');
    });

    test('inserting mid-number keeps the caret beside the new digit', () {
      var field = _Field(2, '1,000', 1)..type('5');
      expect((field.text, field.caret), ('15,000', 2));
      field = _Field(2, '10,000', 3)..type('7');
      expect((field.text, field.caret), ('107,000', 3));
      field = _Field(2, '1,234.56', 0)..type('9');
      expect((field.text, field.caret), ('91,234.56', 1));
    });

    test('pasting strips symbols and junk', () {
      expect((_Field(2)..paste('₦1,234.567')).text, '1,234.56');
      expect((_Field(2)..paste('abc')).text, '');
      expect((_Field(0)..paste(' 25,000 ')).text, '25,000');
    });
  });

  group('parsing', () {
    test('reads formatted text back as a number', () {
      expect(NumberInput.parseAmount('10,000'), 10000);
      expect(NumberInput.parseAmount('1,234.50'), 1234.5);
      expect(NumberInput.tryParseAmount(' 7,500.25 '), 7500.25);
      expect(NumberInput.tryParseAmount('.5'), 0.5);
      expect(NumberInput.parseWhole('1,500'), 1500);
    });

    test('returns null (or throws) for junk', () {
      expect(NumberInput.tryParseAmount(''), isNull);
      expect(NumberInput.tryParseWhole('abc'), isNull);
      expect(() => NumberInput.parseAmount('abc'), throwsFormatException);
    });

    test('rejects NaN and Infinity, which double.tryParse accepts', () {
      expect(NumberInput.tryParseAmount('NaN'), isNull);
      expect(NumberInput.tryParseAmount('Infinity'), isNull);
      expect(() => NumberInput.parseAmount('NaN'), throwsFormatException);
    });

    test('formatting then parsing returns the same amount', () {
      for (var kobo = 0; kobo < 3000000; kobo += 7919) {
        final value = kobo / 100;
        expect(NumberInput.parseAmount(NumberInput.formatAmount(value)), value);
      }
    });
  });

  group('pre-filling a field', () {
    test('formats amounts with two decimals and whole numbers without', () {
      expect(NumberInput.formatAmount(10000), '10,000.00');
      expect(NumberInput.formatAmount(700), '700.00');
      expect(NumberInput.formatAmount(1234567.891), '1,234,567.89');
      expect(NumberInput.formatAmount(0), '0.00');
      expect(NumberInput.formatWhole(1234567), '1,234,567');
      expect(NumberInput.formatWhole(0), '0');
    });
  });

  group('ThousandsSeparatorInputFormatter', () {
    const formatter = ThousandsSeparatorInputFormatter(maxDecimals: 2);

    test('returns the formatted text with the corrected caret', () {
      final result = formatter.formatEditUpdate(
        const TextEditingValue(
          text: '1,000',
          selection: TextSelection.collapsed(offset: 1),
        ),
        const TextEditingValue(
          text: '15,000',
          selection: TextSelection.collapsed(offset: 2),
        ),
      );
      expect(result.text, '15,000');
      expect(result.selection, const TextSelection.collapsed(offset: 2));
    });

    test('rejecting an edit keeps the old value exactly', () {
      const old = TextEditingValue(
        text: '999,999,999,999',
        selection: TextSelection.collapsed(offset: 15),
      );
      final result = formatter.formatEditUpdate(
        old,
        const TextEditingValue(
          text: '999,999,999,9991',
          selection: TextSelection.collapsed(offset: 16),
        ),
      );
      expect(result, old);
    });
  });

  testWidgets('a real TextField shows separators and reads back cleanly', (
      tester,
      ) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TextField(
            controller: controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: const [
              ThousandsSeparatorInputFormatter(maxDecimals: 2),
            ],
          ),
        ),
      ),
    );

    await tester.enterText(find.byType(TextField), '1234567.891');

    expect(controller.text, '1,234,567.89');
    expect(NumberInput.parseAmount(controller.text), 1234567.89);
  });
}