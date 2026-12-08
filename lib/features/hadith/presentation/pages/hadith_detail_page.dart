import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:waqod/app/theme/app_radius.dart';
import 'package:waqod/app/theme/app_spacing.dart';
import 'package:waqod/app/theme/app_typography.dart';
import 'package:waqod/core/errors/app_exception.dart';
import 'package:waqod/features/hadith/domain/entities/hadith.dart';
import 'package:waqod/features/hadith/presentation/providers/hadith_providers.dart';
import 'package:waqod/shared/widgets/waqod_state_view.dart';
import 'package:waqod/shared/widgets/waqod_surface_card.dart';

/// Displays full Hadith detail including Arabic text, translation, grade,
/// takhrij, optional hikmah, bookmarking, and prev/next navigation.
class HadithDetailPage extends ConsumerWidget {
  const HadithDetailPage({
    super.key,
    required this.hadithId,
    required this.onNavigateHadith,
  });

  final int hadithId;
  final ValueChanged<int> onNavigateHadith;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detailAsync = ref.watch(hadithDetailProvider(hadithId));
    final bookmarks = ref.watch(hadithBookmarksProvider).valueOrNull ?? const [];
    final isBookmarked = bookmarks.any((b) => b.id == hadithId);

    return Scaffold(
      appBar: AppBar(
        title: Text('Hadis #$hadithId'),
        actions: [
          if (detailAsync.valueOrNull case final hadith?)
            IconButton(
              onPressed: () => ref.read(hadithBookmarksProvider.notifier).toggle(
                    HadithBookmark(
                      id: hadith.id,
                      arabicText: hadith.arabicText,
                      indonesianText: hadith.indonesianText,
                      grade: hadith.grade,
                      takhrij: hadith.takhrij,
                      createdAt: DateTime.now(),
                    ),
                  ),
              tooltip: isBookmarked ? 'Hapus Bookmark' : 'Simpan Bookmark',
              icon: Icon(
                isBookmarked
                    ? Icons.bookmark_rounded
                    : Icons.bookmark_border_rounded,
              ),
            ),
          const SizedBox(width: AppSpacing.s4),
        ],
      ),
      body: detailAsync.when(
        loading: () => const WaqodLoadingView(message: 'Memuat detail hadis...'),
        error: (error, _) {
          if (error is NetworkException &&
              error.type == NetworkErrorType.connection) {
            return WaqodOfflineView(
              onRetry: () => ref.invalidate(hadithDetailProvider(hadithId)),
            );
          }
          final message = error is AppException
              ? error.message
              : 'Gagal memuat detail hadis.';
          return WaqodErrorView(
            message: message,
            onRetry: () => ref.invalidate(hadithDetailProvider(hadithId)),
          );
        },
        data: (hadith) => _HadithDetailBody(
          hadith: hadith,
          onNavigateHadith: onNavigateHadith,
        ),
      ),
    );
  }
}

class _HadithDetailBody extends StatelessWidget {
  const _HadithDetailBody({
    required this.hadith,
    required this.onNavigateHadith,
  });

  final Hadith hadith;
  final ValueChanged<int> onNavigateHadith;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.s16),
          children: [
            Wrap(
              spacing: AppSpacing.s8,
              runSpacing: AppSpacing.s8,
              children: [
                if (hadith.grade != null && hadith.grade!.isNotEmpty)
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
                      hadith.grade!,
                      style: textTheme.labelMedium?.copyWith(
                        color: colorScheme.onPrimaryContainer,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                if (hadith.takhrij != null && hadith.takhrij!.isNotEmpty)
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
                      hadith.takhrij!,
                      style: textTheme.labelMedium,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.s12),
            if (hadith.arabicText.isNotEmpty) ...[
              WaqodSurfaceCard(
                child: Text(
                  hadith.arabicText,
                  textAlign: TextAlign.right,
                  textDirection: TextDirection.rtl,
                  style: AppTypography.quranTextStyle(
                    color: colorScheme.onSurface,
                    fontSize: 22,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.s12),
            ],
            WaqodSurfaceCard(
              child: Text(
                hadith.indonesianText,
                style: textTheme.bodyLarge,
              ),
            ),
            if (hadith.hikmah != null && hadith.hikmah!.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.s12),
              WaqodSurfaceCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Hikmah', style: textTheme.titleMedium),
                    const SizedBox(height: AppSpacing.s8),
                    Text(hadith.hikmah!, style: textTheme.bodyMedium),
                  ],
                ),
              ),
            ],
            if (hadith.prevId != null || hadith.nextId != null) ...[
              const SizedBox(height: AppSpacing.s16),
              Wrap(
                spacing: AppSpacing.s12,
                runSpacing: AppSpacing.s8,
                alignment: WrapAlignment.spaceBetween,
                children: [
                  if (hadith.prevId != null)
                    OutlinedButton.icon(
                      onPressed: () => onNavigateHadith(hadith.prevId!),
                      icon: const Icon(Icons.arrow_back_rounded),
                      label: const Text('Sebelumnya'),
                    )
                  else
                    const SizedBox.shrink(),
                  if (hadith.nextId != null)
                    OutlinedButton.icon(
                      onPressed: () => onNavigateHadith(hadith.nextId!),
                      icon: const Icon(Icons.arrow_forward_rounded),
                      label: const Text('Berikutnya'),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
