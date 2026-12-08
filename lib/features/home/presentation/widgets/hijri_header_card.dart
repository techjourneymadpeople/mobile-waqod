import 'package:flutter/material.dart';
import 'package:waqod/app/theme/app_colors.dart';
import 'package:waqod/app/theme/app_radius.dart';
import 'package:waqod/app/theme/app_spacing.dart';
import 'package:waqod/features/home/domain/entities/home_dashboard.dart';
import 'package:waqod/shared/widgets/waqod_surface_card.dart';

/// Displays the current Hijri and Gregorian dates on the Home Dashboard.
class HijriHeaderCard extends StatelessWidget {
  const HijriHeaderCard({
    super.key,
    required this.hijriDate,
    this.onTap,
  });

  final HijriDateSummary hijriDate;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final semantic = context.semanticColors;

    return WaqodSurfaceCard(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: colorScheme.primaryContainer,
              borderRadius: AppRadius.mediumBorder,
            ),
            child: Icon(
              Icons.calendar_month_rounded,
              color: semantic.accentGold,
            ),
          ),
          const SizedBox(width: AppSpacing.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  hijriDate.hijriFormatted,
                  style: textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.s4),
                Text(
                  hijriDate.gregorianFormatted,
                  style: textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
