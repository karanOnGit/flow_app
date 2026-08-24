import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTypography {
  // Display Large
  static TextStyle displayLarge({Color color = AppColors.textPrimary}) =>
      GoogleFonts.plusJakartaSans(
        fontSize: 28,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.8,
        color: color,
        height: 1.2,
      );

  // Display Medium
  static TextStyle displayMedium({Color color = AppColors.textPrimary}) =>
      GoogleFonts.plusJakartaSans(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
        color: color,
        height: 1.25,
      );

  // Title Large
  static TextStyle titleLarge({Color color = AppColors.textPrimary}) =>
      GoogleFonts.plusJakartaSans(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.4,
        color: color,
        height: 1.3,
      );

  // Title Medium
  static TextStyle titleMedium({Color color = AppColors.textPrimary}) =>
      GoogleFonts.plusJakartaSans(
        fontSize: 17,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.3,
        color: color,
        height: 1.35,
      );

  // Title Small
  static TextStyle titleSmall({Color color = AppColors.textPrimary}) =>
      GoogleFonts.plusJakartaSans(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.2,
        color: color,
      );

  // Body Large
  static TextStyle bodyLarge({Color color = AppColors.textPrimary}) =>
      GoogleFonts.plusJakartaSans(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        letterSpacing: -0.2,
        color: color,
        height: 1.5,
      );

  // Body Medium
  static TextStyle bodyMedium({Color color = AppColors.textPrimary}) =>
      GoogleFonts.plusJakartaSans(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        letterSpacing: -0.1,
        color: color,
        height: 1.45,
      );

  // Body Small / Secondary
  static TextStyle bodySmall({Color color = AppColors.textSecondary}) =>
      GoogleFonts.plusJakartaSans(
        fontSize: 13,
        fontWeight: FontWeight.w400,
        letterSpacing: 0,
        color: color,
        height: 1.4,
      );

  // Numbers, Fares, & Tabular Figures
  static TextStyle fareNumber({
    Color color = AppColors.textPrimary,
    double fontSize = 20,
    FontWeight fontWeight = FontWeight.w800,
  }) =>
      GoogleFonts.plusJakartaSans(
        fontSize: fontSize,
        fontWeight: fontWeight,
        letterSpacing: -0.6,
        color: color,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  // ETA Badge Text
  static TextStyle etaText({Color color = AppColors.primary}) =>
      GoogleFonts.plusJakartaSans(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.2,
        color: color,
      );

  // Label / Button
  static TextStyle buttonText({Color color = Colors.white}) =>
      GoogleFonts.plusJakartaSans(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
        color: color,
      );

  // Caption / Micro text
  static TextStyle caption({Color color = AppColors.textSecondary}) =>
      GoogleFonts.plusJakartaSans(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.3,
        color: color,
      );
}
