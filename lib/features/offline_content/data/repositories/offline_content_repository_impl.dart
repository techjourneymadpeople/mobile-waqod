import 'dart:async';

import 'package:dio/dio.dart';
import 'package:waqod/core/network/api_constants.dart';
import 'package:waqod/core/network/dio_client.dart';
import 'package:waqod/features/hadith/data/models/hadith_api_models.dart';
import 'package:waqod/features/hadith/domain/entities/hadith.dart';
import 'package:waqod/features/offline_content/data/datasources/offline_content_local_store.dart';
import 'package:waqod/features/offline_content/domain/entities/offline_content_pack.dart';
import 'package:waqod/features/offline_content/domain/repositories/offline_content_repository.dart';
import 'package:waqod/features/quran/data/models/quran_api_models.dart';
import 'package:waqod/features/quran/domain/entities/surah.dart';

/// Repository implementation managing explicit user-initiated offline downloads,
/// cancellation, validation, storage measurement, and deletion.
class OfflineContentRepositoryImpl implements OfflineContentRepository {
  OfflineContentRepositoryImpl(
    this._dioClient,
    this._localStore,
  );

  final DioClient _dioClient;
  final OfflineContentLocalStore _localStore;

  final Map<OfflinePackId, CancelToken> _activeTokens = {};

  @override
  Future<List<OfflinePackState>> loadAllPackStates() =>
      _localStore.loadAllPackStates();

  @override
  Stream<OfflinePackState> downloadPack(OfflinePackId packId) async* {
    if (_activeTokens.containsKey(packId)) {
      return;
    }

    final existingStates = await _localStore.loadAllPackStates();
    final existing = existingStates.firstWhere((s) => s.id == packId);
    if (existing.isCompleted) {
      yield existing;
      return;
    }

    final cancelToken = CancelToken();
    _activeTokens[packId] = cancelToken;

    try {
      switch (packId) {
        case OfflinePackId.quranSurahList:
          yield OfflinePackState(
            id: packId,
            status: OfflineDownloadStatus.downloading,
            progress: 0.1,
            completedItems: 0,
            totalItems: 1,
          );
          final res = await _dioClient.dio.get<Map<String, dynamic>>(
            ApiConstants.quranSurahsEndpoint,
            cancelToken: cancelToken,
          );
          final body = res.data;
          if (body == null) {
            throw const FormatException('Empty response from /quran');
          }

          yield OfflinePackState(
            id: packId,
            status: OfflineDownloadStatus.validating,
            progress: 0.9,
            completedItems: 1,
            totalItems: 1,
          );
          final surahs = SurahListResponseModel.fromJson(body).surahs;
          if (surahs.length < 114) {
            throw const FormatException('Incomplete surah list');
          }
          final bytes = await _localStore.saveValidatedPack(
            packId: packId,
            payload: body,
            downloadedAt: DateTime.now(),
          );
          yield OfflinePackState(
            id: packId,
            status: OfflineDownloadStatus.completed,
            progress: 1,
            completedItems: 1,
            totalItems: 1,
            sizeBytes: bytes,
            downloadedAt: DateTime.now(),
          );

        case OfflinePackId.quranSelectedSurahs:
        case OfflinePackId.quranJuz30:
          final surahNumbers = packId.surahNumbers;
          final total = surahNumbers.length;
          final bundle = <String, dynamic>{};

          for (var i = 0; i < total; i++) {
            if (cancelToken.isCancelled) {
              throw DioException(
                requestOptions: RequestOptions(path: ''),
                type: DioExceptionType.cancel,
              );
            }
            final surahNum = surahNumbers[i];
            yield OfflinePackState(
              id: packId,
              status: OfflineDownloadStatus.downloading,
              progress: i / total,
              completedItems: i,
              totalItems: total,
            );
            final res = await _dioClient.dio.get<Map<String, dynamic>>(
              ApiConstants.quranSurahDetailEndpoint(surahNum),
              cancelToken: cancelToken,
            );
            final body = res.data;
            if (body == null) {
              throw FormatException('Empty response for surah $surahNum');
            }
            bundle['$surahNum'] = body;
          }

          yield OfflinePackState(
            id: packId,
            status: OfflineDownloadStatus.validating,
            progress: 0.95,
            completedItems: total,
            totalItems: total,
          );
          for (final surahNum in surahNumbers) {
            final detail = SurahDetailResponseModel.fromJson(
              bundle['$surahNum'] as Map<String, dynamic>,
            ).detail;
            if (detail.ayahs.isEmpty) {
              throw FormatException('Empty ayahs for surah $surahNum');
            }
          }
          final bytes = await _localStore.saveValidatedPack(
            packId: packId,
            payload: bundle,
            downloadedAt: DateTime.now(),
          );
          yield OfflinePackState(
            id: packId,
            status: OfflineDownloadStatus.completed,
            progress: 1,
            completedItems: total,
            totalItems: total,
            sizeBytes: bytes,
            downloadedAt: DateTime.now(),
          );

        case OfflinePackId.hadithStarter:
          const totalPages = 5;
          final pages = <Map<String, dynamic>>[];

          for (var page = 1; page <= totalPages; page++) {
            if (cancelToken.isCancelled) {
              throw DioException(
                requestOptions: RequestOptions(path: ''),
                type: DioExceptionType.cancel,
              );
            }
            yield OfflinePackState(
              id: packId,
              status: OfflineDownloadStatus.downloading,
              progress: (page - 1) / totalPages,
              completedItems: page - 1,
              totalItems: totalPages,
            );
            final res = await _dioClient.dio.get<Map<String, dynamic>>(
              ApiConstants.hadithExploreEndpoint,
              queryParameters: {'page': page, 'limit': 15},
              cancelToken: cancelToken,
            );
            final body = res.data;
            if (body == null) {
              throw FormatException('Empty response for hadith page $page');
            }
            pages.add(body);
          }

          yield OfflinePackState(
            id: packId,
            status: OfflineDownloadStatus.validating,
            progress: 0.95,
            completedItems: totalPages,
            totalItems: totalPages,
          );
          var count = 0;
          for (final pageBody in pages) {
            count +=
                HadithListResponseModel.fromJson(pageBody).pageResult.items.length;
          }
          if (count == 0) {
            throw const FormatException('No hadith items validated');
          }
          final bytes = await _localStore.saveValidatedPack(
            packId: packId,
            payload: pages,
            downloadedAt: DateTime.now(),
          );
          yield OfflinePackState(
            id: packId,
            status: OfflineDownloadStatus.completed,
            progress: 1,
            completedItems: totalPages,
            totalItems: totalPages,
            sizeBytes: bytes,
            downloadedAt: DateTime.now(),
          );
      }
    } on DioException catch (error) {
      await _localStore.cleanupTempFile(packId);
      if (error.type == DioExceptionType.cancel) {
        yield OfflinePackState(
          id: packId,
          status: OfflineDownloadStatus.cancelled,
        );
      } else {
        final mapped = DioClient.mapDioException(error);
        yield OfflinePackState(
          id: packId,
          status: OfflineDownloadStatus.failed,
          errorMessage: mapped.message,
        );
      }
    } catch (error) {
      await _localStore.cleanupTempFile(packId);
      yield OfflinePackState(
        id: packId,
        status: OfflineDownloadStatus.failed,
        errorMessage: 'Validasi atau unduhan gagal: $error',
      );
    } finally {
      _activeTokens.remove(packId);
    }
  }

  @override
  Future<void> cancelDownload(OfflinePackId packId) async {
    final token = _activeTokens[packId];
    if (token != null && !token.isCancelled) {
      token.cancel('Cancelled by user');
    }
    await _localStore.cleanupTempFile(packId);
  }

  @override
  Future<void> deletePack(OfflinePackId packId) =>
      _localStore.deletePack(packId);

  @override
  Future<void> deleteAllPacks() => _localStore.deleteAllPacks();

  @override
  Future<int> getTotalStorageBytes() => _localStore.getTotalStorageBytes();

  @override
  Future<List<SurahSummary>?> readOfflineSurahs() =>
      _localStore.readOfflineSurahs();

  @override
  Future<SurahDetail?> readOfflineSurahDetail(int surahNumber) =>
      _localStore.readOfflineSurahDetail(surahNumber);

  @override
  Future<HadithPageResult?> readOfflineHadithPage({
    int page = 1,
    int limit = 15,
  }) =>
      _localStore.readOfflineHadithPage(page: page, limit: limit);

  @override
  Future<Hadith?> readOfflineHadithDetail(int id) =>
      _localStore.readOfflineHadithDetail(id);
}
