import 'package:waqod/features/quran/domain/entities/surah.dart';

/// Typed response parser for `GET /quran`.
class SurahListResponseModel {
  const SurahListResponseModel({required this.surahs});

  final List<SurahSummary> surahs;

  factory SurahListResponseModel.fromJson(Map<String, dynamic> json) {
    if (json['status'] != true) {
      throw const FormatException('API status was false for /quran');
    }
    final data = json['data'];
    if (data is! List) {
      throw const FormatException('Missing data list in /quran');
    }

    final surahs = <SurahSummary>[];
    for (final item in data) {
      if (item is! Map<String, dynamic>) {
        throw const FormatException('Invalid surah item in /quran');
      }
      final number = (item['number'] as num?)?.toInt();
      final name = item['name'] as String?;
      final nameLatin = item['name_latin'] as String?;
      final numberOfAyahs = (item['number_of_ayahs'] as num?)?.toInt();
      final translation = item['translation'] as String?;
      final revelation = item['revelation'] as String?;

      if (number == null ||
          name == null ||
          nameLatin == null ||
          numberOfAyahs == null ||
          translation == null ||
          revelation == null) {
        throw const FormatException('Missing required surah summary fields');
      }

      surahs.add(
        SurahSummary(
          number: number,
          name: name,
          nameLatin: nameLatin,
          numberOfAyahs: numberOfAyahs,
          translation: translation,
          revelation: revelation,
          description: (item['description'] as String?) ?? '',
          audioUrl: item['audio_url'] as String?,
        ),
      );
    }

    surahs.sort((a, b) => a.number.compareTo(b.number));
    return SurahListResponseModel(surahs: surahs);
  }
}

/// Typed response parser for `GET /quran/{surah}`.
class SurahDetailResponseModel {
  const SurahDetailResponseModel({required this.detail});

  final SurahDetail detail;

  factory SurahDetailResponseModel.fromJson(Map<String, dynamic> json) {
    if (json['status'] != true) {
      throw const FormatException('API status was false for /quran/{surah}');
    }
    final data = json['data'];
    if (data is! Map<String, dynamic>) {
      throw const FormatException('Missing data object in /quran/{surah}');
    }

    final number = (data['number'] as num?)?.toInt();
    final name = data['name'] as String?;
    final nameLatin = data['name_latin'] as String?;
    final numberOfAyahs = (data['number_of_ayahs'] as num?)?.toInt();
    final translation = data['translation'] as String?;
    final revelation = data['revelation'] as String?;
    final ayahsJson = data['ayahs'];

    if (number == null ||
        name == null ||
        nameLatin == null ||
        numberOfAyahs == null ||
        translation == null ||
        revelation == null ||
        ayahsJson is! List) {
      throw const FormatException('Missing required fields in /quran/{surah}');
    }

    final ayahs = <Ayah>[];
    for (final raw in ayahsJson) {
      if (raw is! Map<String, dynamic>) {
        throw const FormatException('Invalid ayah object in /quran/{surah}');
      }
      final ayahNumber = (raw['ayah_number'] as num?)?.toInt();
      final surahNumber = (raw['surah_number'] as num?)?.toInt() ?? number;
      final arab = raw['arab'] as String?;
      final ayahTranslation = raw['translation'] as String?;

      if (ayahNumber == null || arab == null || ayahTranslation == null) {
        throw const FormatException('Missing required ayah fields');
      }
      if (surahNumber != number) {
        throw FormatException(
          'Mismatched surah_number $surahNumber for surah $number',
        );
      }

      final tafsirJson = raw['tafsir'] as Map<String, dynamic>?;
      final kemenagJson = tafsirJson?['kemenag'] as Map<String, dynamic>?;
      final metaJson = raw['meta'] as Map<String, dynamic>?;

      ayahs.add(
        Ayah(
          id: (raw['id'] as num?)?.toInt() ?? ayahNumber,
          surahNumber: surahNumber,
          ayahNumber: ayahNumber,
          arabicText: arab,
          translation: ayahTranslation,
          audioUrl: raw['audio_url'] as String?,
          juz: (metaJson?['juz'] as num?)?.toInt(),
          page: (metaJson?['page'] as num?)?.toInt(),
          tafsir: TafsirContent(
            kemenagShort: kemenagJson?['short'] as String?,
            kemenagLong: kemenagJson?['long'] as String?,
            quraish: tafsirJson?['quraish'] as String?,
            jalalayn: tafsirJson?['jalalayn'] as String?,
          ),
        ),
      );
    }

    ayahs.sort((a, b) => a.ayahNumber.compareTo(b.ayahNumber));

    return SurahDetailResponseModel(
      detail: SurahDetail(
        number: number,
        name: name,
        nameLatin: nameLatin,
        nameArabic: (data['name_arabic'] as String?) ?? '',
        numberOfAyahs: numberOfAyahs,
        translation: translation,
        revelation: revelation,
        description: (data['description'] as String?) ?? '',
        ayahs: ayahs,
      ),
    );
  }
}
