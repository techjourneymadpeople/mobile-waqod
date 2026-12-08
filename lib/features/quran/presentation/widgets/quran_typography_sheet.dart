import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:waqod/app/theme/app_radius.dart';
import 'package:waqod/app/theme/app_spacing.dart';
import 'package:waqod/app/theme/app_typography.dart';
import 'package:waqod/features/quran/domain/entities/quran_reading_state.dart';
import 'package:waqod/features/quran/presentation/providers/quran_providers.dart';

/// Modal bottom sheet for configuring Quran Arabic typography, translation,
/// and preferred tafsir source independently from UI typography.
class QuranTypographySheet extends ConsumerWidget {
  const QuranTypographySheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(quranTypographyProvider).valueOrNull ??
        const QuranTypographySettings();
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.s24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Tampilan Baca Qur\'an',
              style: textTheme.titleLarge,
            ),
            const SizedBox(height: AppSpacing.s16),
            Container(
              padding: const EdgeInsets.all(AppSpacing.s16),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHighest,
                borderRadius: AppRadius.mediumBorder,
              ),
              child: Text(
                'بِسْمِ اللّٰهِ الرَّحْمٰنِ الرَّحِيْمِ',
                textAlign: TextAlign.center,
                textDirection: TextDirection.rtl,
                style: AppTypography.quranTextStyle(
                  color: colorScheme.onSurface,
                  fontSize: settings.arabicFontSize,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.s16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Ukuran Teks Arab', style: textTheme.titleMedium),
                Text(
                  '${settings.arabicFontSize.round()} sp',
                  style: textTheme.labelLarge,
                ),
              ],
            ),
            Slider(
              value: settings.arabicFontSize,
              min: AppTypography.minQuranFontSize,
              max: AppTypography.maxQuranFontSize,
              divisions: 13,
              label: '${settings.arabicFontSize.round()} sp',
              onChanged: (value) => ref
                  .read(quranTypographyProvider.notifier)
                  .setArabicFontSize(value),
            ),
            const SizedBox(height: AppSpacing.s8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Tampilkan Terjemahan'),
              value: settings.showTranslation,
              onChanged: (value) => ref
                  .read(quranTypographyProvider.notifier)
                  .setShowTranslation(value),
            ),
            const SizedBox(height: AppSpacing.s12),
            Text('Sumber Tafsir Default', style: textTheme.titleMedium),
            const SizedBox(height: AppSpacing.s8),
            Wrap(
              spacing: AppSpacing.s8,
              runSpacing: AppSpacing.s8,
              children: [
                for (final source in TafsirSource.values)
                  ChoiceChip(
                    label: Text(source.label),
                    selected: settings.tafsirSource == source,
                    onSelected: (_) => ref
                        .read(quranTypographyProvider.notifier)
                        .setTafsirSource(source),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
