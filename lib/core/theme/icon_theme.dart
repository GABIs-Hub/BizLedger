import 'package:material_ui/material_ui.dart';

/// Semantic colors for BizLedger icons. Use these roles instead of hard-coded
/// light-theme colors so icons remain legible in dark and custom themes.
class BizLedgerIconColors {
  const BizLedgerIconColors._();

  static Color primary(BuildContext context) =>
      Theme.of(context).colorScheme.primary;
  static Color secondary(BuildContext context) =>
      Theme.of(context).colorScheme.secondary;
  static Color content(BuildContext context) =>
      Theme.of(context).colorScheme.onSurface;
  static Color muted(BuildContext context) =>
      Theme.of(context).colorScheme.onSurfaceVariant;
  static Color danger(BuildContext context) =>
      Theme.of(context).colorScheme.error;
}
