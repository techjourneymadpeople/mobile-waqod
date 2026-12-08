import 'package:flutter/material.dart';
import 'package:waqod/app/theme/app_radius.dart';
import 'package:waqod/app/theme/app_spacing.dart';
import 'package:waqod/features/home/domain/entities/home_dashboard.dart';
import 'package:waqod/shared/widgets/waqod_surface_card.dart';

/// Displays today's prayer schedule summary and countdown to the next prayer.
class PrayerSummaryCard extends StatelessWidget {
  const PrayerSummaryCard({
    super.key,
    required this.summary,
    this.onOpenPrayer,
  });

  final PrayerSummary summary;
  final VoidCallback? onOpenPrayer;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return WaqodSurfaceCard(
      onTap: onOpenPrayer,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: AppSpacing.s8,
            runSpacing: AppSpacing.s4,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.location_on_outlined,
                    size: 16,
                    color: colorScheme.primary,
                  ),
                  const SizedBox(width: AppSpacing.s4),
                  Flexible(
                    child: Text(
                      summary.cityName,
                      style: textTheme.labelMedium?.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              Text(
                'Salat Berikutnya',
                style: textTheme.labelMedium,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s12),
          Wrap(
            spacing: AppSpacing.s8,
            runSpacing: AppSpacing.s8,
            crossAxisAlignment: WrapCrossAlignment.center,
            alignment: WrapAlignment.spaceBetween,
            children: [
              Text(
                '${summary.nextPrayerName} • ${summary.nextPrayerTime}',
                style: textTheme.titleLarge,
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
                  _formatRemaining(summary.timeRemaining),
                  style: textTheme.labelMedium?.copyWith(
                    color: colorScheme.onPrimaryContainer,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s16),
          Wrap(
            spacing: AppSpacing.s8,
            runSpacing: AppSpacing.s8,
            children: [
              for (final entry in summary.prayers)
                _PrayerTimePill(
                  entry: entry,
                  isNext: entry.name == summary.nextPrayerName,
                ),
            ],
          ),
        ],
      ),
    );
  }

  static String _formatRemaining(Duration duration) {
    final totalMinutes = duration.inMinutes.clamp(0, 24 * 60);
    final hours = totalMinutes ~/ 60;
    final minutes = totalMinutes % 60;
    if (hours > 0) {
      return 'dalam $hours j $minutes m';
    }
    return 'dalam $minutes m';
  }
}

class _PrayerTimePill extends StatelessWidget {
  const _PrayerTimePill({
    required this.entry,
    required this.isNext,
  });

  final PrayerTimeEntry entry;
  final bool isNext;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s12,
        vertical: AppSpacing.s8,
      ),
      decoration: BoxDecoration(
        color: isNext
            ? colorScheme.primaryContainer
            : colorScheme.surfaceContainerHighest,
        borderRadius: AppRadius.mediumBorder,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            entry.name,
            style: textTheme.labelMedium?.copyWith(
              color: isNext
                  ? colorScheme.onPrimaryContainer
                  : colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.s4),
          Text(
            entry.time,
            style: textTheme.labelLarge?.copyWith(
              color: isNext
                  ? colorScheme.onPrimaryContainer
                  : colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}
