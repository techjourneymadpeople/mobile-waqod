import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:waqod/app/theme/app_radius.dart';
import 'package:waqod/app/theme/app_spacing.dart';
import 'package:waqod/core/errors/app_exception.dart';
import 'package:waqod/features/hadith/domain/entities/hadith.dart';
import 'package:waqod/features/hadith/presentation/providers/hadith_providers.dart';
import 'package:waqod/shared/widgets/waqod_state_view.dart';
import 'package:waqod/shared/widgets/waqod_surface_card.dart';

/// Hadith Management tab with explore collection, search, pagination, and bookmarks.
class HadithPage extends ConsumerStatefulWidget {
  const HadithPage({
    super.key,
    required this.onOpenHadith,
  });

  final ValueChanged<int> onOpenHadith;

  @override
  ConsumerState<HadithPage> createState() => _HadithPageState();
}

class _HadithPageState extends ConsumerState<HadithPage> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _submitSearch() {
    ref.read(hadithSearchQueryProvider.notifier).setQuery(_searchController.text);
  }

  void _clearSearch() {
    _searchController.clear();
    ref.read(hadithSearchQueryProvider.notifier).setQuery('');
  }

  @override
  Widget build(BuildContext context) {
    final listAsync = ref.watch(hadithListProvider);
    final bookmarks = ref.watch(hadithBookmarksProvider).valueOrNull ?? const [];
    final bookmarkedIds = bookmarks.map((b) => b.id).toSet();
    final activeQuery = ref.watch(hadithSearchQueryProvider).trim();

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
                    controller: _searchController,
                    textInputAction: TextInputAction.search,
                    onSubmitted: (_) => _submitSearch(),
                    decoration: InputDecoration(
                      hintText: 'Cari hadis (mis. niat, sabar)...',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: activeQuery.isNotEmpty ||
                              _searchController.text.isNotEmpty
                          ? IconButton(
                              onPressed: _clearSearch,
                              tooltip: 'Hapus Pencarian',
                              icon: const Icon(Icons.close_rounded),
                            )
                          : IconButton(
                              onPressed: _submitSearch,
                              tooltip: 'Cari Hadis',
                              icon: const Icon(Icons.arrow_forward_rounded),
                            ),
                      border: const OutlineInputBorder(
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
                        onPressed: () => _showBookmarksSheet(context, bookmarks),
                        icon: const Icon(Icons.bookmark_outline_rounded),
                        label: Text('Bookmark (${bookmarks.length})'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: listAsync.when(
                loading: () =>
                    const WaqodLoadingView(message: 'Memuat hadis...'),
                error: (error, _) {
                  if (error is NetworkException &&
                      error.type == NetworkErrorType.connection) {
                    return WaqodOfflineView(
                      onRetry: () =>
                          ref.read(hadithListProvider.notifier).refresh(),
                    );
                  }
                  final message = error is AppException
                      ? error.message
                      : 'Gagal memuat daftar hadis.';
                  return WaqodErrorView(
                    message: message,
                    onRetry: () =>
                        ref.read(hadithListProvider.notifier).refresh(),
                  );
                },
                data: (listState) {
                  if (listState.items.isEmpty) {
                    return WaqodEmptyView(
                      icon: Icons.search_off_rounded,
                      title: 'Hadis Tidak Ditemukan',
                      message: activeQuery.isNotEmpty
                          ? 'Tidak ada hasil untuk "$activeQuery".'
                          : 'Belum ada hadis yang tersedia.',
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: () =>
                        ref.read(hadithListProvider.notifier).refresh(),
                    child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.s16,
                        AppSpacing.s8,
                        AppSpacing.s16,
                        AppSpacing.s24,
                      ),
                      itemCount: listState.items.length + 1,
                      separatorBuilder: (_, __) =>
                          const SizedBox(height: AppSpacing.s12),
                      itemBuilder: (context, index) {
                        if (index == listState.items.length) {
                          return _PaginationFooter(
                            state: listState,
                            onLoadMore: () => ref
                                .read(hadithListProvider.notifier)
                                .loadMore(),
                          );
                        }

                        final hadith = listState.items[index];
                        final isBookmarked = bookmarkedIds.contains(hadith.id);
                        return _HadithListCard(
                          hadith: hadith,
                          isBookmarked: isBookmarked,
                          onTap: () => widget.onOpenHadith(hadith.id),
                          onToggleBookmark: () => ref
                              .read(hadithBookmarksProvider.notifier)
                              .toggle(
                                HadithBookmark(
                                  id: hadith.id,
                                  arabicText: hadith.arabicText,
                                  indonesianText: hadith.indonesianText,
                                  grade: hadith.grade,
                                  takhrij: hadith.takhrij,
                                  createdAt: DateTime.now(),
                                ),
                              ),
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
    List<HadithBookmark> bookmarks,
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
                  'Bookmark Hadis',
                  style: Theme.of(sheetContext).textTheme.titleLarge,
                ),
                const SizedBox(height: AppSpacing.s12),
                if (bookmarks.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: AppSpacing.s24),
                    child: WaqodEmptyView(
                      icon: Icons.bookmark_border_rounded,
                      title: 'Belum Ada Bookmark',
                      message: 'Simpan hadis pilihan untuk dibaca kembali.',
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
                            widget.onOpenHadith(item.id);
                          },
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Hadis #${item.id}',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: AppSpacing.s4),
                              Text(
                                item.indonesianText,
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
}

class _HadithListCard extends StatelessWidget {
  const _HadithListCard({
    required this.hadith,
    required this.isBookmarked,
    required this.onTap,
    required this.onToggleBookmark,
  });

  final Hadith hadith;
  final bool isBookmarked;
  final VoidCallback onTap;
  final VoidCallback onToggleBookmark;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return WaqodSurfaceCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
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
                      'Hadis #${hadith.id}',
                      style: textTheme.labelMedium?.copyWith(
                        color: colorScheme.onPrimaryContainer,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (hadith.grade != null && hadith.grade!.isNotEmpty) ...[
                    const SizedBox(width: AppSpacing.s8),
                    Flexible(
                      child: Text(
                        hadith.grade!,
                        style: textTheme.labelMedium,
                      ),
                    ),
                  ],
                ],
              ),
              IconButton(
                onPressed: onToggleBookmark,
                tooltip: isBookmarked ? 'Hapus Bookmark' : 'Simpan Bookmark',
                icon: Icon(
                  isBookmarked
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_border_rounded,
                  color: isBookmarked ? colorScheme.primary : null,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s8),
          Text(
            hadith.indonesianText,
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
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

class _PaginationFooter extends StatelessWidget {
  const _PaginationFooter({
    required this.state,
    required this.onLoadMore,
  });

  final HadithListState state;
  final VoidCallback onLoadMore;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    if (state.isLoadingMore) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: AppSpacing.s16),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (state.loadMoreError != null) {
      return Column(
        children: [
          Text(
            state.loadMoreError!,
            style: textTheme.bodyMedium?.copyWith(color: colorScheme.error),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.s8),
          OutlinedButton(
            onPressed: onLoadMore,
            child: const Text('Coba Muat Lagi'),
          ),
        ],
      );
    }

    if (!state.hasNext) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.s8),
        child: Text(
          'Halaman ${state.currentPage} dari ${state.totalPages}',
          style: textTheme.labelMedium,
          textAlign: TextAlign.center,
        ),
      );
    }

    return OutlinedButton(
      onPressed: onLoadMore,
      child: Text(
        'Muat Lebih Banyak (${state.currentPage}/${state.totalPages})',
      ),
    );
  }
}
