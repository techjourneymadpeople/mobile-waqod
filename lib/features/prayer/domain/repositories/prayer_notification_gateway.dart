import 'package:waqod/features/prayer/domain/entities/prayer_models.dart';

/// Abstraction over local notification scheduling for prayer reminders.
abstract interface class PrayerNotificationGateway {
  Future<bool> requestPermission();

  Future<void> scheduleDailyPrayers({
    required DailyPrayerSchedule schedule,
    required PrayerCity city,
    required PrayerNotificationSettings settings,
    DateTime? now,
  });

  Future<void> cancelAll();
}
