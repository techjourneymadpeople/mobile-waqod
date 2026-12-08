import 'package:waqod/core/network/api_constants.dart';
import 'package:waqod/core/network/api_result.dart';
import 'package:waqod/core/network/dio_client.dart';
import 'package:waqod/features/home/data/models/home_api_models.dart';
import 'package:waqod/features/home/domain/entities/home_dashboard.dart';

/// Remote data source for Home Dashboard endpoints on MyQuran API v3.
class HomeRemoteDataSource {
  const HomeRemoteDataSource(this._dioClient);

  final DioClient _dioClient;

  Future<ApiResult<HijriDateSummary>> fetchHijriToday() {
    return _dioClient.execute(() async {
      final response = await _dioClient.dio.get<Map<String, dynamic>>(
        ApiConstants.calendarTodayEndpoint,
      );
      final body = response.data;
      if (body == null) {
        throw const FormatException('Empty response from /cal/today');
      }
      return CalTodayResponseModel.fromJson(body).summary;
    });
  }

  Future<ApiResult<PrayerSummary>> fetchPrayerSummaryToday({
    required String cityId,
    DateTime? now,
  }) {
    return _dioClient.execute(() async {
      final response = await _dioClient.dio.get<Map<String, dynamic>>(
        ApiConstants.prayerScheduleTodayEndpoint(cityId),
      );
      final body = response.data;
      if (body == null) {
        throw const FormatException('Empty response from prayer schedule');
      }
      return PrayerScheduleTodayResponseModel.fromJson(body, now: now).summary;
    });
  }

  Future<ApiResult<DailyAyah>> fetchDailyAyah() {
    return _dioClient.execute(() async {
      final response = await _dioClient.dio.get<Map<String, dynamic>>(
        ApiConstants.quranRandomEndpoint,
      );
      final body = response.data;
      if (body == null) {
        throw const FormatException('Empty response from /quran/random');
      }
      return RandomAyahResponseModel.fromJson(body).ayah;
    });
  }

  Future<ApiResult<DailyHadith>> fetchDailyHadith() {
    return _dioClient.execute(() async {
      final response = await _dioClient.dio.get<Map<String, dynamic>>(
        ApiConstants.hadithEncRandomEndpoint,
      );
      final body = response.data;
      if (body == null) {
        throw const FormatException('Empty response from /hadis/enc/random');
      }
      return RandomHadithResponseModel.fromJson(body).hadith;
    });
  }
}
