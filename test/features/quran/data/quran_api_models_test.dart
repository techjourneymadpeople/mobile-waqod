import 'package:flutter_test/flutter_test.dart';
import 'package:waqod/features/quran/data/models/quran_api_models.dart';

void main() {
  group('Quran API Models', () {
    test('SurahListResponseModel parses and sorts surahs by number', () {
      final json = <String, dynamic>{
        'status': true,
        'data': [
          {
            'number': 2,
            'name': 'Al-Baqarah',
            'name_latin': 'Al-Baqarah',
            'number_of_ayahs': 286,
            'translation': 'Sapi Betina',
            'revelation': 'Madaniyah',
            'description': 'Deskripsi',
          },
          {
            'number': 1,
            'name': 'Al-Fatihah',
            'name_latin': 'Al-Fatihah',
            'number_of_ayahs': 7,
            'translation': 'Pembukaan',
            'revelation': 'Makkiyah',
            'description': 'Deskripsi',
          },
        ],
      };

      final result = SurahListResponseModel.fromJson(json);
      expect(result.surahs, hasLength(2));
      expect(result.surahs[0].number, 1);
      expect(result.surahs[0].nameLatin, 'Al-Fatihah');
      expect(result.surahs[1].number, 2);
      expect(result.surahs[1].numberOfAyahs, 286);
    });

    test('SurahDetailResponseModel parses ayahs in order with tafsir', () {
      final json = <String, dynamic>{
        'status': true,
        'data': {
          'number': 1,
          'name': 'Al-Fatihah',
          'name_latin': 'Al-Fatihah',
          'name_arabic': 'الفاتحة',
          'number_of_ayahs': 7,
          'translation': 'Pembukaan',
          'revelation': 'Makkiyah',
          'description': 'Deskripsi',
          'ayahs': [
            {
              'id': 2,
              'surah_number': 1,
              'ayah_number': 2,
              'arab': 'الْحَمْدُ لِلّٰهِ',
              'translation': 'Segala puji bagi Allah',
              'tafsir': {
                'kemenag': {'short': 'Kemenag short 2', 'long': 'Kemenag long 2'},
                'quraish': 'Quraish 2',
                'jalalayn': 'Jalalayn 2',
              },
              'meta': {'juz': 1, 'page': 1},
            },
            {
              'id': 1,
              'surah_number': 1,
              'ayah_number': 1,
              'arab': 'بِسْمِ اللّٰهِ',
              'translation': 'Dengan nama Allah',
              'tafsir': {
                'kemenag': {'short': 'Kemenag short 1'},
              },
              'meta': {'juz': 1, 'page': 1},
            },
          ],
        },
      };

      final result = SurahDetailResponseModel.fromJson(json);
      expect(result.detail.nameArabic, 'الفاتحة');
      expect(result.detail.ayahs, hasLength(2));
      expect(result.detail.ayahs[0].ayahNumber, 1);
      expect(result.detail.ayahs[1].ayahNumber, 2);
      expect(result.detail.ayahs[1].tafsir.kemenagLong, 'Kemenag long 2');
      expect(result.detail.ayahs[1].tafsir.quraish, 'Quraish 2');
      expect(result.detail.ayahs[1].tafsir.jalalayn, 'Jalalayn 2');
    });

    test('throws FormatException on mismatched surah_number', () {
      final json = <String, dynamic>{
        'status': true,
        'data': {
          'number': 1,
          'name': 'Al-Fatihah',
          'name_latin': 'Al-Fatihah',
          'number_of_ayahs': 7,
          'translation': 'Pembukaan',
          'revelation': 'Makkiyah',
          'ayahs': [
            {
              'id': 1,
              'surah_number': 2,
              'ayah_number': 1,
              'arab': '...',
              'translation': '...',
            },
          ],
        },
      };

      expect(
        () => SurahDetailResponseModel.fromJson(json),
        throwsFormatException,
      );
    });
  });
}
