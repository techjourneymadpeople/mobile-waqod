import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:waqod/features/hadith/data/datasources/hadith_local_datasource.dart';
import 'package:waqod/features/hadith/data/models/hadith_api_models.dart';
import 'package:waqod/features/hadith/domain/entities/hadith.dart';

void main() {
  group('Hadith API Models', () {
    test('HadithListResponseModel parses explore response with map text', () {
      final json = <String, dynamic>{
        'status': true,
        'data': {
          'paging': {
            'current': 1,
            'total_pages': 10,
            'total_data': 150,
            'has_next': true,
            'has_prev': false,
          },
          'hadis': [
            {
              'id': 1,
              'text': {'ar': 'نص عربي', 'id': 'Terjemahan Indonesia'},
              'grade': 'Hadis sahih',
              'takhrij': "Muttafaq 'alaih",
            },
          ],
        },
      };

      final result = HadithListResponseModel.fromJson(json).pageResult;
      expect(result.currentPage, 1);
      expect(result.totalPages, 10);
      expect(result.hasNext, isTrue);
      expect(result.items, hasLength(1));
      expect(result.items.first.arabicText, 'نص عربي');
      expect(result.items.first.indonesianText, 'Terjemahan Indonesia');
    });

    test('HadithListResponseModel parses search response with string text', () {
      final json = <String, dynamic>{
        'status': true,
        'data': {
          'keyword': 'niat',
          'paging': {
            'current': 1,
            'total_pages': 1,
            'total_data': 1,
            'has_next': false,
            'has_prev': false,
          },
          'hadis': [
            {
              'id': 4494,
              'text': 'Sesungguhnya amal tergantung niat.',
              'grade': 'Hadis sahih',
            },
          ],
        },
      };

      final result = HadithListResponseModel.fromJson(json).pageResult;
      expect(result.items, hasLength(1));
      expect(result.items.first.id, 4494);
      expect(result.items.first.arabicText, isEmpty);
      expect(
        result.items.first.indonesianText,
        'Sesungguhnya amal tergantung niat.',
      );
    });

    test('HadithDetailResponseModel parses detail with hikmah and prev/next',
        () {
      final json = <String, dynamic>{
        'status': true,
        'data': {
          'id': 10,
          'text': {'ar': 'عربي', 'id': 'Indonesia'},
          'grade': 'Hadis sahih',
          'takhrij': 'Bukhari',
          'hikmah': 'Hikmah penting',
          'prev': 9,
          'next': 11,
        },
      };

      final hadith = HadithDetailResponseModel.fromJson(json).hadith;
      expect(hadith.id, 10);
      expect(hadith.hikmah, 'Hikmah penting');
      expect(hadith.prevId, 9);
      expect(hadith.nextId, 11);
    });
  });

  group('HadithLocalDataSource', () {
    test('toggles and persists bookmarks', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final local = HadithLocalDataSource(prefs);

      final bookmark = HadithBookmark(
        id: 10,
        arabicText: 'عربي',
        indonesianText: 'Indonesia',
        createdAt: DateTime(2026, 12, 8),
      );

      await local.toggleBookmark(bookmark);
      var list = await local.getBookmarks();
      expect(list, hasLength(1));
      expect(list.first.id, 10);

      await local.toggleBookmark(bookmark);
      list = await local.getBookmarks();
      expect(list, isEmpty);
    });
  });
}
