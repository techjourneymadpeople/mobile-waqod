import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:waqod/app/theme/app_radius.dart';
import 'package:waqod/app/theme/app_spacing.dart';
import 'package:waqod/core/errors/app_exception.dart';
import 'package:waqod/features/quran/domain/entities/quran_reading_state.dart';
import 'package:waqod/features/quran/domain/entities/surah.dart';
import 'package:waqod/features/quran/presentation/providers/quran_providers.dart';
import 'package:waqod/shared/widgets/waqod_state_view.dart';
import 'package:waqod/shared/widgets/waqod_surface_card.dart';

/// Main Qur'an tab displaying the 114-surah list, search, bookmarks,
/// reading history, and continue reading shortcut.
class QuranPage extends ConsumerWidget {
  const QuranPage({
    super.key,
    required this.onOpenSurah,
  });

  final void Function(int surahNumber, {int? ayah}) onOpenSurah;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final surahsAsync = ref.watch(filteredSurahListProvider);
    final bookmarks = ref.watch(quranBookmarksProvider).valueOrNull ?? const [];
    final history = ref.watch(quranHistoryProvider).valueOrNull ?? const [];

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.s16,
                AppSpacing.s16,
                AppSpacing.s16,
                AppSpacing.s8,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    onChanged: (value) => ref
                        .read(surahSearchQueryProvider.notifier)
                        .setQuery(value),
                    decoration: const InputDecoration(
                      hintText: 'Cari surah atau arti...',
                      prefixIcon: Icon(Icons.search_rounded),
                      border: OutlineInputBorder(
                        borderRadius: AppRadius.mediumBorder,
                      ),
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s8),
                  Wrap(
                    spacing: AppSpacing.s8,
                    runSpacing: AppSpacing.s8,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () => _showBookmarksSheet(
                          context,
                          bookmarks,
                        ),
                        icon: const Icon(Icons.bookmark_outline_rounded),
                        label: Text('Bookmark (${bookmarks.length})'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => _showHistorySheet(
                          context,
                          history,
                        ),
                        icon: const Icon(Icons.history_rounded),
                        label: Text('Riwayat (${history.length})'),
                      ),
                    ],
                  ),
                  if (history.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.s8),
                    _ContinueReadingBanner(
                      entry: history.first,
                      onTap: () => onOpenSurah(
                        history.first.surahNumber,
                        ayah: history.first.ayahNumber,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Expanded(
              child: surahsAsync.when(
                loading: () =>
                    const WaqodLoadingView(message: 'Memuat daftar surah...'),
                error: (error, _) {
                  if (error is NetworkException &&
                      error.type == NetworkErrorType.connection) {
                    return WaqodOfflineView(
                      onRetry: () =>
                          ref.read(surahListProvider.notifier).refresh(),
                    );
                  }
                  final message = error is AppException
                      ? error.message
                      : 'Gagal memuat daftar surah.';
                  return WaqodErrorView(
                    message: message,
                    onRetry: () =>
                        ref.read(surahListProvider.notifier).refresh(),
                  );
                },
                data: (surahs) {
                  if (surahs.isEmpty) {
                    return const WaqodEmptyView(
                      icon: Icons.search_off_rounded,
                      title: 'Surah Tidak Ditemukan',
                      message: 'Coba kata kunci atau nomor surah lainnya.',
                    );
                  }
                  return RefreshIndicator(
                    onRefresh: () =>
                        ref.read(surahListProvider.notifier).refresh(),
                    child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.s16,
                        AppSpacing.s8,
                        AppSpacing.s16,
                        AppSpacing.s24,
                      ),
                      itemCount: surahs.length,
                      separatorBuilder: (_, __) =>
                          const SizedBox(height: AppSpacing.s8),
                      itemBuilder: (context, index) {
                        final surah = surahs[index];
                        return _SurahListTile(
                          surah: surah,
                          onTap: () => onOpenSurah(surah.number),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showBookmarksSheet(
    BuildContext context,
    List<AyahBookmark> bookmarks,
  ) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.s24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Bookmark Ayat',
                  style: Theme.of(sheetContext).textTheme.titleLarge,
                ),
                const SizedBox(height: AppSpacing.s12),
                if (bookmarks.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: AppSpacing.s24),
                    child: WaqodEmptyView(
                      icon: Icons.bookmark_border_rounded,
                      title: 'Belum Ada Bookmark',
                      message:
                          'Tandai ayat favorit saat membaca Al-Qur\'an untuk akses cepat.',
                    ),
                  )
                else
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 360),
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: bookmarks.length,
                      separatorBuilder: (_, __) =>
                          const SizedBox(height: AppSpacing.s8),
                      itemBuilder: (context, index) {
                        final item = bookmarks[index];
                        return WaqodSurfaceCard(
                          onTap: () {
                            Navigator.of(sheetContext).pop();
                            onOpenSurah(
                              item.surahNumber,
                              ayah: item.ayahNumber,
                            );
                          },
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${item.surahName} • Ayat ${item.ayahNumber}',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: AppSpacing.s4),
                              Text(
                                item.translation,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showHistorySheet(
    BuildContext context,
    List<ReadingHistoryEntry> history,
  ) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.s24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Riwayat Bacaan',
                  style: Theme.of(sheetContext).textTheme.titleLarge,
                ),
                const SizedBox(height: AppSpacing.s12),
                if (history.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: AppSpacing.s24),
                    child: WaqodEmptyView(
                      icon: Icons.history_rounded,
                      title: 'Belum Ada Riwayat',
                      message:
                          'Tandai posisi terakhir dibaca pada ayat untuk melanjutkannya nanti.',
                    ),
                  )
                else
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 360),
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: history.length,
                      separatorBuilder: (_, __) =>
                          const SizedBox(height: AppSpacing.s8),
                      itemBuilder: (context, index) {
                        final item = history[index];
                        return WaqodSurfaceCard(
                          onTap: () {
                            Navigator.of(sheetContext).pop();
                            onOpenSurah(
                              item.surahNumber,
                              ayah: item.ayahNumber,
                            );
                          },
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${item.surahName} • Ayat ${item.ayahNumber}',
                                  style:
                                      Theme.of(context).textTheme.titleMedium,
                                ),
                              ),
                              const Icon(Icons.chevron_right_rounded),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ContinueReadingBanner extends StatelessWidget {
  const _ContinueReadingBanner({
    required this.entry,
    required this.onTap,
  });

  final ReadingHistoryEntry entry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return WaqodSurfaceCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s16,
        vertical: AppSpacing.s12,
      ),
      child: Row(
        children: [
          Icon(Icons.bookmark_added_rounded, color: colorScheme.primary),
          const SizedBox(width: AppSpacing.s12),
          Expanded(
            child: Text(
              'Lanjut Baca: ${entry.surahName} • Ayat ${entry.ayahNumber}',
              style: textTheme.labelLarge,
            ),
          ),
          const Icon(Icons.chevron_right_rounded),
        ],
      ),
    );
  }
}

class _SurahListTile extends StatelessWidget {
  const _SurahListTile({
    required this.surah,
    required this.onTap,
  });

  final SurahSummary surah;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return WaqodSurfaceCard(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: colorScheme.primaryContainer,
              borderRadius: AppRadius.mediumBorder,
            ),
            child: Text(
              '${surah.number}',
              style: textTheme.labelLarge?.copyWith(
                color: colorScheme.onPrimaryContainer,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  surah.nameLatin,
                  style: textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.s4),
                Text(
                  '${surah.translation} • ${surah.numberOfAyahs} Ayat • ${surah.revelation}',
                  style: textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.s8),
          const Icon(Icons.chevron_right_rounded),
        ],
      ),
    );
  }
}
