import 'package:waqod/features/prayer/domain/entities/prayer_models.dart';

/// Typed response parser for `/sholat/kabkota/semua` and `/sholat/kabkota/cari/{keyword}`.
class PrayerCitiesResponseModel {
  const PrayerCitiesResponseModel({required this.cities});

  final List<PrayerCity> cities;

  factory PrayerCitiesResponseModel.fromJson(Map<String, dynamic> json) {
    if (json['status'] != true) {
      throw const FormatException('API status was false for prayer cities');
    }
    final data = json['data'];
    if (data is! List) {
      throw const FormatException('Missing data list in prayer cities');
    }

    final cities = <PrayerCity>[];
    for (final item in data) {
      if (item is! Map<String, dynamic>) continue;
      final id = item['id'] as String?;
      final name = item['lokasi'] as String?;
      if (id != null && id.isNotEmpty && name != null && name.isNotEmpty) {
        cities.add(PrayerCity(id: id, name: name));
      }
    }
    return PrayerCitiesResponseModel(cities: cities);
  }
}

/// Typed response parser for `/sholat/jadwal/{id}/{period}`.
class PrayerMonthScheduleResponseModel {
  const PrayerMonthScheduleResponseModel({
    required this.cityName,
    required this.provinceName,
    required this.schedulesByDate,
  });

  final String cityName;
  final String provinceName;
  final Map<String, DailyPrayerSchedule> schedulesByDate;

  factory PrayerMonthScheduleResponseModel.fromJson(Map<String, dynamic> json) {
    if (json['status'] != true) {
      throw const FormatException('API status was false for prayer schedule');
    }
    final data = json['data'];
    if (data is! Map<String, dynamic>) {
      throw const FormatException('Missing data object in prayer schedule');
    }

    final jadwal = data['jadwal'];
    if (jadwal is! Map<String, dynamic> || jadwal.isEmpty) {
      throw const FormatException('Missing jadwal map in prayer schedule');
    }

    final map = <String, DailyPrayerSchedule>{};
    for (final entry in jadwal.entries) {
      final rawDay = entry.value;
      if (rawDay is! Map<String, dynamic>) continue;
      map[entry.key] = DailyPrayerSchedule(
        dateKey: entry.key,
        dateLabel: (rawDay['tanggal'] as String?) ?? entry.key,
        imsak: _str(rawDay, 'imsak'),
        subuh: _str(rawDay, 'subuh'),
        terbit: _str(rawDay, 'terbit'),
        dhuha: _str(rawDay, 'dhuha'),
        dzuhur: _str(rawDay, 'dzuhur'),
        ashar: _str(rawDay, 'ashar'),
        maghrib: _str(rawDay, 'maghrib'),
        isya: _str(rawDay, 'isya'),
      );
    }

    if (map.isEmpty) {
      throw const FormatException('No valid prayer days parsed');
    }

    return PrayerMonthScheduleResponseModel(
      cityName: (data['kabko'] as String?) ?? '',
      provinceName: (data['prov'] as String?) ?? '',
      schedulesByDate: map,
    );
  }

  static String _str(Map<String, dynamic> map, String key) {
    final value = map[key];
    if (value is! String || value.isEmpty) {
      throw FormatException('Missing $key in prayer schedule');
    }
    return value;
  }
}
