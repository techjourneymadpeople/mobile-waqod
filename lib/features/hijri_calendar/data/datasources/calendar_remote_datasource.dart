import 'package:waqod/core/network/api_constants.dart';
import 'package:waqod/core/network/api_result.dart';
import 'package:waqod/core/network/dio_client.dart';
import 'package:waqod/features/hijri_calendar/data/models/calendar_api_models.dart';
import 'package:waqod/features/hijri_calendar/domain/entities/calendar_date_info.dart';

/// Remote data source for MyQuran API v3 Hijri calendar endpoints.
class CalendarRemoteDataSource {
  const CalendarRemoteDataSource(this._dioClient);

  final DioClient _dioClient;

  Future<ApiResult<CalendarDateInfo>> fetchToday() {
    return _dioClient.execute(() async {
      final response = await _dioClient.dio.get<Map<String, dynamic>>(
        ApiConstants.calendarTodayEndpoint,
      );
      final body = response.data;
      if (body == null) {
        throw const FormatException('Empty response from /cal/today');
      }
      return CalendarConversionResponseModel.fromJson(body).info;
    });
  }

  Future<ApiResult<CalendarDateInfo>> fetchGregorianToHijri(String yyyyMmDd) {
    return _dioClient.execute(() async {
      final response = await _dioClient.dio.get<Map<String, dynamic>>(
        ApiConstants.calendarGregorianToHijriEndpoint(yyyyMmDd),
      );
      final body = response.data;
      if (body == null) {
        throw FormatException('Empty response from /cal/hijr/$yyyyMmDd');
      }
      return CalendarConversionResponseModel.fromJson(body).info;
    });
  }

  Future<ApiResult<CalendarDateInfo>> fetchHijriToGregorian(String yyyyMmDd) {
    return _dioClient.execute(() async {
      final response = await _dioClient.dio.get<Map<String, dynamic>>(
        ApiConstants.calendarHijriToGregorianEndpoint(yyyyMmDd),
      );
      final body = response.data;
      if (body == null) {
        throw FormatException('Empty response from /cal/ce/$yyyyMmDd');
      }
      return CalendarConversionResponseModel.fromJson(body).info;
    });
  }
}
