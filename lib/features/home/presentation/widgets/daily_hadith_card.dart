import 'package:flutter/material.dart';
import 'package:waqod/app/theme/app_radius.dart';
import 'package:waqod/app/theme/app_spacing.dart';
import 'package:waqod/features/home/domain/entities/home_dashboard.dart';
import 'package:waqod/shared/widgets/waqod_surface_card.dart';

/// Displays the Daily Hadith with Indonesian translation and source metadata.
class DailyHadithCard extends StatelessWidget {
  const DailyHadithCard({
    super.key,
    required this.hadith,
  });

  final DailyHadith hadith;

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
                'Hadis Pilihan',
                style: textTheme.titleMedium,
              ),
              if (hadith.grade != null && hadith.grade!.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s12,
                    vertical: AppSpacing.s4,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerHighest,
                    borderRadius: AppRadius.smallBorder,
                  ),
                  child: Text(
                    hadith.grade!,
                    style: textTheme.labelMedium,
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.s12),
          Text(
            hadith.indonesianText,
            style: textTheme.bodyLarge,
          ),
          if (hadith.takhrij != null && hadith.takhrij!.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.s8),
            Text(
              'Takhrij: ${hadith.takhrij}',
              style: textTheme.labelMedium,
            ),
          ],
        ],
      ),
    );
  }
}
