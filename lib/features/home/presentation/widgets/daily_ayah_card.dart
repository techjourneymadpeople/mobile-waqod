import 'package:flutter/material.dart';
import 'package:waqod/app/theme/app_radius.dart';
import 'package:waqod/app/theme/app_spacing.dart';
import 'package:waqod/app/theme/app_typography.dart';
import 'package:waqod/features/home/domain/entities/home_dashboard.dart';
import 'package:waqod/shared/widgets/waqod_surface_card.dart';

/// Displays the Daily Ayah with Arabic text and Indonesian translation.
class DailyAyahCard extends StatelessWidget {
  const DailyAyahCard({
    super.key,
    required this.ayah,
  });

  final DailyAyah ayah;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return WaqodSurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: AppSpacing.s8,
            runSpacing: AppSpacing.s4,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'Ayat Pilihan',
                style: textTheme.titleMedium,
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.s12,
                  vertical: AppSpacing.s4,
                ),
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer,
                  borderRadius: AppRadius.smallBorder,
                ),
                child: Text(
                  '${ayah.surahName} : ${ayah.ayahNumber}',
                  style: textTheme.labelMedium?.copyWith(
                    color: colorScheme.onPrimaryContainer,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s16),
          Text(
            ayah.arabicText,
            textAlign: TextAlign.right,
            textDirection: TextDirection.rtl,
            style: AppTypography.quranTextStyle(
              color: colorScheme.onSurface,
              fontSize: 24,
            ),
          ),
          const SizedBox(height: AppSpacing.s12),
          Text(
            ayah.translation,
            style: textTheme.bodyLarge,
          ),
        ],
      ),
    );
  }
}
