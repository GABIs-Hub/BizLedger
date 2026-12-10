// lib/features/dashboard/widgets/recent_debt_tile.dart
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:bizledger/core/theme/app_theme.dart';
import 'package:bizledger/core/utils/currency_formatter.dart';
import 'package:bizledger/core/utils/money.dart';
import 'package:bizledger/data/local/app_database.dart';
import 'package:bizledger/features/debts/providers/debt_provider.dart';
import 'package:bizledger/shared/widgets/private_amount.dart';

/// One row of the Dashboard's "Outstanding Debts" list.
///
/// It shows what the customer STILL OWES, not what the debt started at. The
/// remaining balance comes from the same single rule ([Money.remainingKobo])
/// and the same payments stream as the debts list, so the rows can never
/// disagree with the "Outstanding Debt" total above them.
///
/// (This used to print `debt.amount`, the original figure, so a ₦5,000 debt
/// with ₦2,000 already paid still read ₦5,000 here, while the total above it
/// correctly said ₦3,000.)
class RecentDebtTile extends ConsumerWidget {
  final Debt debt;
  const RecentDebtTile({super.key, required this.debt});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dateFormat = DateFormat('MMM dd, yyyy');

    // Nothing paid yet while the payments are still loading: the tile shows
    // the full amount for that instant, then corrects itself.
    final paidKobo = ref.watch(paidKoboByDebtProvider).valueOrNull?[debt.id] ?? 0;
    final remaining = Money.fromKobo(Money.remainingKobo(debt.amount, paidKobo));
    final isPartPaid = paidKobo > 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryText.withValues(alpha: 0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: AppTheme.softTeal,
            child: Text(
              debt.customerName[0].toUpperCase(),
              style: const TextStyle(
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
                  style: Theme.of(
                    context,
                  ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
                ),
                Text(
                  'Added ${dateFormat.format(debt.dateCreated)}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppTheme.secondaryText,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              PrivateAmount(
                child: Text(
                  remaining.toNaira,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.coral,
                  ),
                ),
              ),
              // Part-paid debts also say what they started at, so the drop
              // from the original figure is visible, not a mystery.
              if (isPartPaid)
                PrivateAmount(
                  child: Text(
                    'of ${debt.amount.toNaira}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppTheme.secondaryText,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}