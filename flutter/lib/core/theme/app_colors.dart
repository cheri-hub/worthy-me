import 'package:flutter/material.dart';

abstract final class AppColors {
  // Primary — calming warm neutrals
  static const Color background = Color(0xFFF8F6F2);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFF2EFE9);

  // Text
  static const Color textPrimary = Color(0xFF2C2C2C);
  static const Color textSecondary = Color(0xFF6B6B6B);
  static const Color textTertiary = Color(0xFFAAAAAA);

  // Accent — subtle sage green
  static const Color accent = Color(0xFF7A9E7E);
  static const Color accentLight = Color(0xFFB5CEB8);

  // Psyche states
  static const Color idState = Color(0xFFD4956A); // warm amber — impulse
  static const Color egoState = Color(0xFF7A9E7E); // sage green — balance
  static const Color superegoState = Color(0xFF8B9BB4); // muted blue — judge

  // Utility
  static const Color divider = Color(0xFFE8E4DC);
  static const Color error = Color(0xFFB85C5C);
  static const Color overlay = Color(0x80000000);

  // Dark theme
  static const Color backgroundDark = Color(0xFF1C1B18);
  static const Color surfaceDark = Color(0xFF262520);
  static const Color surfaceVariantDark = Color(0xFF2E2D29);
  static const Color textPrimaryDark = Color(0xFFEEEBE4);
  static const Color textSecondaryDark = Color(0xFFAAAA9A);
}
