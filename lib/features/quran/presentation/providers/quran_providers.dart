import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:waqod/core/network/api_result.dart';
import 'package:waqod/core/network/dio_client.dart';
import 'package:waqod/core/services/preferences_service.dart';
import 'package:waqod/features/offline_content/presentation/providers/offline_content_providers.dart';
import 'package:waqod/features/quran/data/datasources/quran_local_datasource.dart';
import 'package:waqod/features/quran/data/datasources/quran_remote_datasource.dart';
import 'package:waqod/features/quran/data/repositories/quran_repository_impl.dart';
import 'package:waqod/features/quran/domain/entities/quran_reading_state.dart';
import 'package:waqod/features/quran/domain/entities/surah.dart';
import 'package:waqod/features/quran/domain/repositories/quran_repository.dart';

final quranRemoteDataSourceProvider = Provider<QuranRemoteDataSource>((ref) {
  return QuranRemoteDataSource(ref.watch(dioClientProvider));
});

final quranLocalDataSourceProvider = Provider<QuranLocalDataSource>((ref) {
  return QuranLocalDataSource(ref.watch(sharedPreferencesProvider));
});

final quranRepositoryProvider = Provider<QuranRepository>((ref) {
  final offlineRepo = ref.watch(offlineContentRepositoryProvider);
  return QuranRepositoryImpl(
    ref.watch(quranRemoteDataSourceProvider),
    ref.watch(quranLocalDataSourceProvider),
    readOfflineSurahs: offlineRepo.readOfflineSurahs,
    readOfflineSurahDetail: offlineRepo.readOfflineSurahDetail,
  );
});

class SurahListNotifier extends AsyncNotifier<List<SurahSummary>> {
  @override
  Future<List<SurahSummary>> build() => _load();

  Future<List<SurahSummary>> _load() async {
    final result = await ref.read(quranRepositoryProvider).getSurahs();
    return switch (result) {
      ApiSuccess(:final data) => data,
      ApiFailure(:final exception) => throw exception,
    };
  }

  Future<void> refresh() async {
    state = const AsyncLoading<List<SurahSummary>>();
    state = await AsyncValue.guard(_load);
  }
}

final surahListProvider =
    AsyncNotifierProvider<SurahListNotifier, List<SurahSummary>>(
  SurahListNotifier.new,
);

class SurahSearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void setQuery(String value) => state = value;
}

final surahSearchQueryProvider =
    NotifierProvider<SurahSearchQueryNotifier, String>(
  SurahSearchQueryNotifier.new,
);

final filteredSurahListProvider = Provider<AsyncValue<List<SurahSummary>>>((ref) {
  final listAsync = ref.watch(surahListProvider);
  final query = ref.watch(surahSearchQueryProvider).trim().toLowerCase();

  return listAsync.whenData((surahs) {
    if (query.isEmpty) return surahs;
    return surahs.where((surah) {
      return surah.nameLatin.toLowerCase().contains(query) ||
          surah.translation.toLowerCase().contains(query) ||
          surah.number.toString() == query;
    }).toList();
  });
});

final surahDetailProvider =
    FutureProvider.family<SurahDetail, int>((ref, surahNumber) async {
  final result =
      await ref.watch(quranRepositoryProvider).getSurahDetail(surahNumber);
  return switch (result) {
    ApiSuccess(:final data) => data,
    ApiFailure(:final exception) => throw exception,
  };
});

class QuranBookmarksNotifier extends AsyncNotifier<List<AyahBookmark>> {
  @override
  Future<List<AyahBookmark>> build() {
    return ref.read(quranRepositoryProvider).getBookmarks();
  }

  Future<void> toggle(AyahBookmark bookmark) async {
    final repo = ref.read(quranRepositoryProvider);
    await repo.toggleBookmark(bookmark);
    state = AsyncData<List<AyahBookmark>>(await repo.getBookmarks());
  }
}

final quranBookmarksProvider =
    AsyncNotifierProvider<QuranBookmarksNotifier, List<AyahBookmark>>(
  QuranBookmarksNotifier.new,
);

class QuranHistoryNotifier extends AsyncNotifier<List<ReadingHistoryEntry>> {
  @override
  Future<List<ReadingHistoryEntry>> build() {
    return ref.read(quranRepositoryProvider).getReadingHistory();
  }

  Future<void> recordPosition({
    required int surahNumber,
    required String surahName,
    required int ayahNumber,
  }) async {
    final repo = ref.read(quranRepositoryProvider);
    await repo.saveReadingPosition(
      ReadingHistoryEntry(
        surahNumber: surahNumber,
        surahName: surahName,
        ayahNumber: ayahNumber,
        updatedAt: DateTime.now(),
      ),
    );
    state = AsyncData<List<ReadingHistoryEntry>>(await repo.getReadingHistory());
  }
}

final quranHistoryProvider =
    AsyncNotifierProvider<QuranHistoryNotifier, List<ReadingHistoryEntry>>(
  QuranHistoryNotifier.new,
);

class QuranTypographyNotifier extends AsyncNotifier<QuranTypographySettings> {
  @override
  Future<QuranTypographySettings> build() {
    return ref.read(quranRepositoryProvider).getTypographySettings();
  }

  Future<void> setArabicFontSize(double size) async {
    final current = state.valueOrNull ?? const QuranTypographySettings();
    final updated = current.copyWith(arabicFontSize: size);
    state = AsyncData<QuranTypographySettings>(updated);
    await ref.read(quranRepositoryProvider).saveTypographySettings(updated);
  }

  Future<void> setShowTranslation(bool show) async {
    final current = state.valueOrNull ?? const QuranTypographySettings();
    final updated = current.copyWith(showTranslation: show);
    state = AsyncData<QuranTypographySettings>(updated);
    await ref.read(quranRepositoryProvider).saveTypographySettings(updated);
  }

  Future<void> setTafsirSource(TafsirSource source) async {
    final current = state.valueOrNull ?? const QuranTypographySettings();
    final updated = current.copyWith(tafsirSource: source);
    state = AsyncData<QuranTypographySettings>(updated);
    await ref.read(quranRepositoryProvider).saveTypographySettings(updated);
  }
}

final quranTypographyProvider =
    AsyncNotifierProvider<QuranTypographyNotifier, QuranTypographySettings>(
  QuranTypographyNotifier.new,
);
