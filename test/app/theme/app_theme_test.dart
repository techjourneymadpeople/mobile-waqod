import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:waqod/app/theme/app_colors.dart';
import 'package:waqod/app/theme/app_radius.dart';
import 'package:waqod/app/theme/app_spacing.dart';
import 'package:waqod/app/theme/app_theme.dart';
import 'package:waqod/app/theme/app_typography.dart';

void main() {
  group('AppTheme & Design Tokens', () {
    test('light theme applies Blueprint colors and typography scale', () {
      final theme = AppTheme.light();

      expect(theme.useMaterial3, isTrue);
      expect(theme.brightness, Brightness.light);
      expect(theme.colorScheme.primary, AppColors.primary);
      expect(theme.colorScheme.primaryContainer, AppColors.primaryContainer);
      expect(theme.colorScheme.secondary, AppColors.secondary);
      expect(theme.scaffoldBackgroundColor, AppColors.lightBackground);

      expect(theme.textTheme.displayLarge?.fontSize, 32);
      expect(theme.textTheme.headlineLarge?.fontSize, 28);
      expect(theme.textTheme.titleLarge?.fontSize, 22);
      expect(theme.textTheme.bodyLarge?.fontSize, 16);
      expect(theme.textTheme.bodyMedium?.fontSize, 14);
      expect(theme.textTheme.labelMedium?.fontSize, 12);

      final semantic = theme.extension<WaqodSemanticColors>();
      expect(semantic, isNotNull);
      expect(semantic!.accentGold, AppColors.accentGold);
    });

    test('dark theme applies Blueprint dark background and semantic colors', () {
      final theme = AppTheme.dark();

      expect(theme.useMaterial3, isTrue);
      expect(theme.brightness, Brightness.dark);
      expect(theme.scaffoldBackgroundColor, AppColors.darkBackground);

      final semantic = theme.extension<WaqodSemanticColors>();
      expect(semantic, isNotNull);
      expect(semantic!.accentGold, AppColors.accentGold);
    });

    test('spacing, radius, and quranTextStyle match Blueprint tokens', () {
      expect(AppSpacing.s4, 4);
      expect(AppSpacing.s8, 8);
      expect(AppSpacing.s12, 12);
      expect(AppSpacing.s16, 16);
      expect(AppSpacing.s24, 24);
      expect(AppSpacing.s32, 32);
      expect(AppSpacing.minTouchTarget, 48);

      expect(AppRadius.small, 8);
      expect(AppRadius.medium, 12);
      expect(AppRadius.large, 16);
      expect(AppRadius.xlarge, 24);

      final quranStyle = AppTypography.quranTextStyle(
        color: AppColors.lightTextPrimary,
        fontSize: 28,
      );
      expect(quranStyle.fontSize, 28);
      expect(quranStyle.height, 1.9);
      expect(quranStyle.fontFamily, AppTypography.quranFontFamily);
    });

    test('themeModeProvider updates ThemeMode state', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      expect(container.read(themeModeProvider), ThemeMode.system);
      container.read(themeModeProvider.notifier).setThemeMode(ThemeMode.dark);
      expect(container.read(themeModeProvider), ThemeMode.dark);
      container.read(themeModeProvider.notifier).setThemeMode(ThemeMode.light);
      expect(container.read(themeModeProvider), ThemeMode.light);
    });
  });
}
