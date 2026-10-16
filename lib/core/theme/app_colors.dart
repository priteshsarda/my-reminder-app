import 'package:flutter/material.dart';

class AppColors {
  // Primary Purple & Indigo Palette
  static const Color primary = Color(0xFF6C5CE7);
  static const Color primaryLight = Color(0xFF8C7AE6);
  static const Color primaryDark = Color(0xFF5341D6);
  static const Color primaryGradientStart = Color(0xFF7C4DFF);
  static const Color primaryGradientEnd = Color(0xFF5844D8);
  static const Color primaryContainer = Color(0xFFEDE9FE);
  static const Color onPrimaryContainer = Color(0xFF3B28B0);
  static const Color primaryContainerDark = Color(0xFF2C2554);

  // Background & Surface
  static const Color backgroundLight = Color(0xFFF8F9FE);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceVariantLight = Color(0xFFF1F3F9);
  static const Color cardBorderLight = Color(0xFFECEFF8);

  static const Color backgroundDark = Color(0xFF0F0F1A);
  static const Color surfaceDark = Color(0xFF191928);
  static const Color surfaceVariantDark = Color(0xFF232338);
  static const Color cardBorderDark = Color(0xFF2E2E48);

  // Text colors - Light Mode
  static const Color textPrimaryLight = Color(0xFF1E293B);
  static const Color textSecondaryLight = Color(0xFF64748B);
  static const Color textMutedLight = Color(0xFF94A3B8);

  // Text colors - Dark Mode
  static const Color textPrimaryDark = Color(0xFFF8FAFC);
  static const Color textSecondaryDark = Color(0xFF94A3B8);
  static const Color textMutedDark = Color(0xFF64748B);

  // Priority Colors
  static const Color priorityHigh = Color(0xFFFF4757);
  static const Color priorityHighBg = Color(0xFFFFECEF);
  static const Color priorityMedium = Color(0xFFFFA502);
  static const Color priorityMediumBg = Color(0xFFFFF7E6);
  static const Color priorityLow = Color(0xFF2ED573);
  static const Color priorityLowBg = Color(0xFFEAFBF0);

  // Status Colors
  static const Color success = Color(0xFF2ED573);
  static const Color warning = Color(0xFFFFA502);
  static const Color error = Color(0xFFFF4757);
  static const Color info = Color(0xFF1E90FF);

  // Pastel Category Colors
  static const Color catWork = Color(0xFF4B7BEC);
  static const Color catPersonal = Color(0xFFA55EEA);
  static const Color catHealth = Color(0xFF20BF6B);
  static const Color catStudy = Color(0xFFFD9644);
  static const Color catShopping = Color(0xFFFC5C65);
  static const Color catFinance = Color(0xFF26DE81);
  static const Color catHome = Color(0xFF45AAF2);
  static const Color catTravel = Color(0xFFFA8231);
  static const Color catBirthdays = Color(0xFFFF6B81);
  static const Color catCustom = Color(0xFF8854D0);

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primaryGradientStart, primaryGradientEnd],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient lavenderCardGradient = LinearGradient(
    colors: [Color(0xFF6C5CE7), Color(0xFF8A79F9)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient softPurpleGradient = LinearGradient(
    colors: [Color(0xFFF3F0FF), Color(0xFFFAF9FF)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}
