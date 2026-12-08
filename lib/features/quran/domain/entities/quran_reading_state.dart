/// Available tafsir sources for display in Quran Reader.
enum TafsirSource {
  kemenagShort('Kemenag (Ringkas)'),
  kemenagLong('Kemenag (Lengkap)'),
  quraish('Quraish Shihab'),
  jalalayn('Jalalayn');

  const TafsirSource(this.label);

  final String label;
}

/// Locally persisted Ayah bookmark.
class AyahBookmark {
  const AyahBookmark({
    required this.surahNumber,
    required this.surahName,
    required this.ayahNumber,
    required this.arabicText,
    required this.translation,
    required this.createdAt,
  });

  final int surahNumber;
  final String surahName;
  final int ayahNumber;
  final String arabicText;
  final String translation;
  final DateTime createdAt;

  String get key => '$surahNumber:$ayahNumber';
}

/// Locally persisted reading history / last reading position entry.
class ReadingHistoryEntry {
  const ReadingHistoryEntry({
    required this.surahNumber,
    required this.surahName,
    required this.ayahNumber,
    required this.updatedAt,
  });

  final int surahNumber;
  final String surahName;
  final int ayahNumber;
  final DateTime updatedAt;
}

/// User preferences for Quran Arabic typography and reader display.
class QuranTypographySettings {
  const QuranTypographySettings({
    this.arabicFontSize = 26,
    this.showTranslation = true,
    this.tafsirSource = TafsirSource.kemenagShort,
  });

  final double arabicFontSize;
  final bool showTranslation;
  final TafsirSource tafsirSource;

  QuranTypographySettings copyWith({
    double? arabicFontSize,
    bool? showTranslation,
    TafsirSource? tafsirSource,
  }) {
    return QuranTypographySettings(
      arabicFontSize: arabicFontSize ?? this.arabicFontSize,
      showTranslation: showTranslation ?? this.showTranslation,
      tafsirSource: tafsirSource ?? this.tafsirSource,
    );
  }
}
