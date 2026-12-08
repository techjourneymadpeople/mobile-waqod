import 'package:waqod/core/network/api_constants.dart';
import 'package:waqod/core/network/api_result.dart';
import 'package:waqod/core/network/dio_client.dart';
import 'package:waqod/features/prayer/data/models/prayer_api_models.dart';
import 'package:waqod/features/prayer/domain/entities/prayer_models.dart';

/// Remote data source for MyQuran API v3 prayer cities and schedules.
class PrayerRemoteDataSource {
  const PrayerRemoteDataSource(this._dioClient);

  final DioClient _dioClient;

  Future<ApiResult<List<PrayerCity>>> fetchAllCities() {
    return _dioClient.execute(() async {
      final response = await _dioClient.dio.get<Map<String, dynamic>>(
        ApiConstants.prayerCitiesAllEndpoint,
      );
      final body = response.data;
      if (body == null) {
        throw const FormatException('Empty response from /sholat/kabkota/semua');
      }
      return PrayerCitiesResponseModel.fromJson(body).cities;
    });
  }

  Future<ApiResult<List<PrayerCity>>> searchCities(String keyword) {
    return _dioClient.execute(() async {
      final response = await _dioClient.dio.get<Map<String, dynamic>>(
        ApiConstants.prayerCitySearchEndpoint(keyword),
      );
      final body = response.data;
      if (body == null) {
        throw const FormatException('Empty response from city search');
      }
      return PrayerCitiesResponseModel.fromJson(body).cities;
    });
  }

  Future<ApiResult<PrayerMonthScheduleResponseModel>> fetchMonthlySchedule({
    required String cityId,
    required String period,
  }) {
    return _dioClient.execute(() async {
      final response = await _dioClient.dio.get<Map<String, dynamic>>(
        ApiConstants.prayerSchedulePeriodEndpoint(cityId, period),
      );
      final body = response.data;
      if (body == null) {
        throw const FormatException('Empty response from prayer schedule');
      }
      return PrayerMonthScheduleResponseModel.fromJson(body);
    });
  }
}
