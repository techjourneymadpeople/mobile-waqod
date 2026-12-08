import 'package:flutter/material.dart';
import 'package:waqod/app/theme/app_spacing.dart';
import 'package:waqod/features/home/domain/entities/home_dashboard.dart';
import 'package:waqod/shared/widgets/waqod_surface_card.dart';

/// Displays the last reading position or a clean prompt to start reading Qur'an.
class ContinueReadingCard extends StatelessWidget {
  const ContinueReadingCard({
    super.key,
    required this.continueReading,
    required this.onOpenQuran,
  });

  final ContinueReadingSummary? continueReading;
  final VoidCallback onOpenQuran;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final summary = continueReading;

    return WaqodSurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.menu_book_rounded,
                size: 18,
                color: colorScheme.primary,
              ),
              const SizedBox(width: AppSpacing.s8),
              Expanded(
                child: Text(
                  'Lanjutkan Membaca',
                  style: textTheme.titleMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s8),
          if (summary != null) ...[
            Text(
              '${summary.surahName} • Ayat ${summary.ayahNumber}',
              style: textTheme.bodyLarge,
            ),
            const SizedBox(height: AppSpacing.s12),
            FilledButton(
              onPressed: onOpenQuran,
              child: const Text('Lanjut Baca'),
            ),
          ] else ...[
            Text(
              'Belum ada riwayat bacaan. Mulai membaca Al-Qur\'an untuk menyimpan posisi terakhir Anda.',
              style: textTheme.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.s12),
            OutlinedButton(
              onPressed: onOpenQuran,
              child: const Text("Buka Qur'an"),
            ),
          ],
        ],
      ),
    );
  }
}
