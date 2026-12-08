import 'package:waqod/core/network/api_result.dart';
import 'package:waqod/features/quran/data/datasources/quran_local_datasource.dart';
import 'package:waqod/features/quran/data/datasources/quran_remote_datasource.dart';
import 'package:waqod/features/quran/domain/entities/quran_reading_state.dart';
import 'package:waqod/features/quran/domain/entities/surah.dart';
import 'package:waqod/features/quran/domain/repositories/quran_repository.dart';

/// Repository implementation coordinating MyQuran API v3 remote reads
/// with local persistence for bookmarks, reading history, and typography.
class QuranRepositoryImpl implements QuranRepository {
  QuranRepositoryImpl(
    this._remoteDataSource,
    this._localDataSource, {
    this.readOfflineSurahs,
    this.readOfflineSurahDetail,
  });

  final QuranRemoteDataSource _remoteDataSource;
  final QuranLocalDataSource _localDataSource;
  final Future<List<SurahSummary>?> Function()? readOfflineSurahs;
  final Future<SurahDetail?> Function(int surahNumber)? readOfflineSurahDetail;

  List<SurahSummary>? _cachedSurahs;
  final Map<int, SurahDetail> _cachedSurahDetails = {};

  @override
  Future<ApiResult<List<SurahSummary>>> getSurahs() async {
    if (_cachedSurahs != null) {
      return ApiSuccess<List<SurahSummary>>(_cachedSurahs!);
    }
    final offline = await readOfflineSurahs?.call();
    if (offline != null && offline.isNotEmpty) {
      _cachedSurahs = offline;
      return ApiSuccess<List<SurahSummary>>(offline);
    }
    final result = await _remoteDataSource.fetchSurahs();
    if (result case ApiSuccess(:final data)) {
      _cachedSurahs = data;
    }
    return result;
  }

  @override
  Future<ApiResult<SurahDetail>> getSurahDetail(int surahNumber) async {
    final cached = _cachedSurahDetails[surahNumber];
    if (cached != null) {
      return ApiSuccess<SurahDetail>(cached);
    }
    final offline = await readOfflineSurahDetail?.call(surahNumber);
    if (offline != null) {
      _cachedSurahDetails[surahNumber] = offline;
      return ApiSuccess<SurahDetail>(offline);
    }
    final result = await _remoteDataSource.fetchSurahDetail(surahNumber);
    if (result case ApiSuccess(:final data)) {
      _cachedSurahDetails[surahNumber] = data;
    }
    return result;
  }

  @override
  Future<List<AyahBookmark>> getBookmarks() => _localDataSource.getBookmarks();

  @override
  Future<void> toggleBookmark(AyahBookmark bookmark) =>
      _localDataSource.toggleBookmark(bookmark);

  @override
  Future<List<ReadingHistoryEntry>> getReadingHistory() =>
      _localDataSource.getReadingHistory();

  @override
  Future<ReadingHistoryEntry?> getLastReadingPosition() =>
      _localDataSource.getLastReadingPosition();

  @override
  Future<void> saveReadingPosition(ReadingHistoryEntry entry) =>
      _localDataSource.saveReadingPosition(entry);

  @override
  Future<QuranTypographySettings> getTypographySettings() =>
      _localDataSource.getTypographySettings();

  @override
  Future<void> saveTypographySettings(QuranTypographySettings settings) =>
      _localDataSource.saveTypographySettings(settings);
}
