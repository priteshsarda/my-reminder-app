import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTypography {
  static const String headingFont = 'Poppins';
  static const String bodyFont = 'Inter';
  static const List<String> fallbackFonts = ['Inter', 'Poppins', 'Roboto', 'Segoe UI', 'sans-serif'];

  static TextTheme textTheme(bool isDark) {
    final primaryColor =
        isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
    final secondaryColor =
        isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;
    final mutedColor =
        isDark ? AppColors.textMutedDark : AppColors.textMutedLight;

    return TextTheme(
      headlineLarge: TextStyle(
        fontFamily: headingFont,
        fontFamilyFallback: fallbackFonts,
        fontSize: 28,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
        color: primaryColor,
      ),
      headlineMedium: TextStyle(
        fontFamily: headingFont,
        fontFamilyFallback: fallbackFonts,
        fontSize: 22,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
        color: primaryColor,
      ),
      headlineSmall: TextStyle(
        fontFamily: headingFont,
        fontFamilyFallback: fallbackFonts,
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: primaryColor,
      ),
      titleLarge: TextStyle(
        fontFamily: headingFont,
        fontFamilyFallback: fallbackFonts,
        fontSize: 17,
        fontWeight: FontWeight.w600,
        color: primaryColor,
      ),
      titleMedium: TextStyle(
        fontFamily: headingFont,
        fontFamilyFallback: fallbackFonts,
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: primaryColor,
      ),
      titleSmall: TextStyle(
        fontFamily: bodyFont,
        fontFamilyFallback: fallbackFonts,
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: secondaryColor,
      ),
      bodyLarge: TextStyle(
        fontFamily: bodyFont,
        fontFamilyFallback: fallbackFonts,
        fontSize: 15,
        fontWeight: FontWeight.w400,
        color: primaryColor,
      ),
      bodyMedium: TextStyle(
        fontFamily: bodyFont,
        fontFamilyFallback: fallbackFonts,
        fontSize: 13,
        fontWeight: FontWeight.w400,
        color: secondaryColor,
      ),
      bodySmall: TextStyle(
        fontFamily: bodyFont,
        fontFamilyFallback: fallbackFonts,
        fontSize: 11,
        fontWeight: FontWeight.w400,
        color: mutedColor,
      ),
      labelLarge: const TextStyle(
        fontFamily: bodyFont,
        fontFamilyFallback: fallbackFonts,
        fontSize: 14,
        fontWeight: FontWeight.w600,
      ),
      labelMedium: TextStyle(
        fontFamily: bodyFont,
        fontFamilyFallback: fallbackFonts,
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: secondaryColor,
      ),
      labelSmall: TextStyle(
        fontFamily: bodyFont,
        fontFamilyFallback: fallbackFonts,
        fontSize: 10,
        fontWeight: FontWeight.w500,
        color: mutedColor,
        letterSpacing: 0.5,
      ),
    );
  }
}
