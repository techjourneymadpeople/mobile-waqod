import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:waqod/features/quran/data/datasources/quran_local_datasource.dart';
import 'package:waqod/features/quran/domain/entities/quran_reading_state.dart';

void main() {
  group('QuranLocalDataSource', () {
    late QuranLocalDataSource dataSource;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      dataSource = QuranLocalDataSource(prefs);
    });

    test('toggles bookmarks without colliding across surahs', () async {
      final b1 = AyahBookmark(
        surahNumber: 1,
        surahName: 'Al-Fatihah',
        ayahNumber: 1,
        arabicText: 'بِسْمِ اللّٰهِ',
        translation: 'Dengan nama Allah',
        createdAt: DateTime(2026, 12, 8, 9),
      );
      final b2 = AyahBookmark(
        surahNumber: 2,
        surahName: 'Al-Baqarah',
        ayahNumber: 1,
        arabicText: 'الۤمّۤ',
        translation: 'Alif Lam Mim',
        createdAt: DateTime(2026, 12, 8, 10),
      );

      await dataSource.toggleBookmark(b1);
      await dataSource.toggleBookmark(b2);
      var list = await dataSource.getBookmarks();
      expect(list, hasLength(2));
      expect(list.first.key, '2:1');

      await dataSource.toggleBookmark(b1);
      list = await dataSource.getBookmarks();
      expect(list, hasLength(1));
      expect(list.first.key, '2:1');
    });

    test('saves reading position and deduplicates by surah', () async {
      await dataSource.saveReadingPosition(
        ReadingHistoryEntry(
          surahNumber: 1,
          surahName: 'Al-Fatihah',
          ayahNumber: 3,
          updatedAt: DateTime(2026, 12, 8, 8),
        ),
      );
      await dataSource.saveReadingPosition(
        ReadingHistoryEntry(
          surahNumber: 1,
          surahName: 'Al-Fatihah',
          ayahNumber: 7,
          updatedAt: DateTime(2026, 12, 8, 9),
        ),
      );

      final history = await dataSource.getReadingHistory();
      expect(history, hasLength(1));
      expect(history.first.ayahNumber, 7);

      final last = await dataSource.getLastReadingPosition();
      expect(last?.ayahNumber, 7);
    });

    test('persists and loads QuranTypographySettings', () async {
      const updated = QuranTypographySettings(
        arabicFontSize: 32,
        showTranslation: false,
        tafsirSource: TafsirSource.quraish,
      );

      await dataSource.saveTypographySettings(updated);
      final loaded = await dataSource.getTypographySettings();

      expect(loaded.arabicFontSize, 32);
      expect(loaded.showTranslation, isFalse);
      expect(loaded.tafsirSource, TafsirSource.quraish);
    });
  });
}
