import 'package:bizledger/shared/widgets/private_amount.dart';
import 'package:bizledger/core/theme/app_theme.dart';
import 'package:bizledger/core/utils/currency_formatter.dart';
import 'package:bizledger/data/local/app_database.dart';
import 'package:bizledger/features/debts/providers/debt_provider.dart';
import 'package:bizledger/features/debts/widgets/record_payment_sheet.dart';
import 'package:material_ui/material_ui.dart';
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
                  // Extra bottom room so the floating "Record Payment"
                  // button never covers the last payment in the list.
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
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
                onPressed: () => showRecordPaymentSheet(
                  context,
                  debt: debt,
                  outstanding: outstanding,
                ),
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
          PrivateAmount(
            child: Text(
              debt.amount.toNaira,
              style: GoogleFonts.spaceGrotesk(
                color: Colors.white70,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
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
            data: (v) => Row(
              children: [
                PrivateAmount(
                  sigma: 12,
                  child: Text(
                    v.toNaira,
                    style: GoogleFonts.spaceGrotesk(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                if (v == 0) ...[
                  const SizedBox(width: 12),
                  const Icon(Icons.check_circle, color: Colors.white, size: 20),
                  const SizedBox(width: 4),
                  Text(
                    'Paid in full',
                    style: GoogleFonts.spaceGrotesk(
                      color: Colors.white70,
                      fontSize: 13,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PaymentTile extends ConsumerWidget {
  final DebtPayment payment;
  const _PaymentTile({required this.payment});

  /// Asks first: a payment is a financial record, and removing one puts the
  /// amount back onto what the customer owes (and reopens a settled debt).
  Future<void> _confirmRemove(BuildContext context, WidgetRef ref) async {
    final notifier = ref.read(recordDebtPaymentProvider.notifier);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Remove this payment?', style: GoogleFonts.spaceGrotesk()),
        content: Text(
          'The ${payment.amount.toNaira} payment will be deleted and the '
          'balance owed will go back up.',
          style: GoogleFonts.spaceGrotesk(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(
              'Cancel',
              style: GoogleFonts.spaceGrotesk(color: Colors.grey),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              'Remove',
              style: GoogleFonts.spaceGrotesk(color: AppTheme.coral),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true) await notifier.deletePayment(payment.id);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
                PrivateAmount(
                  child: Text(
                    payment.amount.toNaira,
                    style: GoogleFonts.spaceGrotesk(fontWeight: FontWeight.w600),
                  ),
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
          IconButton(
            tooltip: 'Remove payment',
            icon: Icon(Icons.delete_outline, color: Colors.grey.shade500),
            onPressed: () => _confirmRemove(context, ref),
          ),
        ],
      ),
    );
  }
}