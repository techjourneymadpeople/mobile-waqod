import 'package:waqod/features/home/domain/entities/home_dashboard.dart';

/// Typed response parser for `GET /cal/today`.
class CalTodayResponseModel {
  const CalTodayResponseModel({required this.summary});

  final HijriDateSummary summary;

  factory CalTodayResponseModel.fromJson(Map<String, dynamic> json) {
    final data = _extractDataMap(json, 'calendar');
    final ce = data['ce'] as Map<String, dynamic>?;
    final hijr = data['hijr'] as Map<String, dynamic>?;
    if (ce == null || hijr == null) {
      throw const FormatException('Missing ce or hijr fields in /cal/today');
    }

    return CalTodayResponseModel(
      summary: HijriDateSummary(
        hijriFormatted: (hijr['today'] as String?) ?? '',
        gregorianFormatted: (ce['today'] as String?) ?? '',
        day: (hijr['day'] as num?)?.toInt() ?? 0,
        monthName: (hijr['monthName'] as String?) ?? '',
        year: (hijr['year'] as num?)?.toInt() ?? 0,
      ),
    );
  }
}

/// Typed response parser for `GET /sholat/jadwal/{id}/today`.
class PrayerScheduleTodayResponseModel {
  const PrayerScheduleTodayResponseModel({required this.summary});

  final PrayerSummary summary;

  factory PrayerScheduleTodayResponseModel.fromJson(
    Map<String, dynamic> json, {
    DateTime? now,
  }) {
    final data = _extractDataMap(json, 'prayer schedule');
    final jadwalMap = data['jadwal'] as Map<String, dynamic>?;
    if (jadwalMap == null || jadwalMap.isEmpty) {
      throw const FormatException('Missing jadwal map in prayer schedule');
    }

    final firstDay = jadwalMap.values.first;
    if (firstDay is! Map<String, dynamic>) {
      throw const FormatException('Invalid jadwal day entry');
    }

    final prayers = <PrayerTimeEntry>[
      PrayerTimeEntry(name: 'Subuh', time: _readTime(firstDay, 'subuh')),
      PrayerTimeEntry(name: 'Dzuhur', time: _readTime(firstDay, 'dzuhur')),
      PrayerTimeEntry(name: 'Ashar', time: _readTime(firstDay, 'ashar')),
      PrayerTimeEntry(name: 'Maghrib', time: _readTime(firstDay, 'maghrib')),
      PrayerTimeEntry(name: 'Isya', time: _readTime(firstDay, 'isya')),
    ];

    final referenceTime = now ?? DateTime.now();
    final nextPrayer = _computeNextPrayer(prayers, referenceTime);

    return PrayerScheduleTodayResponseModel(
      summary: PrayerSummary(
        cityName: (data['kabko'] as String?) ?? 'Lokasi',
        provinceName: (data['prov'] as String?) ?? '',
        dateLabel: (firstDay['tanggal'] as String?) ?? '',
        prayers: prayers,
        nextPrayerName: nextPrayer.name,
        nextPrayerTime: nextPrayer.time,
        timeRemaining: nextPrayer.remaining,
      ),
    );
  }

  static String _readTime(Map<String, dynamic> day, String key) {
    final value = day[key];
    if (value is! String || value.isEmpty) {
      throw FormatException('Missing prayer time for $key');
    }
    return value;
  }

  static ({String name, String time, Duration remaining}) _computeNextPrayer(
    List<PrayerTimeEntry> prayers,
    DateTime now,
  ) {
    for (final entry in prayers) {
      final scheduled = _parseTimeOnDate(entry.time, now);
      if (scheduled != null && scheduled.isAfter(now)) {
        return (
          name: entry.name,
          time: entry.time,
          remaining: scheduled.difference(now),
        );
      }
    }

    // All five prayers for today have passed; next is Subuh tomorrow.
    final first = prayers.first;
    final tomorrowSubuh = _parseTimeOnDate(
      first.time,
      now.add(const Duration(days: 1)),
    );
    return (
      name: first.name,
      time: first.time,
      remaining: tomorrowSubuh != null
          ? tomorrowSubuh.difference(now)
          : Duration.zero,
    );
  }

  static DateTime? _parseTimeOnDate(String hhmm, DateTime date) {
    final parts = hhmm.split(':');
    if (parts.length != 2) return null;
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) return null;
    return DateTime(date.year, date.month, date.day, hour, minute);
  }
}

/// Typed response parser for `GET /quran/random`.
class RandomAyahResponseModel {
  const RandomAyahResponseModel({required this.ayah});

  final DailyAyah ayah;

  factory RandomAyahResponseModel.fromJson(Map<String, dynamic> json) {
    final data = _extractDataMap(json, 'quran random');
    final surah = data['surah'] as Map<String, dynamic>?;
    final surahNumber = (data['surah_number'] as num?)?.toInt();
    final ayahNumber = (data['ayah_number'] as num?)?.toInt();
    final arab = data['arab'] as String?;
    final translation = data['translation'] as String?;

    if (surahNumber == null ||
        ayahNumber == null ||
        arab == null ||
        translation == null) {
      throw const FormatException('Missing required fields in /quran/random');
    }

    final surahName =
        (surah?['name_latin'] as String?) ??
        (surah?['name'] as String?) ??
        'Surah $surahNumber';

    return RandomAyahResponseModel(
      ayah: DailyAyah(
        surahNumber: surahNumber,
        ayahNumber: ayahNumber,
        surahName: surahName,
        arabicText: arab,
        translation: translation,
      ),
    );
  }
}

/// Typed response parser for `GET /hadis/enc/random`.
class RandomHadithResponseModel {
  const RandomHadithResponseModel({required this.hadith});

  final DailyHadith hadith;

  factory RandomHadithResponseModel.fromJson(Map<String, dynamic> json) {
    final data = _extractDataMap(json, 'hadis random');
    final text = data['text'] as Map<String, dynamic>?;
    final id = (data['id'] as num?)?.toInt();
    final ar = text?['ar'] as String?;
    final indonesian = text?['id'] as String?;

    if (id == null || ar == null || indonesian == null) {
      throw const FormatException(
        'Missing required fields in /hadis/enc/random',
      );
    }

    return RandomHadithResponseModel(
      hadith: DailyHadith(
        id: id,
        arabicText: ar,
        indonesianText: indonesian,
        grade: data['grade'] as String?,
        takhrij: data['takhrij'] as String?,
      ),
    );
  }
}

Map<String, dynamic> _extractDataMap(
  Map<String, dynamic> json,
  String contextName,
) {
  if (json['status'] != true) {
    throw FormatException('API status was false for $contextName');
  }
  final data = json['data'];
  if (data is! Map<String, dynamic>) {
    throw FormatException('Missing data object for $contextName');
  }
  return data;
}
