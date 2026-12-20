import 'package:material_ui/material_ui.dart';

/// Exact palette from DESIGN.md V2 — "APPLE KINETIC" (Light-First).
abstract final class AppColors {
  // Surfaces
  static const Color canvas = Color(0xFFF5F5F7);
  static const Color surfaceCard = Color(0xFFFFFFFF);
  static const Color surfaceStudio = Color(0xFFEFEFF4);
  static const Color surfacePill = Color(0xFFF2F2F7);
  static const Color borderHairline = Color(0xFFE5E5EA);

  // Inks
  static const Color inkPrimary = Color(0xFF1D1D1F);
  static const Color inkSecondary = Color(0xFF6E6E73);
  static const Color inkMuted = Color(0xFFAEAEB2);
  // WCAG AA text-safe ink variants preserving the Apple Kinetic visual feel.
  static const Color inkMutedText = Color(0xFF636366);
  static const Color accentActionText = Color(0xFFC93800);
  static const Color semanticFeelText = Color(0xFF1B7D35);
  static const Color semanticAvoidText = Color(0xFFC42117);
  static const Color semanticStrainText = Color(0xFF9A5700);
  static const Color semanticAlignText = Color(0xFF005FC2);

  // Primary CTA & Accent
  static const Color ctaPrimary = Color(0xFF1D1D1F);
  static const Color onCtaPrimary = Color(0xFFFFFFFF);
  static const Color accentAction = Color(0xFFFF5A1F);
  static const Color accentActionSoft = Color(0xFFFFF1EC);

  // Semantic Apple Health / Biomechanics
  static const Color semanticFeel = Color(0xFF34C759);
  static const Color semanticFeelSoft = Color(0xFFEAF9EE);
  static const Color semanticAvoid = Color(0xFFFF3B30);
  static const Color semanticAvoidSoft = Color(0xFFFFECEB);
  static const Color semanticStrain = Color(0xFFFF9500);
  static const Color semanticStrainSoft = Color(0xFFFFF5E6);
  static const Color semanticAlign = Color(0xFF0071E3);
  static const Color semanticAlignSoft = Color(0xFFEBF4FF);

  // FIFA Card / Titanium Rarities
  static const Color cardMythicBg = Color(0xFF1D1D1F);
  static const Color cardMythicRim = Color(0xFFD2D2D7);
  static const Color rarityBronze = Color(0xFFCD7F32);
  static const Color raritySilver = Color(0xFFCBD5E1);
  static const Color rarityGold = Color(0xFFEAB308);
  static const Color rarityDiamond = Color(0xFF38BDF8);
  static const Color rarityMythic = Color(0xFFFF5A1F);

  // Olympic Plates (Basic-Fit matte finish)
  static const Color plate25Kg = Color(0xFFFF3B30);
  static const Color plate20Kg = Color(0xFF0071E3);
  static const Color plate15Kg = Color(0xFFFFCC00);
  static const Color plate10Kg = Color(0xFF34C759);
  static const Color plate5Kg = Color(0xFFFFFFFF);
  static const Color plate2_5Kg = Color(0xFFFF5A1F);
  static const Color plate1_25Kg = Color(0xFF8E8E93);

  /// Floating navigation bar translucent surface.
  static const Color floatingBarBg = Color(0xE0FFFFFF);

  /// Soft shadows matching DESIGN.md elevation tokens.
  static const List<BoxShadow> cardShadow = [
    BoxShadow(color: Color(0x0A000000), blurRadius: 24, offset: Offset(0, 4)),
  ];

  static const List<BoxShadow> floatingBarShadow = [
    BoxShadow(color: Color(0x14000000), blurRadius: 32, offset: Offset(0, 8)),
  ];

  /// Returns plate color and WCAG AA high-contrast foreground text color.
  static (Color bg, Color fg) plateColors(double weightKg) {
    if (weightKg >= 25) return (plate25Kg, inkPrimary);
    if (weightKg >= 20) return (plate20Kg, Colors.white);
    if (weightKg >= 15) return (plate15Kg, inkPrimary);
    if (weightKg >= 10) return (plate10Kg, inkPrimary);
    if (weightKg >= 5) return (plate5Kg, inkPrimary);
    if (weightKg >= 2.5) return (plate2_5Kg, inkPrimary);
    return (plate1_25Kg, inkPrimary);
  }
}
