import 'package:flutter/material.dart';

/// Typography tokens and text theme builder for Waqod.
///
/// UI typography and Quran Arabic typography are intentionally separated so
/// Arabic mushaf font family and size can be configured independently in Phase 03.
abstract final class AppTypography {
  static const String uiFontFamily = 'PlusJakartaSans';
  static const String quranFontFamily = 'ScheherazadeNew';

  static const double defaultQuranFontSize = 26;
  static const double minQuranFontSize = 18;
  static const double maxQuranFontSize = 44;

  /// Builds the Material 3 UI [TextTheme] following Blueprint Section 5.3.
  static TextTheme buildUiTextTheme({
    required Color primaryTextColor,
    required Color secondaryTextColor,
  }) {
    return TextTheme(
      displayLarge: TextStyle(
        fontFamily: uiFontFamily,
        fontSize: 32,
        height: 1.25,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
        color: primaryTextColor,
      ),
      headlineLarge: TextStyle(
        fontFamily: uiFontFamily,
        fontSize: 28,
        height: 1.28,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.25,
        color: primaryTextColor,
      ),
      titleLarge: TextStyle(
        fontFamily: uiFontFamily,
        fontSize: 22,
        height: 1.3,
        fontWeight: FontWeight.w600,
        color: primaryTextColor,
      ),
      titleMedium: TextStyle(
        fontFamily: uiFontFamily,
        fontSize: 16,
        height: 1.35,
        fontWeight: FontWeight.w600,
        color: primaryTextColor,
      ),
      bodyLarge: TextStyle(
        fontFamily: uiFontFamily,
        fontSize: 16,
        height: 1.5,
        fontWeight: FontWeight.w400,
        color: primaryTextColor,
      ),
      bodyMedium: TextStyle(
        fontFamily: uiFontFamily,
        fontSize: 14,
        height: 1.5,
        fontWeight: FontWeight.w400,
        color: secondaryTextColor,
      ),
      labelLarge: TextStyle(
        fontFamily: uiFontFamily,
        fontSize: 14,
        height: 1.25,
        fontWeight: FontWeight.w600,
        color: primaryTextColor,
      ),
      labelMedium: TextStyle(
        fontFamily: uiFontFamily,
        fontSize: 12,
        height: 1.3,
        fontWeight: FontWeight.w500,
        color: secondaryTextColor,
      ),
    );
  }

  /// Dedicated style builder for Quranic Arabic text, separate from UI typography.
  static TextStyle quranTextStyle({
    required Color color,
    double fontSize = defaultQuranFontSize,
    String mushafFontFamily = quranFontFamily,
  }) {
    return TextStyle(
      fontFamily: mushafFontFamily,
      fontSize: fontSize,
      height: 1.9,
      color: color,
    );
  }
}
