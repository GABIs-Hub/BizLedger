import 'package:bizledger/features/debts/screens/add_debt_screen.dart';
import 'package:bizledger/features/debts/screens/debt_detail_screen.dart';
import 'package:bizledger/core/theme/app_theme.dart';
import 'package:bizledger/data/local/app_database.dart';
import 'package:bizledger/features/debts/providers/debt_provider.dart';
import 'package:flutter/material.dart';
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
            Text(
              total.toNaira,
              style: GoogleFonts.spaceGrotesk(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.bold,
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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(addDebtNotifierProvider.notifier);
    final dateFormat = DateFormat('MMM d, yyyy');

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
      confirmDismiss: (direction) async {
        return await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: Text('Delete Debt?', style: GoogleFonts.spaceGrotesk()),
            content: Text(
              'This will permanently remove ${debt.customerName}\'s debt record.',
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
      },
      onDismissed: (direction) {
        notifier.deleteDebt(debt.id);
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
                  Text(
                    debt.amount.toNaira,
                    style: GoogleFonts.spaceGrotesk(
                      color: isPaidList ? Colors.green : AppTheme.coral,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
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
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => ref
                        .read(recordDebtPaymentProvider.notifier)
                        .settleDebt(debt.id),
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
