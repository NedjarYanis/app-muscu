import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Typography tokens aligned with DESIGN.md V2 ("Plus Jakarta Sans" + "Inter").
abstract final class AppTypography {
  static const List<FontFeature> _tabular = [FontFeature.tabularFigures()];

  static TextTheme textTheme() {
    final displayBase = GoogleFonts.plusJakartaSansTextTheme();
    final bodyBase = GoogleFonts.interTextTheme();

    return bodyBase.copyWith(
      displayLarge: displayBase.displayLarge?.copyWith(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        height: 1.12,
        letterSpacing: -0.64,
        color: AppColors.inkPrimary,
      ),
      headlineLarge: displayBase.headlineLarge?.copyWith(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        height: 1.12,
        letterSpacing: -0.56,
        color: AppColors.inkPrimary,
      ),
      headlineMedium: displayBase.headlineMedium?.copyWith(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        height: 1.15,
        letterSpacing: -0.48,
        color: AppColors.inkPrimary,
      ),
      titleLarge: displayBase.titleLarge?.copyWith(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        height: 1.2,
        letterSpacing: -0.3,
        color: AppColors.inkPrimary,
      ),
      titleMedium: bodyBase.titleMedium?.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        height: 1.3,
        letterSpacing: -0.16,
        color: AppColors.inkPrimary,
      ),
      titleSmall: bodyBase.titleSmall?.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 1.3,
        letterSpacing: -0.14,
        color: AppColors.inkPrimary,
      ),
      bodyLarge: bodyBase.bodyLarge?.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 1.5,
        letterSpacing: -0.16,
        color: AppColors.inkPrimary,
      ),
      bodyMedium: bodyBase.bodyMedium?.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.45,
        letterSpacing: -0.14,
        color: AppColors.inkSecondary,
      ),
      bodySmall: bodyBase.bodySmall?.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        height: 1.35,
        color: AppColors.inkSecondary,
      ),
      labelLarge: bodyBase.labelLarge?.copyWith(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        height: 1.2,
        letterSpacing: -0.15,
        color: AppColors.inkPrimary,
      ),
      labelMedium: bodyBase.labelMedium?.copyWith(
        fontSize: 13,
        fontWeight: FontWeight.w500,
        height: 1.2,
        color: AppColors.inkSecondary,
      ),
      labelSmall: bodyBase.labelSmall?.copyWith(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        height: 1.2,
        color: AppColors.inkMutedText,
      ),
    );
  }

  /// Tabular numeric style for weights, timers, reps, macros, and streaks.
  static TextStyle numeric({
    double fontSize = 16,
    FontWeight fontWeight = FontWeight.w600,
    Color color = AppColors.inkPrimary,
    double height = 1.2,
  }) {
    return GoogleFonts.inter(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
      fontFeatures: _tabular,
    );
  }
}
