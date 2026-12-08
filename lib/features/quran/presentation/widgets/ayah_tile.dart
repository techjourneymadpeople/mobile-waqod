import 'package:flutter/material.dart';
import 'package:waqod/app/theme/app_radius.dart';
import 'package:waqod/app/theme/app_spacing.dart';
import 'package:waqod/app/theme/app_typography.dart';
import 'package:waqod/features/quran/domain/entities/surah.dart';
import 'package:waqod/shared/widgets/waqod_surface_card.dart';

/// Displays a single Ayah in the Quran Reader with bookmark, reading position,
/// and tafsir actions.
class AyahTile extends StatelessWidget {
  const AyahTile({
    super.key,
    required this.ayah,
    required this.arabicFontSize,
    required this.showTranslation,
    required this.isBookmarked,
    required this.isLastRead,
    required this.onToggleBookmark,
    required this.onMarkLastRead,
    required this.onOpenTafsir,
    this.isPlaying = false,
    this.onPlayAudio,
  });

  final Ayah ayah;
  final double arabicFontSize;
  final bool showTranslation;
  final bool isBookmarked;
  final bool isLastRead;
  final VoidCallback onToggleBookmark;
  final VoidCallback onMarkLastRead;
  final VoidCallback onOpenTafsir;
  final bool isPlaying;
  final VoidCallback? onPlayAudio;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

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
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.s12,
                  vertical: AppSpacing.s4,
                ),
                decoration: BoxDecoration(
                  color: isLastRead
                      ? colorScheme.primary
                      : colorScheme.primaryContainer,
                  borderRadius: AppRadius.smallBorder,
                ),
                child: Text(
                  isLastRead
                      ? 'Ayat ${ayah.ayahNumber} • Terakhir Dibaca'
                      : 'Ayat ${ayah.ayahNumber}',
                  style: textTheme.labelMedium?.copyWith(
                    color: isLastRead
                        ? colorScheme.onPrimary
                        : colorScheme.onPrimaryContainer,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (onPlayAudio != null)
                    IconButton(
                      onPressed: onPlayAudio,
                      tooltip: isPlaying ? 'Jeda Audio Ayat' : 'Putar Audio Ayat',
                      icon: Icon(
                        isPlaying
                            ? Icons.pause_circle_outline_rounded
                            : Icons.play_circle_outline_rounded,
                        color: isPlaying ? colorScheme.primary : null,
                      ),
                    ),
                  IconButton(
                    onPressed: onMarkLastRead,
                    tooltip: 'Tandai Terakhir Dibaca',
                    icon: Icon(
                      isLastRead
                          ? Icons.bookmark_added_rounded
                          : Icons.flag_outlined,
                      color: isLastRead ? colorScheme.primary : null,
                    ),
                  ),
                  IconButton(
                    onPressed: onToggleBookmark,
                    tooltip:
                        isBookmarked ? 'Hapus Bookmark' : 'Simpan Bookmark',
                    icon: Icon(
                      isBookmarked
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_border_rounded,
                      color: isBookmarked ? colorScheme.primary : null,
                    ),
                  ),
                  if (ayah.tafsir.hasAny)
                    IconButton(
                      onPressed: onOpenTafsir,
                      tooltip: 'Lihat Tafsir',
                      icon: const Icon(Icons.menu_book_outlined),
                    ),
                ],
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
              fontSize: arabicFontSize,
            ),
          ),
          if (showTranslation) ...[
            const SizedBox(height: AppSpacing.s12),
            Text(
              ayah.translation,
              style: textTheme.bodyLarge,
            ),
          ],
        ],
      ),
    );
  }
}
