import 'package:material_ui/material_ui.dart';

/// Primitive and semantic colors for the BizLedger design system.
///
/// The current primitive values retain the application's existing brand
/// palette. They are intentionally centralized so the resolved Figma values
/// can replace them in one place when the Figma variables are available.
abstract final class AppColors {
  // Primitive brand tokens.
  static const teal500 = Color(0xFF0FB9B1);
  static const teal600 = Color(0xFF0A7C78);
  static const teal700 = Color(0xFF0A7C78);
  static const coral500 = Color(0xFFFF6B6B);
  static const coral600 = Color(0xFFFF6B6B);

  // Primitive neutral tokens.
  static const ink900 = Color(0xFF1F2933);
  static const ink700 = Color(0xFF6B7280);
  static const neutral100 = Color(0xFFF9FAFB);
  static const neutral0 = Color(0xFFFFFFFF);
  static const borderSubtle = Color(0xFFE5E7EB);
  static const softTeal = Color(0xFFE6F7F6);

  // Semantic tokens.
  static const actionPrimary = teal500;
  static const actionPrimaryPressed = teal600;
  static const actionDanger = coral500;
  static const actionDangerPressed = coral600;
  static const surfaceBase = neutral0;
  static const surfaceSubtle = neutral100;
  static const textPrimary = ink900;
  static const textSecondary = ink700;
  static const borderDefault = borderSubtle;
}
