import 'package:flutter_test/flutter_test.dart';
import 'package:waqod/features/home/data/models/home_api_models.dart';

void main() {
  group('Home API Models', () {
    test('CalTodayResponseModel parses Hijri and Gregorian dates', () {
      final json = <String, dynamic>{
        'status': true,
        'message': 'success',
        'data': <String, dynamic>{
          'ce': <String, dynamic>{
            'today': 'Selasa, 8 Desember 2026',
            'day': 8,
            'month': 12,
            'year': 2026,
          },
          'hijr': <String, dynamic>{
            'today': 'Selasa, 29 Jumadilakhir 1448 H',
            'day': 29,
            'monthName': 'Jumadilakhir',
            'year': 1448,
          },
        },
      };

      final model = CalTodayResponseModel.fromJson(json);
      expect(model.summary.hijriFormatted, 'Selasa, 29 Jumadilakhir 1448 H');
      expect(model.summary.gregorianFormatted, 'Selasa, 8 Desember 2026');
      expect(model.summary.day, 29);
      expect(model.summary.monthName, 'Jumadilakhir');
      expect(model.summary.year, 1448);
    });

    test('PrayerScheduleTodayResponseModel computes next prayer mid-day', () {
      final json = <String, dynamic>{
        'status': true,
        'data': <String, dynamic>{
          'id': '58a2fc6ed39fd083f55d4182bf88826d',
          'kabko': 'KOTA JAKARTA',
          'prov': 'DKI JAKARTA',
          'jadwal': <String, dynamic>{
            '2026-12-08': <String, dynamic>{
              'tanggal': 'Selasa, 08/12/2026',
              'subuh': '04:08',
              'dzuhur': '11:48',
              'ashar': '15:14',
              'maghrib': '18:02',
              'isya': '19:17',
            },
          },
        },
      };

      final now = DateTime(2026, 12, 8, 10, 18);
      final model = PrayerScheduleTodayResponseModel.fromJson(json, now: now);

      expect(model.summary.cityName, 'KOTA JAKARTA');
      expect(model.summary.prayers, hasLength(5));
      expect(model.summary.nextPrayerName, 'Dzuhur');
      expect(model.summary.nextPrayerTime, '11:48');
      expect(model.summary.timeRemaining, const Duration(hours: 1, minutes: 30));
    });

    test('PrayerScheduleTodayResponseModel rolls over to Subuh after Isya', () {
      final json = <String, dynamic>{
        'status': true,
        'data': <String, dynamic>{
          'kabko': 'KOTA JAKARTA',
          'prov': 'DKI JAKARTA',
          'jadwal': <String, dynamic>{
            '2026-12-08': <String, dynamic>{
              'tanggal': 'Selasa, 08/12/2026',
              'subuh': '04:08',
              'dzuhur': '11:48',
              'ashar': '15:14',
              'maghrib': '18:02',
              'isya': '19:17',
            },
          },
        },
      };

      final now = DateTime(2026, 12, 8, 22, 8);
      final model = PrayerScheduleTodayResponseModel.fromJson(json, now: now);

      expect(model.summary.nextPrayerName, 'Subuh');
      expect(model.summary.nextPrayerTime, '04:08');
      expect(model.summary.timeRemaining, const Duration(hours: 6));
    });

    test('RandomAyahResponseModel parses ayah and surah metadata', () {
      final json = <String, dynamic>{
        'status': true,
        'data': <String, dynamic>{
          'surah_number': 89,
          'ayah_number': 30,
          'arab': 'وَادْخُلِيْ جَنَّتِيْ',
          'translation': 'dan masuklah ke dalam surga-Ku.',
          'surah': <String, dynamic>{
            'name_latin': 'Al-Fajr',
          },
        },
      };

      final model = RandomAyahResponseModel.fromJson(json);
      expect(model.ayah.surahNumber, 89);
      expect(model.ayah.ayahNumber, 30);
      expect(model.ayah.surahName, 'Al-Fajr');
      expect(model.ayah.arabicText, 'وَادْخُلِيْ جَنَّتِيْ');
      expect(model.ayah.translation, 'dan masuklah ke dalam surga-Ku.');
    });

    test('RandomHadithResponseModel parses hadith text and metadata', () {
      final json = <String, dynamic>{
        'status': true,
        'data': <String, dynamic>{
          'id': 5850,
          'text': <String, dynamic>{
            'ar': 'نص الحديث',
            'id': 'Terjemahan hadis',
          },
          'grade': 'Hadis sahih',
          'takhrij': "Muttafaq 'alaih",
        },
      };

      final model = RandomHadithResponseModel.fromJson(json);
      expect(model.hadith.id, 5850);
      expect(model.hadith.arabicText, 'نص الحديث');
      expect(model.hadith.indonesianText, 'Terjemahan hadis');
      expect(model.hadith.grade, 'Hadis sahih');
      expect(model.hadith.takhrij, "Muttafaq 'alaih");
    });

    test('throws FormatException when status is false', () {
      expect(
        () => CalTodayResponseModel.fromJson({'status': false}),
        throwsFormatException,
      );
    });
  });
}
