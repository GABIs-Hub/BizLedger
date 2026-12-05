import 'package:bizledger/core/theme/icon_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Product-level icon roles. Keeping the mapping in one place makes it
/// possible to replace individual glyphs with the final Figma vector exports
/// without changing feature screens.
enum BizLedgerIconName {
  sales,
  dashboard,
  profile,
  inventory,
  reports,
  expenses,
  debts,
  help,
  addSale,
  addProduct,
  addExpense,
  restock,
  profit,
  warning,
  success,
  archive,
  sync,
}

class BizLedgerIcon extends StatelessWidget {
  final BizLedgerIconName name;
  final double? size;
  final Color? color;
  final bool filled;

  const BizLedgerIcon(
    this.name, {
    super.key,
    this.size,
    this.color,
    this.filled = false,
  });

  static const _outlined = <BizLedgerIconName, IconData>{
    BizLedgerIconName.sales: Icons.receipt_long_outlined,
    BizLedgerIconName.dashboard: Icons.dashboard_outlined,
    BizLedgerIconName.profile: Icons.person_outline,
    BizLedgerIconName.inventory: Icons.inventory_2_outlined,
    BizLedgerIconName.reports: Icons.analytics_outlined,
    BizLedgerIconName.expenses: Icons.trending_down,
    BizLedgerIconName.debts: Icons.credit_card_outlined,
    BizLedgerIconName.help: Icons.help_outline,
    BizLedgerIconName.addSale: Icons.add_shopping_cart,
    BizLedgerIconName.addProduct: Icons.inventory_2_outlined,
    BizLedgerIconName.addExpense: Icons.money_off_csred_outlined,
    BizLedgerIconName.restock: Icons.add_box_outlined,
    BizLedgerIconName.profit: Icons.trending_up,
    BizLedgerIconName.warning: Icons.warning_amber_rounded,
    BizLedgerIconName.success: Icons.check_circle_outline,
    BizLedgerIconName.archive: Icons.archive_outlined,
    BizLedgerIconName.sync: Icons.sync,
  };

  static const _filled = <BizLedgerIconName, IconData>{
    BizLedgerIconName.sales: Icons.receipt_long,
    BizLedgerIconName.dashboard: Icons.dashboard,
    BizLedgerIconName.profile: Icons.person,
    BizLedgerIconName.inventory: Icons.inventory_2,
  };

  @override
  Widget build(BuildContext context) {
    return Icon(
      (filled ? _filled[name] : null) ?? _outlined[name],
      size: size,
      color: color ?? BizLedgerIconColors.content(context),
    );
  }
}
