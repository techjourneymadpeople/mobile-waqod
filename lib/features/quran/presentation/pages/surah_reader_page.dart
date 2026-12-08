import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:waqod/app/theme/app_spacing.dart';
import 'package:waqod/app/theme/app_typography.dart';
import 'package:waqod/core/errors/app_exception.dart';
import 'package:waqod/features/audio/domain/entities/audio_track.dart';
import 'package:waqod/features/audio/presentation/providers/audio_player_provider.dart';
import 'package:waqod/features/audio/presentation/widgets/quran_audio_player_bar.dart';
import 'package:waqod/features/home/presentation/providers/home_dashboard_provider.dart';
import 'package:waqod/features/quran/domain/entities/quran_reading_state.dart';
import 'package:waqod/features/quran/domain/entities/surah.dart';
import 'package:waqod/features/quran/presentation/providers/quran_providers.dart';
import 'package:waqod/features/quran/presentation/widgets/ayah_tile.dart';
import 'package:waqod/features/quran/presentation/widgets/quran_typography_sheet.dart';
import 'package:waqod/features/quran/presentation/widgets/tafsir_bottom_sheet.dart';
import 'package:waqod/shared/widgets/waqod_state_view.dart';
import 'package:waqod/shared/widgets/waqod_surface_card.dart';

/// Quran Reader page displaying a Surah's Ayahs, translation, tafsir,
/// bookmarking, reading position tracking, audio playback, and typography settings.
class SurahReaderPage extends ConsumerWidget {
  const SurahReaderPage({
    super.key,
    required this.surahNumber,
    this.initialAyah,
  });

  final int surahNumber;
  final int? initialAyah;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detailAsync = ref.watch(surahDetailProvider(surahNumber));
    final typography = ref.watch(quranTypographyProvider).valueOrNull ??
        const QuranTypographySettings();
    final bookmarks = ref.watch(quranBookmarksProvider).valueOrNull ?? const [];
    final history = ref.watch(quranHistoryProvider).valueOrNull ?? const [];
    final audioState = ref.watch(audioPlayerProvider);

    final bookmarkedKeys = bookmarks.map((b) => b.key).toSet();
    final lastReadForSurah = history
        .where((e) => e.surahNumber == surahNumber)
        .firstOrNull
        ?.ayahNumber;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          detailAsync.valueOrNull?.nameLatin ?? 'Surah $surahNumber',
        ),
        actions: [
          IconButton(
            onPressed: () {
              showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                builder: (_) => const QuranTypographySheet(),
              );
            },
            tooltip: 'Tampilan Baca',
            icon: const Icon(Icons.text_fields_rounded),
          ),
          const SizedBox(width: AppSpacing.s4),
        ],
      ),
      bottomNavigationBar: const QuranAudioPlayerBar(),
      body: detailAsync.when(
        loading: () => const WaqodLoadingView(message: 'Memuat ayat...'),
        error: (error, _) {
          if (error is NetworkException &&
              error.type == NetworkErrorType.connection) {
            return WaqodOfflineView(
              onRetry: () => ref.invalidate(surahDetailProvider(surahNumber)),
            );
          }
          final message =
              error is AppException ? error.message : 'Gagal memuat surah.';
          return WaqodErrorView(
            message: message,
            onRetry: () => ref.invalidate(surahDetailProvider(surahNumber)),
          );
        },
        data: (detail) {
          if (detail.ayahs.isEmpty) {
            return const WaqodEmptyView(
              title: 'Ayat Tidak Tersedia',
              message: 'Data ayat untuk surah ini kosong.',
            );
          }

          return _SurahReaderBody(
            detail: detail,
            typography: typography,
            bookmarkedKeys: bookmarkedKeys,
            lastReadAyah: lastReadForSurah ?? initialAyah,
            audioState: audioState,
            onPlayAyah: (ayah) => _playFromAyah(ref, detail, ayah),
            onPlaySurah: () => _playFromAyah(ref, detail, detail.ayahs.first),
            onToggleBookmark: (ayah) => ref
                .read(quranBookmarksProvider.notifier)
                .toggle(
                  AyahBookmark(
                    surahNumber: detail.number,
                    surahName: detail.nameLatin,
                    ayahNumber: ayah.ayahNumber,
                    arabicText: ayah.arabicText,
                    translation: ayah.translation,
                    createdAt: DateTime.now(),
                  ),
                ),
            onMarkLastRead: (ayah) async {
              await ref.read(quranHistoryProvider.notifier).recordPosition(
                    surahNumber: detail.number,
                    surahName: detail.nameLatin,
                    ayahNumber: ayah.ayahNumber,
                  );
              ref.invalidate(homeDashboardProvider);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Ditandai terakhir dibaca: ${detail.nameLatin} ayat ${ayah.ayahNumber}',
                    ),
                  ),
                );
              }
            },
            onOpenTafsir: (ayah) {
              showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                builder: (_) => TafsirBottomSheet(
                  surahName: detail.nameLatin,
                  ayah: ayah,
                  initialSource: typography.tafsirSource,
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _playFromAyah(WidgetRef ref, SurahDetail detail, Ayah targetAyah) {
    final audioController = ref.read(audioPlayerProvider.notifier);
    final currentTrack = ref.read(audioPlayerProvider).currentTrack;

    if (currentTrack != null &&
        currentTrack.surahNumber == detail.number &&
        currentTrack.ayahNumber == targetAyah.ayahNumber) {
      audioController.togglePlayPause();
      return;
    }

    final playableAyahs = detail.ayahs
        .where((a) => a.audioUrl != null && a.audioUrl!.isNotEmpty)
        .toList();
    if (playableAyahs.isEmpty) return;

    final tracks = [
      for (final ayah in playableAyahs)
        AudioTrack(
          id: '${detail.number}:${ayah.ayahNumber}',
          title: '${detail.nameLatin} • Ayat ${ayah.ayahNumber}',
          subtitle: 'Murottal Surah ${detail.nameLatin}',
          url: ayah.audioUrl!,
          surahNumber: detail.number,
          ayahNumber: ayah.ayahNumber,
        ),
    ];

    final initialIndex = playableAyahs.indexWhere(
      (a) => a.ayahNumber == targetAyah.ayahNumber,
    );
    audioController.playQueue(
      tracks,
      initialIndex: initialIndex >= 0 ? initialIndex : 0,
    );
  }
}

class _SurahReaderBody extends StatelessWidget {
  const _SurahReaderBody({
    required this.detail,
    required this.typography,
    required this.bookmarkedKeys,
    required this.lastReadAyah,
    required this.audioState,
    required this.onPlayAyah,
    required this.onPlaySurah,
    required this.onToggleBookmark,
    required this.onMarkLastRead,
    required this.onOpenTafsir,
  });

  final SurahDetail detail;
  final QuranTypographySettings typography;
  final Set<String> bookmarkedKeys;
  final int? lastReadAyah;
  final AudioPlayerState audioState;
  final ValueChanged<Ayah> onPlayAyah;
  final VoidCallback onPlaySurah;
  final ValueChanged<Ayah> onToggleBookmark;
  final ValueChanged<Ayah> onMarkLastRead;
  final ValueChanged<Ayah> onOpenTafsir;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final showBismillah = detail.number != 1 && detail.number != 9;
    final hasAnyAudio = detail.ayahs.any(
      (a) => a.audioUrl != null && a.audioUrl!.isNotEmpty,
    );

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: ListView.separated(
          padding: const EdgeInsets.all(AppSpacing.s16),
          itemCount: detail.ayahs.length + 1,
          separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.s12),
          itemBuilder: (context, index) {
            if (index == 0) {
              return WaqodSurfaceCard(
                child: Column(
                  children: [
                    if (detail.nameArabic.isNotEmpty) ...[
                      Text(
                        detail.nameArabic,
                        textAlign: TextAlign.center,
                        textDirection: TextDirection.rtl,
                        style: AppTypography.quranTextStyle(
                          color: colorScheme.primary,
                          fontSize: 28,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s4),
                    ],
                    Text(
                      detail.nameLatin,
                      style: textTheme.titleLarge,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.s4),
                    Text(
                      '${detail.translation} • ${detail.numberOfAyahs} Ayat • ${detail.revelation}',
                      style: textTheme.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                    if (hasAnyAudio) ...[
                      const SizedBox(height: AppSpacing.s12),
                      OutlinedButton.icon(
                        onPressed: onPlaySurah,
                        icon: const Icon(Icons.play_arrow_rounded),
                        label: const Text('Putar Murottal'),
                      ),
                    ],
                    if (showBismillah) ...[
                      const SizedBox(height: AppSpacing.s16),
                      const Divider(),
                      const SizedBox(height: AppSpacing.s12),
                      Text(
                        'بِسْمِ اللّٰهِ الرَّحْمٰنِ الرَّحِيْمِ',
                        textAlign: TextAlign.center,
                        textDirection: TextDirection.rtl,
                        style: AppTypography.quranTextStyle(
                          color: colorScheme.onSurface,
                          fontSize: typography.arabicFontSize,
                        ),
                      ),
                    ],
                  ],
                ),
              );
            }

            final ayah = detail.ayahs[index - 1];
            final key = '${ayah.surahNumber}:${ayah.ayahNumber}';
            final isPlayingAyah =
                audioState.status == AudioPlaybackStatus.playing &&
                    audioState.currentTrack?.surahNumber == detail.number &&
                    audioState.currentTrack?.ayahNumber == ayah.ayahNumber;

            return AyahTile(
              ayah: ayah,
              arabicFontSize: typography.arabicFontSize,
              showTranslation: typography.showTranslation,
              isBookmarked: bookmarkedKeys.contains(key),
              isLastRead: lastReadAyah == ayah.ayahNumber,
              isPlaying: isPlayingAyah,
              onPlayAudio: (ayah.audioUrl != null && ayah.audioUrl!.isNotEmpty)
                  ? () => onPlayAyah(ayah)
                  : null,
              onToggleBookmark: () => onToggleBookmark(ayah),
              onMarkLastRead: () => onMarkLastRead(ayah),
              onOpenTafsir: () => onOpenTafsir(ayah),
            );
          },
        ),
      ),
    );
  }
}
