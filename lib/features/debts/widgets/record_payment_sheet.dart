// lib/features/debts/widgets/record_payment_sheet.dart
import 'package:bizledger/core/theme/app_theme.dart';
import 'package:bizledger/core/utils/currency_formatter.dart';
import 'package:bizledger/core/utils/money.dart';
import 'package:bizledger/core/utils/number_input.dart';
import 'package:bizledger/core/utils/thousands_input_formatter.dart';
import 'package:bizledger/data/local/app_database.dart';
import 'package:bizledger/features/debts/providers/debt_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

/// Opens the "record a payment" sheet for [debt].
///
/// Shared by the debts list (one tap from the card) and the debt detail
/// screen, so the form and its rules live in exactly one place.
/// [outstanding] is what is still owed at the moment the sheet opens.
Future<void> showRecordPaymentSheet(
  BuildContext context, {
  required Debt debt,
  required double outstanding,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true, // lets the sheet grow above the keyboard
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => RecordPaymentSheet(debt: debt, outstanding: outstanding),
  );
}

class RecordPaymentSheet extends ConsumerStatefulWidget {
  final Debt debt;
  final double outstanding;
  const RecordPaymentSheet({
    super.key,
    required this.debt,
    required this.outstanding,
  });

  @override
  ConsumerState<RecordPaymentSheet> createState() => _RecordPaymentSheetState();
}

class _RecordPaymentSheetState extends ConsumerState<RecordPaymentSheet> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  /// Fills the amount with exactly what is still owed, so settling the rest
  /// is one tap instead of typing (and possibly mistyping) the figure.
  void _fillFullBalance() {
    final text = NumberInput.formatAmount(widget.outstanding);
    _amountController.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSubmitting = true);

    final amount = NumberInput.parseAmount(_amountController.text.trim());
    final clearsTheDebt =
        Money.toKobo(amount) == Money.toKobo(widget.outstanding);
    // Taken now, while this sheet is certainly still mounted.
    final messenger = ScaffoldMessenger.of(context);

    await ref
        .read(recordDebtPaymentProvider.notifier)
        .recordPayment(
          debtId: widget.debt.id,
          amount: amount,
          note: _noteController.text.trim().isEmpty
              ? null
              : _noteController.text.trim(),
        );

    if (!mounted) return;

    // Reading the notifier's state right after awaiting the call tells us
    // whether AsyncValue.guard caught an error or the write succeeded.
    final state = ref.read(recordDebtPaymentProvider);
    state.whenOrNull(
      error: (e, _) {
        setState(() => _isSubmitting = false);
        messenger.showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: AppTheme.coral,
            behavior: SnackBarBehavior.floating,
          ),
        );
      },
    );

    if (state is AsyncData) {
      Navigator.pop(context);
      // A debt that has just been cleared leaves the Unpaid tab, so say
      // where it went instead of letting the card silently vanish.
      if (clearsTheDebt) {
        messenger.showSnackBar(
          SnackBar(
            content: Text('${widget.debt.customerName} has paid in full'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      // Pushes the sheet's bottom edge above the keyboard when it's open;
      // without this the last field/button would sit hidden underneath it.
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Record Payment',
              style: GoogleFonts.spaceGrotesk(fontSize: 20),
            ),
            const SizedBox(height: 4),
            Text(
              '${widget.debt.customerName} owes ${widget.outstanding.toNaira}',
              style: GoogleFonts.spaceGrotesk(color: Colors.grey),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _amountController,
              autofocus: true,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: const [
                ThousandsSeparatorInputFormatter(maxDecimals: 2),
              ],
              decoration: const InputDecoration(
                labelText: 'Amount Paid (₦)',
                prefixIcon: Icon(Icons.payments_outlined),
              ),
              validator: (val) {
                if (val == null || val.trim().isEmpty) return 'Enter an amount';
                final parsed = NumberInput.tryParseAmount(val.trim());
                if (parsed == null || parsed <= 0) {
                  return 'Enter a valid amount';
                }
                // A payment larger than what's actually owed is almost
                // certainly a typo; catch it here rather than let the
                // balance go negative.
                if (Money.toKobo(parsed) > Money.toKobo(widget.outstanding)) {
                  return 'Cannot exceed the outstanding balance';
                }
                return null;
              },
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: _fillFullBalance,
                icon: const Icon(Icons.done_all, size: 18),
                label: Text(
                  'Pay full balance (${widget.outstanding.toNaira})',
                  style: GoogleFonts.spaceGrotesk(fontSize: 13),
                ),
              ),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _noteController,
              decoration: const InputDecoration(
                labelText: 'Note (optional)',
                prefixIcon: Icon(Icons.notes_outlined),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: _isSubmitting ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryTeal,
                ),
                child: _isSubmitting
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : Text(
                        'Confirm Payment',
                        style: GoogleFonts.spaceGrotesk(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}