import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import 'package:waqod/features/prayer/domain/entities/prayer_models.dart';
import 'package:waqod/features/prayer/domain/repositories/prayer_notification_gateway.dart';

/// Local notification scheduler backed by `flutter_local_notifications` and `timezone`.
class LocalPrayerNotificationGateway implements PrayerNotificationGateway {
  LocalPrayerNotificationGateway({
    FlutterLocalNotificationsPlugin? plugin,
  }) : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  Future<void> _ensureInitialized() async {
    if (_initialized) return;
    tz_data.initializeTimeZones();

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidInit);
    await _plugin.initialize(initSettings);
    _initialized = true;
  }

  @override
  Future<bool> requestPermission() async {
    await _ensureInitialized();
    final androidImpl = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    final granted = await androidImpl?.requestNotificationsPermission();
    return granted ?? true;
  }

  @override
  Future<void> scheduleDailyPrayers({
    required DailyPrayerSchedule schedule,
    required PrayerCity city,
    required PrayerNotificationSettings settings,
    DateTime? now,
  }) async {
    await _ensureInitialized();
    await cancelAll();

    if (!settings.enabled) return;

    final referenceNow = now ?? DateTime.now();
    final playSound = settings.azanAudioMode == AzanAudioMode.defaultSound;

    for (final prayer in PrayerName.values) {
      if (!settings.isPrayerEnabled(prayer)) continue;

      final hhmm = schedule.timeFor(prayer);
      final scheduledLocal =
          DailyPrayerSchedule.parseTimeOnDate(hhmm, referenceNow);
      if (scheduledLocal == null || !scheduledLocal.isAfter(referenceNow)) {
        continue;
      }

      final tzDateTime = tz.TZDateTime.from(scheduledLocal, tz.local);

      final androidDetails = AndroidNotificationDetails(
        'waqod_prayer_channel',
        'Jadwal Salat',
        channelDescription: 'Pengingat waktu salat harian Waqod',
        importance: Importance.high,
        priority: Priority.high,
        playSound: playSound,
      );

      await _plugin.zonedSchedule(
        prayer.notificationId,
        'Waktu ${prayer.label}',
        'Telah masuk waktu ${prayer.label} ($hhmm) untuk ${city.name}.',
        tzDateTime,
        NotificationDetails(android: androidDetails),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
  }

  @override
  Future<void> cancelAll() async {
    await _ensureInitialized();
    await _plugin.cancelAll();
  }
}
