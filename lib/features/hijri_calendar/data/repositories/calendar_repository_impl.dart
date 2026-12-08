import 'package:waqod/core/network/api_result.dart';
import 'package:waqod/features/hijri_calendar/data/datasources/calendar_remote_datasource.dart';
import 'package:waqod/features/hijri_calendar/domain/entities/calendar_date_info.dart';
import 'package:waqod/features/hijri_calendar/domain/repositories/calendar_repository.dart';

/// Repository implementation for Hijri calendar with in-memory session cache.
class CalendarRepositoryImpl implements CalendarRepository {
  CalendarRepositoryImpl(this._remoteDataSource);

  final CalendarRemoteDataSource _remoteDataSource;
  final Map<String, CalendarDateInfo> _cache = {};

  @override
  Future<ApiResult<CalendarDateInfo>> getToday() =>
      _remoteDataSource.fetchToday();

  @override
  Future<ApiResult<CalendarDateInfo>> gregorianToHijri(DateTime date) async {
    final key = _formatDate(date.year, date.month, date.day);
    final cached = _cache['g:$key'];
    if (cached != null) return ApiSuccess<CalendarDateInfo>(cached);

    final result = await _remoteDataSource.fetchGregorianToHijri(key);
    if (result case ApiSuccess(:final data)) {
      _cache['g:$key'] = data;
    }
    return result;
  }

  @override
  Future<ApiResult<CalendarDateInfo>> hijriToGregorian({
    required int year,
    required int month,
    required int day,
  }) async {
    final key = _formatDate(year, month, day);
    final cached = _cache['h:$key'];
    if (cached != null) return ApiSuccess<CalendarDateInfo>(cached);

    final result = await _remoteDataSource.fetchHijriToGregorian(key);
    if (result case ApiSuccess(:final data)) {
      _cache['h:$key'] = data;
    }
    return result;
  }

  static String _formatDate(int year, int month, int day) {
    final y = year.toString().padLeft(4, '0');
    final m = month.toString().padLeft(2, '0');
    final d = day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }
}
