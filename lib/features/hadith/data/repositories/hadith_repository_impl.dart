import 'package:waqod/core/network/api_result.dart';
import 'package:waqod/features/hadith/data/datasources/hadith_local_datasource.dart';
import 'package:waqod/features/hadith/data/datasources/hadith_remote_datasource.dart';
import 'package:waqod/features/hadith/domain/entities/hadith.dart';
import 'package:waqod/features/hadith/domain/repositories/hadith_repository.dart';

/// Repository implementation for Hadith explore, search, detail, and bookmarks.
class HadithRepositoryImpl implements HadithRepository {
  HadithRepositoryImpl(
    this._remoteDataSource,
    this._localDataSource, {
    this.readOfflineHadithPage,
    this.readOfflineHadithDetail,
  });

  final HadithRemoteDataSource _remoteDataSource;
  final HadithLocalDataSource _localDataSource;
  final Future<HadithPageResult?> Function({int page, int limit})?
      readOfflineHadithPage;
  final Future<Hadith?> Function(int id)? readOfflineHadithDetail;

  final Map<int, Hadith> _detailCache = {};

  @override
  Future<ApiResult<HadithPageResult>> exploreHadiths({
    int page = 1,
    int limit = 15,
  }) async {
    final offline =
        await readOfflineHadithPage?.call(page: page, limit: limit);
    if (offline != null) {
      return ApiSuccess<HadithPageResult>(offline);
    }
    return _remoteDataSource.exploreHadiths(page: page, limit: limit);
  }

  @override
  Future<ApiResult<HadithPageResult>> searchHadiths({
    required String keyword,
    int page = 1,
    int limit = 15,
  }) =>
      _remoteDataSource.searchHadiths(
        keyword: keyword,
        page: page,
        limit: limit,
      );

  @override
  Future<ApiResult<Hadith>> getHadithDetail(int id) async {
    final cached = _detailCache[id];
    if (cached != null) {
      return ApiSuccess<Hadith>(cached);
    }
    final offline = await readOfflineHadithDetail?.call(id);
    if (offline != null) {
      _detailCache[id] = offline;
      return ApiSuccess<Hadith>(offline);
    }
    final result = await _remoteDataSource.fetchHadithDetail(id);
    if (result case ApiSuccess(:final data)) {
      _detailCache[id] = data;
    }
    return result;
  }

  @override
  Future<List<HadithBookmark>> getBookmarks() => _localDataSource.getBookmarks();

  @override
  Future<void> toggleBookmark(HadithBookmark bookmark) =>
      _localDataSource.toggleBookmark(bookmark);
}
