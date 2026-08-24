import 'package:flutter/material.dart';

class AppColors {
  // Brand Colors
  static const Color primary = Color(0xFF2563EB); // OKLCH-calibrated vibrant blue
  static const Color primaryDark = Color(0xFF1D4ED8);
  static const Color primaryLight = Color(0xFFDBEAFE);
  static const Color primarySubtle = Color(0xFFEFF6FF);
  
  // Neutral Tones - Light Mode
  static const Color background = Color(0xFFF8FAFC);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color card = Color(0xFFFFFFFF);
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color textTertiary = Color(0xFF94A3B8);
  static const Color border = Color(0xFFE2E8F0);
  static const Color divider = Color(0xFFF1F5F9);
  
  // Neutral Tones - Dark Mode
  static const Color backgroundDark = Color(0xFF090D16);
  static const Color surfaceDark = Color(0xFF0F172A);
  static const Color cardDark = Color(0xFF1E293B);
  static const Color textPrimaryDark = Color(0xFFF8FAFC);
  static const Color textSecondaryDark = Color(0xFF94A3B8);
  static const Color textTertiaryDark = Color(0xFF64748B);
  static const Color borderDark = Color(0xFF334155);
  static const Color dividerDark = Color(0xFF1E293B);

  // Semantic Colors
  static const Color success = Color(0xFF10B981);
  static const Color successLight = Color(0xFFD1FAE5);
  static const Color warning = Color(0xFFF59E0B);
  static const Color warningLight = Color(0xFFFEF3C7);
  static const Color error = Color(0xFFEF4444);
  static const Color errorLight = Color(0xFFFEE2E2);
  static const Color info = Color(0xFF3B82F6);
  
  // Accent & Tier Colors
  static const Color tierBlack = Color(0xFF0F172A);
  static const Color tierGreen = Color(0xFF059669);
  static const Color tierComfort = Color(0xFF4F46E5);
  static const Color tierXL = Color(0xFFD97706);
  static const Color gold = Color(0xFFFBBF24);

  // Gradients
  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF2563EB), Color(0xFF1D4ED8)],
  );

  static const LinearGradient accentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF2563EB), Color(0xFF7C3AED)],
  );

  static const LinearGradient darkGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
  );

  static const LinearGradient successGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF10B981), Color(0xFF059669)],
  );

  static const LinearGradient goldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFF59E0B), Color(0xFFD97706)],
  );

  // Map Colors
  static const Color mapRoad = Color(0xFFE2E8F0);
  static const Color mapRoadDark = Color(0xFF1E293B);
  static const Color mapWater = Color(0xFFBAE6FD);
  static const Color mapWaterDark = Color(0xFF0C243B);
  static const Color mapPark = Color(0xFFDCFCE7);
  static const Color mapParkDark = Color(0xFF0D2818);
  static const Color mapBuilding = Color(0xFFF1F5F9);
  static const Color mapBuildingDark = Color(0xFF151E2E);
  static const Color mapRoute = Color(0xFF2563EB);
  static const Color mapRouteGlow = Color(0x402563EB);
}
