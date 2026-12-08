import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:waqod/core/network/api_constants.dart';
import 'package:waqod/core/network/dio_client.dart';
import 'package:waqod/features/offline_content/data/datasources/offline_content_local_store.dart';
import 'package:waqod/features/offline_content/data/repositories/offline_content_repository_impl.dart';
import 'package:waqod/features/offline_content/domain/entities/offline_content_pack.dart';

class _MockDio extends Mock implements Dio {}

void main() {
  late Directory tempDir;
  late SharedPreferences prefs;
  late OfflineContentLocalStore localStore;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('waqod_offline_test_');
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    localStore = OfflineContentLocalStore(
      prefs,
      baseDirectoryProvider: () async => tempDir,
    );
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  group('OfflineContentLocalStore', () {
    test('recovers safely from interrupted download and cleans up tmp files',
        () async {
      final offlineDir = Directory('${tempDir.path}/waqod_offline');
      await offlineDir.create(recursive: true);
      final tmpFile = File('${offlineDir.path}/quranSurahList.json.tmp');
      await tmpFile.writeAsString('partial');

      await prefs.setString(
        'waqod_offline_packs_v1',
        jsonEncode({
          'quranSurahList': {'status': 'downloading'},
        }),
      );

      final states = await localStore.loadAllPackStates();
      final surahPack = states.firstWhere(
        (s) => s.id == OfflinePackId.quranSurahList,
      );
      expect(surahPack.status, OfflineDownloadStatus.notDownloaded);
      expect(await tmpFile.exists(), isFalse);
    });

    test('saves validated pack, measures bytes, reads offline, and deletes',
        () async {
      final payload = {
        'status': true,
        'data': [
          for (var i = 1; i <= 114; i++)
            {
              'number': i,
              'name': 'Surah $i',
              'name_latin': 'Surah $i',
              'number_of_ayahs': 7,
              'translation': 'Arti $i',
              'revelation': 'Makkiyah',
              'description': '',
            },
        ],
      };

      final bytes = await localStore.saveValidatedPack(
        packId: OfflinePackId.quranSurahList,
        payload: payload,
        downloadedAt: DateTime(2026, 12, 8),
      );

      expect(bytes, greaterThan(0));
      expect(await localStore.getTotalStorageBytes(), bytes);

      final offlineSurahs = await localStore.readOfflineSurahs();
      expect(offlineSurahs, hasLength(114));

      await localStore.deletePack(OfflinePackId.quranSurahList);
      expect(await localStore.getTotalStorageBytes(), 0);
      expect(await localStore.readOfflineSurahs(), isNull);
    });
  });

  group('OfflineContentRepositoryImpl', () {
    test('downloads, validates, and completes quranSurahList pack', () async {
      final mockDio = _MockDio();
      final dioClient = DioClient(dio: mockDio);
      final repo = OfflineContentRepositoryImpl(dioClient, localStore);

      when(
        () => mockDio.get<Map<String, dynamic>>(
          ApiConstants.quranSurahsEndpoint,
          cancelToken: any(named: 'cancelToken'),
        ),
      ).thenAnswer(
        (_) async => Response(
          requestOptions: RequestOptions(path: ApiConstants.quranSurahsEndpoint),
          statusCode: 200,
          data: {
            'status': true,
            'data': [
              for (var i = 1; i <= 114; i++)
                {
                  'number': i,
                  'name': 'Surah $i',
                  'name_latin': 'Surah $i',
                  'number_of_ayahs': 7,
                  'translation': 'Arti $i',
                  'revelation': 'Makkiyah',
                  'description': '',
                },
            ],
          },
        ),
      );

      final emitted =
          await repo.downloadPack(OfflinePackId.quranSurahList).toList();
      expect(emitted.last.status, OfflineDownloadStatus.completed);
      expect(emitted.last.sizeBytes, greaterThan(0));
    });

    test('fails validation when surah list is incomplete', () async {
      final mockDio = _MockDio();
      final dioClient = DioClient(dio: mockDio);
      final repo = OfflineContentRepositoryImpl(dioClient, localStore);

      when(
        () => mockDio.get<Map<String, dynamic>>(
          ApiConstants.quranSurahsEndpoint,
          cancelToken: any(named: 'cancelToken'),
        ),
      ).thenAnswer(
        (_) async => Response(
          requestOptions: RequestOptions(path: ApiConstants.quranSurahsEndpoint),
          statusCode: 200,
          data: {
            'status': true,
            'data': [
              {
                'number': 1,
                'name': 'Al-Fatihah',
                'name_latin': 'Al-Fatihah',
                'number_of_ayahs': 7,
                'translation': 'Pembukaan',
                'revelation': 'Makkiyah',
              },
            ],
          },
        ),
      );

      final emitted =
          await repo.downloadPack(OfflinePackId.quranSurahList).toList();
      expect(emitted.last.status, OfflineDownloadStatus.failed);
      expect(await localStore.getTotalStorageBytes(), 0);
    });
  });
}
