import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';
import 'app_spacing.dart';
import 'app_typography.dart';

/// Application-wide Material theme and backwards-compatible color aliases.
///
/// New UI should use [AppColors], [AppSpacing], and [AppTypography] directly.
/// The aliases remain temporarily so existing feature screens can migrate
/// incrementally without a large, risky visual rewrite.
abstract final class AppTheme {
  // Compatibility aliases for existing feature screens.
  static const primaryTeal = AppColors.teal500;
  static const darkTeal = AppColors.teal600;
  static const softTeal = AppColors.softTeal;
  static const gold = Color(0xFFF4C430);
  static const coral = AppColors.coral500;
  static const skyBlue = Color(0xFF4D96FF);
  static const background = AppColors.surfaceSubtle;
  static const white = AppColors.surfaceBase;
  static const primaryText = AppColors.textPrimary;
  static const secondaryText = AppColors.textSecondary;
  static const border = AppColors.borderDefault;

  static TextStyle brandFont({
    double fontSize = 24,
    FontWeight fontWeight = FontWeight.bold,
    Color color = white,
  }) {
    return GoogleFonts.spaceGrotesk(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
    );
  }

  static final lightTheme = ThemeData(
    useMaterial3: true,
    colorScheme: const ColorScheme.light(
      primary: AppColors.actionPrimary,
      secondary: AppColors.actionPrimaryPressed,
      error: AppColors.actionDanger,
      surface: AppColors.surfaceBase,
      onPrimary: AppColors.surfaceBase,
      onSecondary: AppColors.surfaceBase,
      onSurface: AppColors.textPrimary,
    ),
    scaffoldBackgroundColor: AppColors.surfaceSubtle,
    textTheme: AppTypography.textTheme(),
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.actionPrimary,
      foregroundColor: AppColors.surfaceBase,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: GoogleFonts.spaceGrotesk(
        fontSize: 20,
        height: 28 / 20,
        fontWeight: FontWeight.w500,
        color: AppColors.surfaceBase,
      ),
    ),
    cardTheme: const CardThemeData(
      color: AppColors.surfaceBase,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
      shadowColor: Color(0x0D1F2933),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.actionPrimary,
        foregroundColor: AppColors.surfaceBase,
        elevation: 0,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.space24,
          vertical: AppSpacing.space16,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: GoogleFonts.spaceGrotesk(
          fontSize: 16,
          height: 24 / 16,
          fontWeight: FontWeight.w500,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.actionPrimary,
        side: const BorderSide(color: AppColors.actionPrimary, width: 2),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.space24,
          vertical: AppSpacing.space16,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: GoogleFonts.spaceGrotesk(
          fontSize: 16,
          height: 24 / 16,
          fontWeight: FontWeight.w500,
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surfaceBase,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.borderDefault),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.borderDefault),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.actionPrimary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.actionDanger, width: 2),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.actionDanger, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.space16,
        vertical: AppSpacing.space16,
      ),
      labelStyle: GoogleFonts.spaceGrotesk(
        color: AppColors.textSecondary,
        fontSize: 14,
        height: 20 / 14,
      ),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: AppColors.actionPrimary,
      foregroundColor: AppColors.surfaceBase,
      elevation: 0,
    ),
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: AppColors.surfaceBase,
      selectedItemColor: AppColors.actionPrimary,
      unselectedItemColor: AppColors.textSecondary,
      selectedLabelStyle: GoogleFonts.spaceGrotesk(
        fontSize: 12,
        height: 16 / 12,
        fontWeight: FontWeight.w500,
      ),
      unselectedLabelStyle: GoogleFonts.spaceGrotesk(
        fontSize: 12,
        height: 16 / 12,
        fontWeight: FontWeight.w400,
      ),
      type: BottomNavigationBarType.fixed,
      elevation: 0,
    ),
  );

  static final darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: const ColorScheme.dark(
      primary: Color(0xFF5EEAD4),
      secondary: Color(0xFFF8D66D),
      error: Color(0xFFFF8A8A),
      surface: Color(0xFF142321),
      onPrimary: Color(0xFF062E2C),
      onSecondary: Color(0xFF2B2100),
      onSurface: Color(0xFFE7F1F0),
    ).copyWith(
      onSurfaceVariant: Color(0xFFB7C8C6),
    ),
    scaffoldBackgroundColor: const Color(0xFF0B1212),
    textTheme: AppTypography.textTheme(color: const Color(0xFFE7F1F0)),
    appBarTheme: AppBarTheme(
      backgroundColor: const Color(0xFF102522),
      foregroundColor: const Color(0xFFE7F1F0),
      elevation: 0,
      titleTextStyle: GoogleFonts.spaceGrotesk(
        fontSize: 20,
        height: 28 / 20,
        fontWeight: FontWeight.w500,
        color: const Color(0xFFE7F1F0),
      ),
    ),
    cardTheme: const CardThemeData(
      color: Color(0xFF142321),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: Color(0xFF101918),
      selectedItemColor: Color(0xFF5EEAD4),
      unselectedItemColor: Color(0xFFB7C8C6),
      type: BottomNavigationBarType.fixed,
      elevation: 0,
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: Color(0xFF5EEAD4),
      foregroundColor: Color(0xFF062E2C),
      elevation: 0,
    ),
  );
}
