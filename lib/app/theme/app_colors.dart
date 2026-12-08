import 'package:flutter/material.dart';

/// Base color palette tokens for Waqod.
abstract final class AppColors {
  // Brand & Core Palette (from Blueprint Section 5.2)
  static const Color primary = Color(0xFF145A45);
  static const Color primaryContainer = Color(0xFFDCEFE5);
  static const Color secondary = Color(0xFFA8C3B0);
  static const Color accentGold = Color(0xFFC6A96C);

  // Light Mode Surfaces & Text
  static const Color lightBackground = Color(0xFFFAF8F2);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceVariant = Color(0xFFF1EFE7);
  static const Color lightTextPrimary = Color(0xFF17221D);
  static const Color lightTextSecondary = Color(0xFF53635C);
  static const Color lightBorder = Color(0xFFDDE3DC);

  // Dark Mode Surfaces & Text
  static const Color darkBackground = Color(0xFF101A16);
  static const Color darkSurface = Color(0xFF17241E);
  static const Color darkSurfaceVariant = Color(0xFF1F3028);
  static const Color darkPrimary = Color(0xFF74C6A3);
  static const Color darkOnPrimary = Color(0xFF0A2E22);
  static const Color darkPrimaryContainer = Color(0xFF1C4A3A);
  static const Color darkOnPrimaryContainer = Color(0xFFDCEFE5);
  static const Color darkTextPrimary = Color(0xFFF2F5F2);
  static const Color darkTextSecondary = Color(0xFFB3C2BA);
  static const Color darkBorder = Color(0xFF2B3D34);

  // Semantic Status Colors
  static const Color lightError = Color(0xFFB3261E);
  static const Color lightErrorContainer = Color(0xFFF9DEDC);
  static const Color darkError = Color(0xFFF2B8B5);
  static const Color darkErrorContainer = Color(0xFF8C1D18);

  static const Color lightSuccess = Color(0xFF1E6F4E);
  static const Color darkSuccess = Color(0xFF7AD6AC);

  static const Color lightWarning = Color(0xFF9A6B16);
  static const Color darkWarning = Color(0xFFE0B86B);
}

/// Semantic theme extension for Waqod-specific tokens beyond [ColorScheme].
@immutable
class WaqodSemanticColors extends ThemeExtension<WaqodSemanticColors> {
  const WaqodSemanticColors({
    required this.accentGold,
    required this.success,
    required this.warning,
    required this.borderSubtle,
    required this.surfaceElevated,
    required this.textSecondary,
  });

  final Color accentGold;
  final Color success;
  final Color warning;
  final Color borderSubtle;
  final Color surfaceElevated;
  final Color textSecondary;

  static const light = WaqodSemanticColors(
    accentGold: AppColors.accentGold,
    success: AppColors.lightSuccess,
    warning: AppColors.lightWarning,
    borderSubtle: AppColors.lightBorder,
    surfaceElevated: AppColors.lightSurface,
    textSecondary: AppColors.lightTextSecondary,
  );

  static const dark = WaqodSemanticColors(
    accentGold: AppColors.accentGold,
    success: AppColors.darkSuccess,
    warning: AppColors.darkWarning,
    borderSubtle: AppColors.darkBorder,
    surfaceElevated: AppColors.darkSurface,
    textSecondary: AppColors.darkTextSecondary,
  );

  @override
  WaqodSemanticColors copyWith({
    Color? accentGold,
    Color? success,
    Color? warning,
    Color? borderSubtle,
    Color? surfaceElevated,
    Color? textSecondary,
  }) {
    return WaqodSemanticColors(
      accentGold: accentGold ?? this.accentGold,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      borderSubtle: borderSubtle ?? this.borderSubtle,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      textSecondary: textSecondary ?? this.textSecondary,
    );
  }

  @override
  WaqodSemanticColors lerp(
    covariant ThemeExtension<WaqodSemanticColors>? other,
    double t,
  ) {
    if (other is! WaqodSemanticColors) {
      return this;
    }
    return WaqodSemanticColors(
      accentGold: Color.lerp(accentGold, other.accentGold, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      borderSubtle: Color.lerp(borderSubtle, other.borderSubtle, t)!,
      surfaceElevated: Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
    );
  }
}

/// Convenience accessor for [WaqodSemanticColors] from [BuildContext].
extension WaqodThemeContext on BuildContext {
  WaqodSemanticColors get semanticColors =>
      Theme.of(this).extension<WaqodSemanticColors>() ??
      WaqodSemanticColors.light;
}
