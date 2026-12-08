import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:waqod/app/theme/app_theme.dart';
import 'package:waqod/features/hadith/domain/entities/hadith.dart';
import 'package:waqod/features/offline_content/domain/entities/offline_content_pack.dart';
import 'package:waqod/features/offline_content/domain/repositories/offline_content_repository.dart';
import 'package:waqod/features/offline_content/presentation/pages/offline_content_page.dart';
import 'package:waqod/features/offline_content/presentation/providers/offline_content_providers.dart';
import 'package:waqod/features/quran/domain/entities/surah.dart';

class _FakeOfflineContentRepository implements OfflineContentRepository {
  _FakeOfflineContentRepository({this.shouldFail = false});

  bool shouldFail;
  final Map<OfflinePackId, OfflinePackState> _states = {
    for (final id in OfflinePackId.values) id: OfflinePackState(id: id),
  };

  @override
  Future<List<OfflinePackState>> loadAllPackStates() async =>
      _states.values.toList();

  @override
  Stream<OfflinePackState> downloadPack(OfflinePackId packId) async* {
    yield OfflinePackState(
      id: packId,
      status: OfflineDownloadStatus.downloading,
      progress: 0.5,
      completedItems: 1,
      totalItems: 2,
    );
    await Future<void>.delayed(Duration.zero);

    if (shouldFail) {
      final failed = OfflinePackState(
        id: packId,
        status: OfflineDownloadStatus.failed,
        errorMessage: 'Koneksi terputus.',
      );
      _states[packId] = failed;
      yield failed;
      return;
    }

    final completed = OfflinePackState(
      id: packId,
      status: OfflineDownloadStatus.completed,
      progress: 1,
      completedItems: 2,
      totalItems: 2,
      sizeBytes: 2048,
      downloadedAt: DateTime(2026, 12, 8),
    );
    _states[packId] = completed;
    yield completed;
  }

  @override
  Future<void> cancelDownload(OfflinePackId packId) async {
    _states[packId] = OfflinePackState(
      id: packId,
      status: OfflineDownloadStatus.cancelled,
    );
  }

  @override
  Future<void> deletePack(OfflinePackId packId) async {
    _states[packId] = OfflinePackState(id: packId);
  }

  @override
  Future<void> deleteAllPacks() async {
    for (final id in OfflinePackId.values) {
      _states[id] = OfflinePackState(id: id);
    }
  }

  @override
  Future<int> getTotalStorageBytes() async => _states.values
      .where((s) => s.isCompleted)
      .fold<int>(0, (sum, s) => sum + (s.sizeBytes ?? 0));

  @override
  Future<List<SurahSummary>?> readOfflineSurahs() async => null;

  @override
  Future<SurahDetail?> readOfflineSurahDetail(int surahNumber) async => null;

  @override
  Future<HadithPageResult?> readOfflineHadithPage({
    int page = 1,
    int limit = 15,
  }) async =>
      null;

  @override
  Future<Hadith?> readOfflineHadithDetail(int id) async => null;
}

void main() {
  group('OfflineContentPage', () {
    testWidgets('downloads, retries on failure, and deletes pack',
        (tester) async {
      final fakeRepo = _FakeOfflineContentRepository(shouldFail: true);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            offlineContentRepositoryProvider.overrideWithValue(fakeRepo),
          ],
          child: MaterialApp(
            theme: AppTheme.light(),
            home: const OfflineContentPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Total terpakai: 0 KB'), findsOneWidget);
      expect(find.text('Daftar 114 Surah'), findsOneWidget);

      await tester.tap(find.text('Unduh').first);
      await tester.pumpAndSettle();

      expect(find.text('Koneksi terputus.'), findsOneWidget);
      expect(find.text('Coba Lagi'), findsOneWidget);

      fakeRepo.shouldFail = false;
      await tester.tap(find.text('Coba Lagi'));
      await tester.pumpAndSettle();

      expect(find.text('Total terpakai: 2.0 KB'), findsOneWidget);
      expect(find.text('Hapus'), findsOneWidget);

      await tester.tap(find.text('Hapus'));
      await tester.pumpAndSettle();
      expect(find.text('Total terpakai: 0 KB'), findsOneWidget);
    });

    testWidgets('renders without overflow at 320 dp width and 1.5x text scale',
        (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            offlineContentRepositoryProvider.overrideWithValue(
              _FakeOfflineContentRepository(),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.light(),
            home: const MediaQuery(
              data: MediaQueryData(
                size: Size(320, 640),
                textScaler: TextScaler.linear(1.5),
              ),
              child: OfflineContentPage(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });
  });
}
