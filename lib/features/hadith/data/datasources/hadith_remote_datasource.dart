import 'package:waqod/core/network/api_constants.dart';
import 'package:waqod/core/network/api_result.dart';
import 'package:waqod/core/network/dio_client.dart';
import 'package:waqod/features/hadith/data/models/hadith_api_models.dart';
import 'package:waqod/features/hadith/domain/entities/hadith.dart';

/// Remote data source for MyQuran API v3 Hadith endpoints.
class HadithRemoteDataSource {
  const HadithRemoteDataSource(this._dioClient);

  final DioClient _dioClient;

  Future<ApiResult<HadithPageResult>> exploreHadiths({
    int page = 1,
    int limit = 15,
  }) {
    return _dioClient.execute(() async {
      final response = await _dioClient.dio.get<Map<String, dynamic>>(
        ApiConstants.hadithExploreEndpoint,
        queryParameters: {'page': page, 'limit': limit},
      );
      final body = response.data;
      if (body == null) {
        throw const FormatException('Empty response from /hadis/enc/explore');
      }
      return HadithListResponseModel.fromJson(body).pageResult;
    });
  }

  Future<ApiResult<HadithPageResult>> searchHadiths({
    required String keyword,
    int page = 1,
    int limit = 15,
  }) {
    return _dioClient.execute(() async {
      final response = await _dioClient.dio.get<Map<String, dynamic>>(
        ApiConstants.hadithSearchEndpoint(keyword),
        queryParameters: {'page': page, 'limit': limit},
      );
      final body = response.data;
      if (body == null) {
        throw const FormatException('Empty response from /hadis/enc/cari');
      }
      return HadithListResponseModel.fromJson(body).pageResult;
    });
  }

  Future<ApiResult<Hadith>> fetchHadithDetail(int id) {
    return _dioClient.execute(() async {
      final response = await _dioClient.dio.get<Map<String, dynamic>>(
        ApiConstants.hadithShowEndpoint(id),
      );
      final body = response.data;
      if (body == null) {
        throw FormatException('Empty response from /hadis/enc/show/$id');
      }
      return HadithDetailResponseModel.fromJson(body).hadith;
    });
  }
}
