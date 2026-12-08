import 'package:waqod/core/network/api_result.dart';
import 'package:waqod/features/hadith/domain/entities/hadith.dart';

/// Repository contract for Hadith exploration, search, detail, and bookmarks.
abstract interface class HadithRepository {
  Future<ApiResult<HadithPageResult>> exploreHadiths({
    int page = 1,
    int limit = 15,
  });

  Future<ApiResult<HadithPageResult>> searchHadiths({
    required String keyword,
    int page = 1,
    int limit = 15,
  });

  Future<ApiResult<Hadith>> getHadithDetail(int id);

  Future<List<HadithBookmark>> getBookmarks();

  Future<void> toggleBookmark(HadithBookmark bookmark);
}
