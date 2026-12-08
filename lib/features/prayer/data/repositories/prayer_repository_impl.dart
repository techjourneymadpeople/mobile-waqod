import 'package:waqod/core/network/api_result.dart';
import 'package:waqod/features/prayer/data/datasources/prayer_local_datasource.dart';
import 'package:waqod/features/prayer/data/datasources/prayer_remote_datasource.dart';
import 'package:waqod/features/prayer/domain/entities/prayer_models.dart';
import 'package:waqod/features/prayer/domain/repositories/prayer_repository.dart';

/// Repository implementation for prayer cities, schedules, caching, and settings.
///
/// Fetching a schedule never schedules notifications automatically.
class PrayerRepositoryImpl implements PrayerRepository {
  PrayerRepositoryImpl(
    this._remoteDataSource,
    this._localDataSource,
  );

  final PrayerRemoteDataSource _remoteDataSource;
  final PrayerLocalDataSource _localDataSource;

  List<PrayerCity>? _cachedCities;

  @override
  Future<ApiResult<List<PrayerCity>>> getCities({String? keyword}) async {
    final trimmed = keyword?.trim() ?? '';
    if (trimmed.isNotEmpty) {
      if (_cachedCities != null) {
        final lower = trimmed.toLowerCase();
        final filtered = _cachedCities!
            .where((c) => c.name.toLowerCase().contains(lower))
            .toList();
        return ApiSuccess<List<PrayerCity>>(filtered);
      }
      return _remoteDataSource.searchCities(trimmed);
    }

    if (_cachedCities != null) {
      return ApiSuccess<List<PrayerCity>>(_cachedCities!);
    }

    final result = await _remoteDataSource.fetchAllCities();
    if (result case ApiSuccess(:final data)) {
      _cachedCities = data;
    }
    return result;
  }

  @override
  Future<ApiResult<PrayerScheduleResult>> getTodaySchedule({
    required PrayerCity city,
    DateTime? now,
  }) async {
    final targetDate = now ?? DateTime.now();
    final period =
        '${targetDate.year}-${targetDate.month.toString().padLeft(2, '0')}';
    final dateKey =
        '$period-${targetDate.day.toString().padLeft(2, '0')}';

    final remoteResult = await _remoteDataSource.fetchMonthlySchedule(
      cityId: city.id,
      period: period,
    );

    if (remoteResult case ApiSuccess(:final data)) {
      await _localDataSource.cacheMonthlySchedule(
        cityId: city.id,
        period: period,
        provinceName: data.provinceName,
        schedulesByDate: data.schedulesByDate,
      );

      final todaySchedule =
          data.schedulesByDate[dateKey] ?? data.schedulesByDate.values.first;
      return ApiSuccess<PrayerScheduleResult>(
        PrayerScheduleResult(
          city: city,
          provinceName: data.provinceName,
          schedule: todaySchedule,
          isFromCache: false,
        ),
      );
    }

    // Fallback to cached monthly schedule if offline or remote fails.
    final cached = await _localDataSource.getCachedDaySchedule(
      cityId: city.id,
      period: period,
      dateKey: dateKey,
    );
    if (cached != null) {
      return ApiSuccess<PrayerScheduleResult>(
        PrayerScheduleResult(
          city: city,
          provinceName: cached.provinceName,
          schedule: cached.schedule,
          isFromCache: true,
        ),
      );
    }

    final failure = remoteResult as ApiFailure;
    return ApiFailure<PrayerScheduleResult>(failure.exception);
  }

  @override
  Future<PrayerCity> getSelectedCity() => _localDataSource.getSelectedCity();

  @override
  Future<void> saveSelectedCity(PrayerCity city) =>
      _localDataSource.saveSelectedCity(city);

  @override
  Future<PrayerNotificationSettings> getNotificationSettings() =>
      _localDataSource.getNotificationSettings();

  @override
  Future<void> saveNotificationSettings(PrayerNotificationSettings settings) =>
      _localDataSource.saveNotificationSettings(settings);
}
