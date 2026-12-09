import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:bizledger/shared/widgets/private_amount.dart';
import 'package:bizledger/core/theme/app_theme.dart';
import 'package:bizledger/core/providers/settings_provider.dart';
import 'package:bizledger/core/utils/currency_formatter.dart';
import 'package:bizledger/shared/widgets/app_route_leading.dart';
import 'package:bizledger/shared/providers/navigation_provider.dart';
import 'package:bizledger/data/local/app_database.dart';
import 'package:bizledger/features/dashboard/providers/dashboard_providers.dart';
import 'package:bizledger/features/debts/screens/debts_screen.dart';
import 'package:bizledger/core/providers/today_provider.dart';
import 'package:bizledger/features/sales/providers/sale_providers.dart';
import 'package:bizledger/features/products/providers/product_providers.dart';
import 'package:bizledger/features/debts/providers/debt_provider.dart';
// import 'package:bizledger/features/reports/providers/report_providers.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final businessName = ref.watch(businessNameProvider);
    final lowStockCountAsync = ref.watch(lowStockCountProvider);

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: RefreshIndicator(
        color: AppTheme.primaryTeal,
        onRefresh: () async {
          // Invalidating a stream provider tears down and re-subscribes
          // its underlying Drift .watch() query. Correctness doesn't
          // depend on this (the streams already push updates on their
          // own) — this exists purely so the pull gesture visibly "does
          // something" for users who expect that affordance.
          // Re-reads the clock first: if the day changed while the app was
          // open, every "today" provider below moves to the new day.
          ref.invalidate(todayRangeProvider);
          ref.invalidate(todaysSalesProvider);
          ref.invalidate(todaysExpensesProvider);
          ref.invalidate(unpaidDebtsProvider);
          ref.invalidate(lowStockProductsProvider);
        },
        child: CustomScrollView(
          slivers: [
            // Collapsing teal-gradient header, matching the design system's
            // "Gradient Use: Allowed only on the Primary Teal for dashboards" rule.
            SliverAppBar(
              expandedHeight: 160,
              pinned: true,
              backgroundColor: AppTheme.primaryTeal,
              // Explicit: Flutter only adds a menu button automatically when
              // THIS screen's Scaffold has a drawer, and the shell owns it now.
              leading: const AppRouteLeading(hasDrawer: true),
              actions: const [PrivacyToggleButton()],
              flexibleSpace: FlexibleSpaceBar(
                // Leave room for the drawer button when the app bar
                // collapses. The title remains left-aligned while keeping
                // its first glyph clear of the leading icon.
                titlePadding: const EdgeInsetsDirectional.only(
                  start: 72,
                  bottom: 16,
                ),
                title: Text(
                  businessName,
                  style: AppTheme.brandFont(fontSize: 18, color: Colors.white),
                ),
                background: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [AppTheme.primaryTeal, AppTheme.darkTeal],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                ),
              ),
            ),

            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Low-stock alert banner — same visual pattern as ProductsScreen,
                    // so a user recognizes it instantly on either screen.
                    lowStockCountAsync.when(
                      loading: () => const SizedBox.shrink(),
                      error: (_, __) => const SizedBox.shrink(),
                      data: (count) => count > 0
                          ? _LowStockBanner(count: count)
                          : const SizedBox.shrink(),
                    ),

                    Text(
                      'Today\'s Overview',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 12),

                    // 2x2 KPI grid per the UI/UX spec.
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 1.4,
                      children: [
                        _StatCard<double>(
                          label: "Today's Revenue",
                          icon: Icons.trending_up,
                          color: AppTheme.primaryTeal,
                          value: ref.watch(todaysRevenueProvider),
                          formatter: (v) => v.toNaira,
                          isPrivate: true,
                        ),
                        _StatCard<int>(
                          label: "Today's Sales",
                          icon: Icons.receipt_long_outlined,
                          color: AppTheme.skyBlue,
                          value: ref.watch(todaysSalesCountProvider),
                          formatter: (v) => v.toString(),
                        ),
                        _StatCard<double>(
                          label: "Today's Profit",
                          icon: Icons.savings_outlined,
                          color: AppTheme.darkTeal,
                          value: ref.watch(todaysProfitProvider),
                          formatter: (v) => v.toNaira,
                          isPrivate: true,
                        ),
                        _StatCard<double>(
                          label: 'Outstanding Debt',
                          icon: Icons.credit_card_outlined,
                          color: AppTheme.gold,
                          value: ref.watch(totalOutstandingDebtProvider),
                          formatter: (v) => v.toNaira,
                          isPrivate: true,
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),
                    _SectionHeader(
                      title: 'Recent Sales',
                      onSeeAll: () =>
                          ref.read(selectedTabIndexProvider.notifier).state = 0,
                    ),
                    const SizedBox(height: 8),
                    Consumer(
                      builder: (context, ref, _) {
                        final recentSalesAsync = ref.watch(
                          recentSalesForDashboardProvider,
                        );
                        return recentSalesAsync.when(
                          loading: () => const Padding(
                            padding: EdgeInsets.symmetric(vertical: 24),
                            child: Center(
                              child: CircularProgressIndicator(
                                color: AppTheme.primaryTeal,
                              ),
                            ),
                          ),
                          error: (e, _) => Text(
                            'Could not load recent sales',
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(color: AppTheme.coral),
                          ),
                          data: (sales) => sales.isEmpty
                              ? _EmptyRow(text: 'No sales recorded yet')
                              : Column(
                                  children: sales
                                      .map((s) => _RecentSaleTile(sale: s))
                                      .toList(),
                                ),
                        );
                      },
                    ),

                    const SizedBox(height: 24),
                    _SectionHeader(
                      title: 'Outstanding Debts',
                      onSeeAll: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const DebtsScreen()),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Consumer(
                      builder: (context, ref, _) {
                        final recentDebtsAsync = ref.watch(
                          recentDebtsForDashboardProvider,
                        );
                        return recentDebtsAsync.when(
                          loading: () => const Padding(
                            padding: EdgeInsets.symmetric(vertical: 24),
                            child: Center(
                              child: CircularProgressIndicator(
                                color: AppTheme.primaryTeal,
                              ),
                            ),
                          ),
                          error: (e, _) => Text(
                            'Could not load debts',
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(color: AppTheme.coral),
                          ),
                          data: (debts) => debts.isEmpty
                              ? _EmptyRow(text: 'No outstanding debts 🎉')
                              : Column(
                                  children: debts
                                      .map((d) => _RecentDebtTile(debt: d))
                                      .toList(),
                                ),
                        );
                      },
                    ),

                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A single KPI card. Generic over [T] so the same widget renders
/// currency values (double) and count values (int) without duplicating
/// the loading/error/data scaffolding for each.
class _StatCard<T> extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final AsyncValue<T> value;
  final String Function(T) formatter;

  /// True for the cards that show money, which privacy mode blurs. The
  /// sales COUNT is a tally, not money, so it stays readable.
  final bool isPrivate;

  const _StatCard({
    required this.label,
    required this.icon,
    required this.color,
    required this.value,
    required this.formatter,
    this.isPrivate = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryText.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const Spacer(),
          value.when(
            loading: () => SizedBox(
              height: 22,
              width: 22,
              child: CircularProgressIndicator(strokeWidth: 2, color: color),
            ),
            error: (_, __) => const Icon(
              Icons.error_outline,
              color: AppTheme.coral,
              size: 20,
            ),
            data: (v) {
              final figure = Text(
                formatter(v),
                style: Theme.of(
                  context,
                ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              );
              return isPrivate
                  ? PrivateAmount(sigma: 10, child: figure)
                  : figure;
            },
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: AppTheme.secondaryText),
          ),
        ],
      ),
    );
  }
}

class _LowStockBanner extends StatelessWidget {
  final int count;
  const _LowStockBanner({required this.count});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppTheme.coral.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.coral.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          const Icon(Icons.warning_amber_rounded, color: AppTheme.coral),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              '$count ${count == 1 ? "product is" : "products are"} running low on stock',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppTheme.coral,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback onSeeAll;
  const _SectionHeader({required this.title, required this.onSeeAll});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: Theme.of(context).textTheme.headlineSmall),
        TextButton(onPressed: onSeeAll, child: const Text('See all')),
      ],
    );
  }
}

class _EmptyRow extends StatelessWidget {
  final String text;
  const _EmptyRow({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Text(
        text,
        style: Theme.of(
          context,
        ).textTheme.bodyMedium?.copyWith(color: AppTheme.secondaryText),
      ),
    );
  }
}

class _RecentSaleTile extends StatelessWidget {
  final Sale sale;
  const _RecentSaleTile({required this.sale});

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('MMM dd, hh:mm a');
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
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppTheme.primaryTeal.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.receipt_long_outlined,
              color: AppTheme.primaryTeal,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PrivateAmount(
                  child: Text(
                    sale.total.toNaira,
                    style: Theme.of(
                      context,
                    ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
                  ),
                ),
                Text(
                  dateFormat.format(sale.date),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppTheme.secondaryText,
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

class _RecentDebtTile extends StatelessWidget {
  final Debt debt;
  const _RecentDebtTile({required this.debt});

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('MMM dd, yyyy');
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
          PrivateAmount(
            child: Text(
              debt.amount.toNaira,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppTheme.coral,
              ),
            ),
          ),
        ],
      ),
    );
  }
}