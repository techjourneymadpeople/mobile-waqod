import 'package:waqod/core/network/api_result.dart';
import 'package:waqod/features/prayer/domain/entities/prayer_models.dart';

/// Repository contract for prayer schedules, city selection, caching, and notification settings.
abstract interface class PrayerRepository {
  Future<ApiResult<List<PrayerCity>>> getCities({String? keyword});

  Future<ApiResult<PrayerScheduleResult>> getTodaySchedule({
    required PrayerCity city,
    DateTime? now,
  });

  Future<PrayerCity> getSelectedCity();

  Future<void> saveSelectedCity(PrayerCity city);

  Future<PrayerNotificationSettings> getNotificationSettings();

  Future<void> saveNotificationSettings(PrayerNotificationSettings settings);
}
