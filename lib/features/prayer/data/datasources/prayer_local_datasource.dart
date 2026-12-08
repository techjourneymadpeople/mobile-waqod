import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:waqod/core/network/api_constants.dart';
import 'package:waqod/features/prayer/domain/entities/prayer_models.dart';

/// Local persistence for selected prayer city, monthly schedule cache,
/// and notification preferences.
class PrayerLocalDataSource {
  const PrayerLocalDataSource(this._prefs);

  final SharedPreferences _prefs;

  static const String _cityIdKey = 'waqod_prayer_city_id';
  static const String _cityNameKey = 'waqod_prayer_city_name';
  static const String _notifSettingsKey = 'waqod_prayer_notif_settings';
  static const String _defaultCityName = 'KOTA JAKARTA';

  static String _cacheKey(String cityId, String period) =>
      'waqod_prayer_cache_${cityId}_$period';

  Future<PrayerCity> getSelectedCity() async {
    final id = _prefs.getString(_cityIdKey) ?? ApiConstants.defaultCityId;
    final name = _prefs.getString(_cityNameKey) ?? _defaultCityName;
    return PrayerCity(id: id, name: name);
  }

  Future<void> saveSelectedCity(PrayerCity city) async {
    await _prefs.setString(_cityIdKey, city.id);
    await _prefs.setString(_cityNameKey, city.name);
  }

  Future<void> cacheMonthlySchedule({
    required String cityId,
    required String period,
    required String provinceName,
    required Map<String, DailyPrayerSchedule> schedulesByDate,
  }) async {
    final payload = <String, dynamic>{
      'provinceName': provinceName,
      'schedules': {
        for (final entry in schedulesByDate.entries)
          entry.key: {
            'dateKey': entry.value.dateKey,
            'dateLabel': entry.value.dateLabel,
            'imsak': entry.value.imsak,
            'subuh': entry.value.subuh,
            'terbit': entry.value.terbit,
            'dhuha': entry.value.dhuha,
            'dzuhur': entry.value.dzuhur,
            'ashar': entry.value.ashar,
            'maghrib': entry.value.maghrib,
            'isya': entry.value.isya,
          },
      },
    };
    await _prefs.setString(_cacheKey(cityId, period), jsonEncode(payload));
  }

  Future<({String provinceName, DailyPrayerSchedule schedule})?>
      getCachedDaySchedule({
    required String cityId,
    required String period,
    required String dateKey,
  }) async {
    final raw = _prefs.getString(_cacheKey(cityId, period));
    if (raw == null || raw.isEmpty) return null;

    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final provinceName = (decoded['provinceName'] as String?) ?? '';
      final schedules = decoded['schedules'] as Map<String, dynamic>?;
      final dayMap = schedules?[dateKey] as Map<String, dynamic>?;
      if (dayMap == null) return null;

      return (
        provinceName: provinceName,
        schedule: DailyPrayerSchedule(
          dateKey: dayMap['dateKey'] as String,
          dateLabel: dayMap['dateLabel'] as String,
          imsak: dayMap['imsak'] as String,
          subuh: dayMap['subuh'] as String,
          terbit: dayMap['terbit'] as String,
          dhuha: dayMap['dhuha'] as String,
          dzuhur: dayMap['dzuhur'] as String,
          ashar: dayMap['ashar'] as String,
          maghrib: dayMap['maghrib'] as String,
          isya: dayMap['isya'] as String,
        ),
      );
    } catch (_) {
      return null;
    }
  }

  Future<PrayerNotificationSettings> getNotificationSettings() async {
    final raw = _prefs.getString(_notifSettingsKey);
    if (raw == null || raw.isEmpty) {
      return const PrayerNotificationSettings();
    }

    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      final enabled = (map['enabled'] as bool?) ?? false;
      final azanName = map['azanAudioMode'] as String?;
      final azanMode = AzanAudioMode.values.firstWhere(
        (m) => m.name == azanName,
        orElse: () => AzanAudioMode.defaultSound,
      );
      final perPrayerRaw = map['perPrayer'] as Map<String, dynamic>?;
      final perPrayer = <PrayerName, bool>{
        for (final p in PrayerName.values)
          p: (perPrayerRaw?[p.name] as bool?) ?? true,
      };
      return PrayerNotificationSettings(
        enabled: enabled,
        perPrayerEnabled: perPrayer,
        azanAudioMode: azanMode,
      );
    } catch (_) {
      return const PrayerNotificationSettings();
    }
  }

  Future<void> saveNotificationSettings(
    PrayerNotificationSettings settings,
  ) async {
    final payload = <String, dynamic>{
      'enabled': settings.enabled,
      'azanAudioMode': settings.azanAudioMode.name,
      'perPrayer': {
        for (final entry in settings.perPrayerEnabled.entries)
          entry.key.name: entry.value,
      },
    };
    await _prefs.setString(_notifSettingsKey, jsonEncode(payload));
  }
}
