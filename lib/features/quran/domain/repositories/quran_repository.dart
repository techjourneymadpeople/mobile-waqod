import 'package:waqod/core/network/api_result.dart';
import 'package:waqod/features/quran/domain/entities/quran_reading_state.dart';
import 'package:waqod/features/quran/domain/entities/surah.dart';

/// Repository contract for Quran data, bookmarks, reading history, and typography preferences.
abstract interface class QuranRepository {
  Future<ApiResult<List<SurahSummary>>> getSurahs();

  Future<ApiResult<SurahDetail>> getSurahDetail(int surahNumber);

  Future<List<AyahBookmark>> getBookmarks();

  Future<void> toggleBookmark(AyahBookmark bookmark);

  Future<List<ReadingHistoryEntry>> getReadingHistory();

  Future<ReadingHistoryEntry?> getLastReadingPosition();

  Future<void> saveReadingPosition(ReadingHistoryEntry entry);

  Future<QuranTypographySettings> getTypographySettings();

  Future<void> saveTypographySettings(QuranTypographySettings settings);
}
