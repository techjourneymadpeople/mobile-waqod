/// Summary metadata for a Surah in the Al-Qur'an list.
class SurahSummary {
  const SurahSummary({
    required this.number,
    required this.name,
    required this.nameLatin,
    required this.numberOfAyahs,
    required this.translation,
    required this.revelation,
    required this.description,
    this.audioUrl,
  });

  final int number;
  final String name;
  final String nameLatin;
  final int numberOfAyahs;
  final String translation;
  final String revelation;
  final String description;
  final String? audioUrl;
}

/// Tafsir variants available for an Ayah from MyQuran API v3.
class TafsirContent {
  const TafsirContent({
    this.kemenagShort,
    this.kemenagLong,
    this.quraish,
    this.jalalayn,
  });

  final String? kemenagShort;
  final String? kemenagLong;
  final String? quraish;
  final String? jalalayn;

  bool get hasAny =>
      (kemenagShort?.isNotEmpty ?? false) ||
      (kemenagLong?.isNotEmpty ?? false) ||
      (quraish?.isNotEmpty ?? false) ||
      (jalalayn?.isNotEmpty ?? false);
}

/// A single Ayah within a Surah.
class Ayah {
  const Ayah({
    required this.id,
    required this.surahNumber,
    required this.ayahNumber,
    required this.arabicText,
    required this.translation,
    required this.tafsir,
    this.audioUrl,
    this.juz,
    this.page,
  });

  final int id;
  final int surahNumber;
  final int ayahNumber;
  final String arabicText;
  final String translation;
  final TafsirContent tafsir;
  final String? audioUrl;
  final int? juz;
  final int? page;
}

/// Full Surah detail containing ordered Ayahs.
class SurahDetail {
  const SurahDetail({
    required this.number,
    required this.name,
    required this.nameLatin,
    required this.nameArabic,
    required this.numberOfAyahs,
    required this.translation,
    required this.revelation,
    required this.description,
    required this.ayahs,
  });

  final int number;
  final String name;
  final String nameLatin;
  final String nameArabic;
  final int numberOfAyahs;
  final String translation;
  final String revelation;
  final String description;
  final List<Ayah> ayahs;
}
