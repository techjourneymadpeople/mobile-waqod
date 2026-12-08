import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:waqod/core/network/api_result.dart';
import 'package:waqod/core/network/dio_client.dart';
import 'package:waqod/core/services/preferences_service.dart';
import 'package:waqod/features/hadith/data/datasources/hadith_local_datasource.dart';
import 'package:waqod/features/hadith/data/datasources/hadith_remote_datasource.dart';
import 'package:waqod/features/hadith/data/repositories/hadith_repository_impl.dart';
import 'package:waqod/features/hadith/domain/entities/hadith.dart';
import 'package:waqod/features/hadith/domain/repositories/hadith_repository.dart';
import 'package:waqod/features/offline_content/presentation/providers/offline_content_providers.dart';

final hadithRemoteDataSourceProvider = Provider<HadithRemoteDataSource>((ref) {
  return HadithRemoteDataSource(ref.watch(dioClientProvider));
});

final hadithLocalDataSourceProvider = Provider<HadithLocalDataSource>((ref) {
  return HadithLocalDataSource(ref.watch(sharedPreferencesProvider));
});

final hadithRepositoryProvider = Provider<HadithRepository>((ref) {
  final offlineRepo = ref.watch(offlineContentRepositoryProvider);
  return HadithRepositoryImpl(
    ref.watch(hadithRemoteDataSourceProvider),
    ref.watch(hadithLocalDataSourceProvider),
    readOfflineHadithPage: offlineRepo.readOfflineHadithPage,
    readOfflineHadithDetail: offlineRepo.readOfflineHadithDetail,
  );
});

class HadithSearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void setQuery(String value) => state = value;
}

final hadithSearchQueryProvider =
    NotifierProvider<HadithSearchQueryNotifier, String>(
  HadithSearchQueryNotifier.new,
);

/// Paginated UI state for Hadith explore and search results.
class HadithListState {
  const HadithListState({
    required this.items,
    required this.currentPage,
    required this.totalPages,
    required this.hasNext,
    this.isLoadingMore = false,
    this.loadMoreError,
  });

  final List<Hadith> items;
  final int currentPage;
  final int totalPages;
  final bool hasNext;
  final bool isLoadingMore;
  final String? loadMoreError;

  HadithListState copyWith({
    List<Hadith>? items,
    int? currentPage,
    int? totalPages,
    bool? hasNext,
    bool? isLoadingMore,
    String? loadMoreError,
    bool clearLoadMoreError = false,
  }) {
    return HadithListState(
      items: items ?? this.items,
      currentPage: currentPage ?? this.currentPage,
      totalPages: totalPages ?? this.totalPages,
      hasNext: hasNext ?? this.hasNext,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      loadMoreError:
          clearLoadMoreError ? null : (loadMoreError ?? this.loadMoreError),
    );
  }
}

class HadithListNotifier extends AsyncNotifier<HadithListState> {
  @override
  Future<HadithListState> build() async {
    final query = ref.watch(hadithSearchQueryProvider).trim();
    return _fetchPage(query: query, page: 1);
  }

  Future<HadithListState> _fetchPage({
    required String query,
    required int page,
  }) async {
    final repo = ref.read(hadithRepositoryProvider);
    final result = query.isEmpty
        ? await repo.exploreHadiths(page: page)
        : await repo.searchHadiths(keyword: query, page: page);

    return switch (result) {
      ApiSuccess(:final data) => HadithListState(
          items: data.items,
          currentPage: data.currentPage,
          totalPages: data.totalPages,
          hasNext: data.hasNext,
        ),
      ApiFailure(:final exception) => throw exception,
    };
  }

  Future<void> refresh() async {
    final query = ref.read(hadithSearchQueryProvider).trim();
    state = const AsyncLoading<HadithListState>();
    state = await AsyncValue.guard(() => _fetchPage(query: query, page: 1));
  }

  Future<void> loadMore() async {
    final current = state.valueOrNull;
    if (current == null || !current.hasNext || current.isLoadingMore) return;

    state = AsyncData<HadithListState>(
      current.copyWith(isLoadingMore: true, clearLoadMoreError: true),
    );

    final query = ref.read(hadithSearchQueryProvider).trim();
    final repo = ref.read(hadithRepositoryProvider);
    final nextPage = current.currentPage + 1;

    final result = query.isEmpty
        ? await repo.exploreHadiths(page: nextPage)
        : await repo.searchHadiths(keyword: query, page: nextPage);

    switch (result) {
      case ApiSuccess(:final data):
        state = AsyncData<HadithListState>(
          current.copyWith(
            items: [...current.items, ...data.items],
            currentPage: data.currentPage,
            totalPages: data.totalPages,
            hasNext: data.hasNext,
            isLoadingMore: false,
          ),
        );
      case ApiFailure(:final exception):
        state = AsyncData<HadithListState>(
          current.copyWith(isLoadingMore: false, loadMoreError: exception.message),
        );
    }
  }
}

final hadithListProvider =
    AsyncNotifierProvider<HadithListNotifier, HadithListState>(
  HadithListNotifier.new,
);

final hadithDetailProvider =
    FutureProvider.family<Hadith, int>((ref, id) async {
  final result = await ref.watch(hadithRepositoryProvider).getHadithDetail(id);
  return switch (result) {
    ApiSuccess(:final data) => data,
    ApiFailure(:final exception) => throw exception,
  };
});

class HadithBookmarksNotifier extends AsyncNotifier<List<HadithBookmark>> {
  @override
  Future<List<HadithBookmark>> build() {
    return ref.read(hadithRepositoryProvider).getBookmarks();
  }

  Future<void> toggle(HadithBookmark bookmark) async {
    final repo = ref.read(hadithRepositoryProvider);
    await repo.toggleBookmark(bookmark);
    state = AsyncData<List<HadithBookmark>>(await repo.getBookmarks());
  }
}

final hadithBookmarksProvider =
    AsyncNotifierProvider<HadithBookmarksNotifier, List<HadithBookmark>>(
  HadithBookmarksNotifier.new,
);
