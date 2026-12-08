import 'package:waqod/core/network/api_result.dart';
import 'package:waqod/features/hijri_calendar/domain/entities/calendar_date_info.dart';

/// Repository contract for Hijri calendar and date conversions.
abstract interface class CalendarRepository {
  Future<ApiResult<CalendarDateInfo>> getToday();

  Future<ApiResult<CalendarDateInfo>> gregorianToHijri(DateTime date);

  Future<ApiResult<CalendarDateInfo>> hijriToGregorian({
    required int year,
    required int month,
    required int day,
  });
}
