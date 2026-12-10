import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

/// The centralized BizLedger type scale.
abstract final class AppTypography {
  static TextTheme textTheme({Color color = const Color(0xFF1F2933)}) {
    final base = GoogleFonts.spaceGroteskTextTheme();

    return base.copyWith(
      displayLarge: GoogleFonts.spaceGrotesk(
        fontSize: 40,
        height: 48 / 40,
        fontWeight: FontWeight.bold,
        color: color,
      ),
      headlineLarge: GoogleFonts.spaceGrotesk(
        fontSize: 32,
        height: 40 / 32,
        fontWeight: FontWeight.bold,
        color: color,
      ),
      headlineMedium: GoogleFonts.spaceGrotesk(
        fontSize: 24,
        height: 32 / 24,
        fontWeight: FontWeight.bold,
        color: color,
      ),
      headlineSmall: GoogleFonts.spaceGrotesk(
        fontSize: 20,
        height: 28 / 20,
        fontWeight: FontWeight.w500,
        color: color,
      ),
      bodyLarge: GoogleFonts.spaceGrotesk(
        fontSize: 16,
        height: 24 / 16,
        fontWeight: FontWeight.w400,
        color: color,
      ),
      bodyMedium: GoogleFonts.spaceGrotesk(
        fontSize: 14,
        height: 20 / 14,
        fontWeight: FontWeight.w400,
        color: color,
      ),
      bodySmall: GoogleFonts.spaceGrotesk(
        fontSize: 12,
        height: 16 / 12,
        fontWeight: FontWeight.w500,
        color: color,
      ),
      labelLarge: GoogleFonts.spaceGrotesk(
        fontSize: 16,
        height: 24 / 16,
        fontWeight: FontWeight.w500,
        color: color,
      ),
      labelMedium: GoogleFonts.spaceGrotesk(
        fontSize: 14,
        height: 20 / 14,
        fontWeight: FontWeight.w500,
        color: color,
      ),
      labelSmall: GoogleFonts.spaceGrotesk(
        fontSize: 12,
        height: 16 / 12,
        fontWeight: FontWeight.w500,
        color: color,
      ),
    );
  }
}
