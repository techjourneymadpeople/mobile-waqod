/// Domain entity representing the Hijri and Gregorian date summary.
class HijriDateSummary {
  const HijriDateSummary({
    required this.hijriFormatted,
    required this.gregorianFormatted,
    required this.day,
    required this.monthName,
    required this.year,
  });

  final String hijriFormatted;
  final String gregorianFormatted;
  final int day;
  final String monthName;
  final int year;
}

/// Domain entity for a single prayer time entry.
class PrayerTimeEntry {
  const PrayerTimeEntry({
    required this.name,
    required this.time,
  });

  final String name;
  final String time;
}

/// Domain entity for today's prayer schedule summary and next prayer countdown.
class PrayerSummary {
  const PrayerSummary({
    required this.cityName,
    required this.provinceName,
    required this.dateLabel,
    required this.prayers,
    required this.nextPrayerName,
    required this.nextPrayerTime,
    required this.timeRemaining,
  });

  final String cityName;
  final String provinceName;
  final String dateLabel;
  final List<PrayerTimeEntry> prayers;
  final String nextPrayerName;
  final String nextPrayerTime;
  final Duration timeRemaining;
}

/// Domain entity for the Daily Ayah card.
class DailyAyah {
  const DailyAyah({
    required this.surahNumber,
    required this.ayahNumber,
    required this.surahName,
    required this.arabicText,
    required this.translation,
  });

  final int surahNumber;
  final int ayahNumber;
  final String surahName;
  final String arabicText;
  final String translation;
}

/// Domain entity for the Daily Hadith card.
class DailyHadith {
  const DailyHadith({
    required this.id,
    required this.arabicText,
    required this.indonesianText,
    this.grade,
    this.takhrij,
  });

  final int id;
  final String arabicText;
  final String indonesianText;
  final String? grade;
  final String? takhrij;
}

/// Domain entity for local Continue Reading state.
class ContinueReadingSummary {
  const ContinueReadingSummary({
    required this.surahNumber,
    required this.surahName,
    required this.ayahNumber,
  });

  final int surahNumber;
  final String surahName;
  final int ayahNumber;
}

/// Aggregated Home Dashboard state.
class HomeDashboard {
  const HomeDashboard({
    this.hijriDate,
    this.prayerSummary,
    this.dailyAyah,
    this.dailyHadith,
    this.continueReading,
  });

  final HijriDateSummary? hijriDate;
  final PrayerSummary? prayerSummary;
  final DailyAyah? dailyAyah;
  final DailyHadith? dailyHadith;
  final ContinueReadingSummary? continueReading;

  bool get isEmpty =>
      hijriDate == null &&
      prayerSummary == null &&
      dailyAyah == null &&
      dailyHadith == null &&
      continueReading == null;
}
