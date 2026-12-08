import 'package:waqod/core/network/api_constants.dart';
import 'package:waqod/core/network/api_result.dart';
import 'package:waqod/core/network/dio_client.dart';
import 'package:waqod/features/quran/data/models/quran_api_models.dart';
import 'package:waqod/features/quran/domain/entities/surah.dart';

/// Remote data source for Quran endpoints on MyQuran API v3.
class QuranRemoteDataSource {
  const QuranRemoteDataSource(this._dioClient);

  final DioClient _dioClient;

  Future<ApiResult<List<SurahSummary>>> fetchSurahs() {
    return _dioClient.execute(() async {
      final response = await _dioClient.dio.get<Map<String, dynamic>>(
        ApiConstants.quranSurahsEndpoint,
      );
      final body = response.data;
      if (body == null) {
        throw const FormatException('Empty response from /quran');
      }
      return SurahListResponseModel.fromJson(body).surahs;
    });
  }

  Future<ApiResult<SurahDetail>> fetchSurahDetail(int surahNumber) {
    return _dioClient.execute(() async {
      final response = await _dioClient.dio.get<Map<String, dynamic>>(
        ApiConstants.quranSurahDetailEndpoint(surahNumber),
      );
      final body = response.data;
      if (body == null) {
        throw FormatException('Empty response from /quran/$surahNumber');
      }
      return SurahDetailResponseModel.fromJson(body).detail;
    });
  }
}
