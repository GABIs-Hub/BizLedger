import 'package:bizledger/core/utils/number_input.dart';
import 'package:bizledger/core/utils/thousands_input_formatter.dart';
import 'package:bizledger/core/utils/money.dart';
import 'package:bizledger/core/theme/app_theme.dart';
import 'package:bizledger/core/utils/currency_formatter.dart';
import 'package:bizledger/data/local/app_database.dart';
import 'package:bizledger/features/debts/providers/debt_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:bizledger/shared/widgets/app_route_leading.dart';

/// Shows one debt's full payment trail — the thing your schema comment
/// on DebtPayments explicitly said mattered ("paid ₦2,000 on the 10th,
/// ₦1,000 on the 15th"). Until now that trail existed in the database
/// but had no screen surfacing it; this is that screen.
class DebtDetailScreen extends ConsumerWidget {
  final Debt debt;
  const DebtDetailScreen({super.key, required this.debt});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // .family providers key their cache by the argument passed in.
    // Debt is a Drift-generated data class with value-based `==`
    // (two Debts with identical fields are equal), so passing this
    // same `debt` object on every rebuild reuses the cached stream
    // rather than opening a fresh subscription each time.
    final outstandingAsync = ref.watch(outstandingBalanceProvider(debt));
    final paymentsAsync = ref.watch(debtPaymentsProvider(debt.id));

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.primaryTeal,
        elevation: 0,
        leading: const AppRouteLeading(),
        title: Text(
          debt.customerName,
          style: GoogleFonts.spaceGrotesk(color: Colors.white, fontSize: 20),
        ),
      ),
      body: Column(
        children: [
          _BalanceBanner(debt: debt, outstandingAsync: outstandingAsync),
          Expanded(
            child: paymentsAsync.when(
              loading: () => const Center(
                child: CircularProgressIndicator(color: AppTheme.primaryTeal),
              ),
              error: (e, _) => Center(
                child: Text(
                  'Could not load payments: $e',
                  style: GoogleFonts.spaceGrotesk(color: AppTheme.coral),
                ),
              ),
              data: (payments) {
                if (payments.isEmpty) {
                  return Center(
                    child: Text(
                      'No payments recorded yet',
                      style: GoogleFonts.spaceGrotesk(color: Colors.grey),
                    ),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: payments.length,
                  itemBuilder: (context, index) =>
                      _PaymentTile(payment: payments[index]),
                );
              },
            ),
          ),
        ],
      ),
      // The FAB only shows while there's still money owed — once
      // `outstanding` hits 0, DebtPaymentRepository.recordPayment()
      // has already flipped `isPaid`, so offering another "Record
      // Payment" action here would be a dead end anyway.
      floatingActionButton: outstandingAsync.maybeWhen(
        data: (outstanding) => outstanding > 0
            ? FloatingActionButton.extended(
          onPressed: () => _showRecordPaymentSheet(context, outstanding),
          backgroundColor: AppTheme.primaryTeal,
          icon: const Icon(Icons.add, color: Colors.white),
          label: Text(
            'Record Payment',
            style: GoogleFonts.spaceGrotesk(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        )
            : null,
        orElse: () => null,
      ),
    );
  }

  void _showRecordPaymentSheet(BuildContext context, double outstanding) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true, // lets the sheet grow above the keyboard
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _RecordPaymentSheet(debt: debt, outstanding: outstanding),
    );
  }
}

class _BalanceBanner extends StatelessWidget {
  final Debt debt;
  final AsyncValue<double> outstandingAsync;
  const _BalanceBanner({required this.debt, required this.outstandingAsync});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: AppTheme.primaryTeal,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Original Debt',
            style: GoogleFonts.spaceGrotesk(
              color: Colors.white70,
              fontSize: 13,
            ),
          ),
          Text(
            debt.amount.toNaira,
            style: GoogleFonts.spaceGrotesk(
              color: Colors.white70,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Outstanding Balance',
            style: GoogleFonts.spaceGrotesk(
              color: Colors.white70,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 2),
          outstandingAsync.when(
            loading: () => const SizedBox(
              height: 32,
              width: 32,
              child: CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 2,
              ),
            ),
            error: (_, __) => Text(
              '—',
              style: GoogleFonts.spaceGrotesk(
                color: Colors.white,
                fontSize: 28,
              ),
            ),
            data: (v) => Text(
              v.toNaira,
              style: GoogleFonts.spaceGrotesk(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PaymentTile extends StatelessWidget {
  final DebtPayment payment;
  const _PaymentTile({required this.payment});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppTheme.softTeal,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.check, color: AppTheme.primaryTeal),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  payment.amount.toNaira,
                  style: GoogleFonts.spaceGrotesk(fontWeight: FontWeight.w600),
                ),
                Text(
                  DateFormat('MMM d, yyyy · hh:mm a').format(payment.date),
                  style: GoogleFonts.spaceGrotesk(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
                if (payment.note != null && payment.note!.trim().isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      payment.note!,
                      style: GoogleFonts.spaceGrotesk(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RecordPaymentSheet extends ConsumerStatefulWidget {
  final Debt debt;
  final double outstanding;
  const _RecordPaymentSheet({required this.debt, required this.outstanding});

  @override
  ConsumerState<_RecordPaymentSheet> createState() =>
      _RecordPaymentSheetState();
}

class _RecordPaymentSheetState extends ConsumerState<_RecordPaymentSheet> {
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

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSubmitting = true);

    await ref
        .read(recordDebtPaymentProvider.notifier)
        .recordPayment(
      debtId: widget.debt.id,
      amount: NumberInput.parseAmount(_amountController.text.trim()),
      note: _noteController.text.trim().isEmpty
          ? null
          : _noteController.text.trim(),
    );

    if (!mounted) return;

    // Same "check state after the async guard resolved" pattern your
    // AddDebtScreen already uses for addDebtNotifierProvider — reading
    // the notifier's state right after awaiting the call tells us
    // whether AsyncValue.guard caught an error or the write actually
    // succeeded, without the notifier needing to expose anything extra.
    final state = ref.read(recordDebtPaymentProvider);
    state.whenOrNull(
      error: (e, _) {
        setState(() => _isSubmitting = false);
        ScaffoldMessenger.of(context).showSnackBar(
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
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      // Pushes the sheet's bottom edge above the keyboard when it's
      // open — without this, the last field/button would sit hidden
      // underneath the keyboard on smaller screens.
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
              'Outstanding: ${widget.outstanding.toNaira}',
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
                // certainly a typo — better to catch it here than let
                // the outstanding balance go negative silently.
                if (Money.toKobo(parsed) > Money.toKobo(widget.outstanding)) {
                  return 'Cannot exceed the outstanding balance';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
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