import 'package:bizledger/shared/widgets/private_amount.dart';
import 'package:bizledger/features/debts/screens/add_debt_screen.dart';
import 'package:bizledger/features/debts/screens/debt_detail_screen.dart';
import 'package:bizledger/features/debts/widgets/record_payment_sheet.dart';
import 'package:bizledger/core/theme/app_theme.dart';
import 'package:bizledger/core/utils/money.dart';
import 'package:bizledger/data/local/app_database.dart';
import 'package:bizledger/features/debts/providers/debt_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:bizledger/core/utils/currency_formatter.dart';
import 'package:bizledger/shared/widgets/app_route_leading.dart';

class DebtsScreen extends ConsumerStatefulWidget {
  const DebtsScreen({super.key});

  @override
  ConsumerState<DebtsScreen> createState() => _DebtsScreenState();
}

class _DebtsScreenState extends ConsumerState<DebtsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final totalUnpaid = ref.watch(totalUnpaidAmountProvider);

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.primaryTeal,
        elevation: 0,
        leading: const AppRouteLeading(hasDrawer: true),
        title: Text(
          'Customer Debts',
          style: GoogleFonts.spaceGrotesk(color: Colors.white, fontSize: 20),
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          labelStyle: GoogleFonts.spaceGrotesk(
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
          tabs: const [
            Tab(text: 'Unpaid'),
            Tab(text: 'Paid'),
          ],
        ),
      ),
      body: Column(
        children: [
          _buildTotalBanner(totalUnpaid),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _DebtList(provider: unpaidDebtsProvider, isPaidList: false),
                _DebtList(provider: paidDebtsProvider, isPaidList: true),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddDebtScreen()),
          );
        },
        backgroundColor: AppTheme.primaryTeal,
        icon: const Icon(Icons.person_add_alt_1, color: Colors.white),
        label: Text(
          'Add Debt',
          style: GoogleFonts.spaceGrotesk(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildTotalBanner(AsyncValue<double> totalUnpaid) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: const BoxDecoration(
        color: AppTheme.primaryTeal,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: totalUnpaid.when(
        loading: () =>
            const Center(child: CircularProgressIndicator(color: Colors.white)),
        error: (e, _) => Text(
          'Could not load total',
          style: GoogleFonts.spaceGrotesk(color: Colors.white70),
        ),
        data: (total) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Total Outstanding',
              style: GoogleFonts.spaceGrotesk(
                color: Colors.white70,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 4),
            PrivateAmount(
              sigma: 12,
              child: Text(
                total.toNaira,
                style: GoogleFonts.spaceGrotesk(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DebtList extends ConsumerWidget {
  final StreamProvider<List<Debt>> provider;
  final bool isPaidList;

  const _DebtList({required this.provider, required this.isPaidList});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final debtsAsync = ref.watch(provider);

    return debtsAsync.when(
      loading: () => const Center(
        child: CircularProgressIndicator(color: AppTheme.primaryTeal),
      ),
      error: (e, _) => Center(
        child: Text(
          'Error: $e',
          style: GoogleFonts.spaceGrotesk(color: AppTheme.coral),
        ),
      ),
      data: (debts) {
        if (debts.isEmpty) {
          return _buildEmptyState(isPaidList);
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: debts.length,
          itemBuilder: (context, index) {
            return _DebtCard(debt: debts[index], isPaidList: isPaidList);
          },
        );
      },
    );
  }

  Widget _buildEmptyState(bool isPaidList) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            isPaidList ? Icons.check_circle_outline : Icons.handshake_outlined,
            size: 64,
            color: AppTheme.primaryTeal.withValues(alpha: 0.4),
          ),
          const SizedBox(height: 16),
          Text(
            isPaidList ? 'No cleared debts yet' : 'No outstanding debts',
            style: GoogleFonts.spaceGrotesk(color: Colors.grey, fontSize: 16),
          ),
        ],
      ),
    );
  }
}

class _DebtCard extends ConsumerWidget {
  final Debt debt;
  final bool isPaidList;

  const _DebtCard({required this.debt, required this.isPaidList});

  /// "The customer settled everything." One tap, no confirmation (speed
  /// matters at a busy counter), but a visible result and a way back: the
  /// snackbar's UNDO removes the payment this just wrote, which reopens the
  /// debt.
  Future<void> _settle(BuildContext context, WidgetRef ref) async {
    // Taken BEFORE awaiting: settling moves this debt to the Paid tab, which
    // removes this card from the tree, and a removed widget can no longer
    // look up its messenger or ref.
    final messenger = ScaffoldMessenger.of(context);
    final notifier = ref.read(recordDebtPaymentProvider.notifier);
    try {
      final payment = await notifier.settleDebt(debt.id);
      if (payment == null) return; // nothing was owed (e.g. a double tap)
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              '${debt.customerName} marked as paid (${payment.amount.toNaira})',
            ),
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 6),
            action: SnackBarAction(
              label: 'UNDO',
              onPressed: () => notifier.deletePayment(payment.id),
            ),
          ),
        );
    } catch (error) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('Could not mark as paid: $error'),
            backgroundColor: AppTheme.coral,
            behavior: SnackBarBehavior.floating,
          ),
        );
    }
  }

  /// Runs BEFORE the card slides away. A debt with payments must not be
  /// deleted, and by the time Dismissible's onDismissed fires the card is
  /// already gone, so the check has to happen here.
  Future<bool> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final hasPayments = await ref
        .read(debtRepositoryProvider)
        .hasPayments(debt.id);
    if (!context.mounted) return false;

    if (hasPayments) {
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            'Can\'t delete this debt',
            style: GoogleFonts.spaceGrotesk(),
          ),
          content: Text(
            '${debt.customerName} has payments recorded against this debt, '
            'and deleting it would erase that history.\n\n'
            'Once a debt is fully paid it stays in the Paid tab as your record.',
            style: GoogleFonts.spaceGrotesk(),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(
                'OK',
                style: GoogleFonts.spaceGrotesk(color: AppTheme.primaryTeal),
              ),
            ),
          ],
        ),
      );
      return false;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Delete Debt?', style: GoogleFonts.spaceGrotesk()),
        content: Text(
          'This will permanently remove ${debt.customerName}\'s debt record. '
          'If it came from a credit sale, the sale itself stays in your '
          'sales and revenue.',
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
              'Delete',
              style: GoogleFonts.spaceGrotesk(color: AppTheme.coral),
            ),
          ),
        ],
      ),
    );
    return confirmed ?? false;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dateFormat = DateFormat('MMM d, yyyy');

    // What has been paid so far, from the single all-payments stream. While
    // it is still loading we read it as nothing paid yet.
    final paidKobo = ref.watch(paidKoboByDebtProvider).valueOrNull?[debt.id] ?? 0;
    final owedKobo = Money.toKobo(debt.amount);
    final outstandingKobo = owedKobo - paidKobo < 0 ? 0 : owedKobo - paidKobo;
    final isPartPaid = !isPaidList && paidKobo > 0 && owedKobo > 0;

    return Dismissible(
      key: Key(debt.id.toString()),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: AppTheme.coral,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete, color: Colors.white, size: 28),
      ),
      confirmDismiss: (direction) => _confirmDelete(context, ref),
      onDismissed: (direction) {
        ref.read(addDebtNotifierProvider.notifier).deleteDebt(debt.id);
      },
      child: GestureDetector(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => DebtDetailScreen(debt: debt)),
        ),
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: AppTheme.softTeal,
                    child: Text(
                      debt.customerName[0].toUpperCase(),
                      style: GoogleFonts.spaceGrotesk(
                        color: AppTheme.primaryTeal,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          debt.customerName,
                          style: GoogleFonts.spaceGrotesk(
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                          ),
                        ),
                        Text(
                          debt.description,
                          style: GoogleFonts.spaceGrotesk(
                            color: Colors.grey,
                            fontSize: 12,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      // Unpaid debts show what is STILL OWED; settled debts
                      // show what was paid in total.
                      PrivateAmount(
                        child: Text(
                          (isPaidList
                                  ? debt.amount
                                  : Money.fromKobo(outstandingKobo))
                              .toNaira,
                          style: GoogleFonts.spaceGrotesk(
                            color: isPaidList ? Colors.green : AppTheme.coral,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      if (isPartPaid)
                        PrivateAmount(
                          child: Text(
                            'of ${debt.amount.toNaira}',
                            style: GoogleFonts.spaceGrotesk(
                              color: Colors.grey,
                              fontSize: 11,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
              if (isPartPaid) ...[
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: (paidKobo / owedKobo).clamp(0.0, 1.0).toDouble(),
                    minHeight: 6,
                    backgroundColor: AppTheme.softTeal,
                    color: AppTheme.primaryTeal,
                  ),
                ),
                const SizedBox(height: 4),
                PrivateAmount(
                  child: Text(
                    '${Money.fromKobo(paidKobo).toNaira} paid so far',
                    style: GoogleFonts.spaceGrotesk(
                      color: AppTheme.primaryTeal,
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(
                    Icons.calendar_today,
                    size: 12,
                    color: Colors.grey.shade400,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Added: ${dateFormat.format(debt.dateCreated)}',
                    style: GoogleFonts.spaceGrotesk(
                      fontSize: 11,
                      color: Colors.grey.shade400,
                    ),
                  ),
                  if (debt.dateDue != null) ...[
                    const SizedBox(width: 12),
                    Icon(
                      Icons.timer_outlined,
                      size: 12,
                      color: Colors.orange.shade300,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Due: ${dateFormat.format(debt.dateDue!)}',
                      style: GoogleFonts.spaceGrotesk(
                        fontSize: 11,
                        color: Colors.orange.shade400,
                      ),
                    ),
                  ],
                ],
              ),
              if (!isPaidList) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: outstandingKobo > 0
                            ? () => showRecordPaymentSheet(
                                context,
                                debt: debt,
                                outstanding: Money.fromKobo(outstandingKobo),
                              )
                            : null,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppTheme.primaryTeal,
                          side: const BorderSide(color: AppTheme.primaryTeal),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                        ),
                        icon: const Icon(Icons.payments_outlined, size: 16),
                        label: Text(
                          'Part payment',
                          style: GoogleFonts.spaceGrotesk(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _settle(context, ref),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryTeal,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                        ),
                        icon: const Icon(
                          Icons.check,
                          color: Colors.white,
                          size: 16,
                        ),
                        label: Text(
                          'Mark as Paid',
                          style: GoogleFonts.spaceGrotesk(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
              if (isPaidList && debt.datePaid != null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(
                      Icons.check_circle,
                      size: 12,
                      color: Colors.green,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Paid on ${dateFormat.format(debt.datePaid!)}',
                      style: GoogleFonts.spaceGrotesk(
                        fontSize: 11,
                        color: Colors.green,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}