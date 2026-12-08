import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:waqod/features/hadith/data/models/hadith_api_models.dart';
import 'package:waqod/features/hadith/domain/entities/hadith.dart';
import 'package:waqod/features/offline_content/domain/entities/offline_content_pack.dart';
import 'package:waqod/features/quran/data/models/quran_api_models.dart';
import 'package:waqod/features/quran/domain/entities/surah.dart';

/// Local file + metadata store for validated offline datasets.
class OfflineContentLocalStore {
  OfflineContentLocalStore(
    this._prefs, {
    Future<Directory> Function()? baseDirectoryProvider,
  }) : _baseDirectoryProvider =
            baseDirectoryProvider ?? getApplicationDocumentsDirectory;

  final SharedPreferences _prefs;
  final Future<Directory> Function() _baseDirectoryProvider;

  static const String _metaKey = 'waqod_offline_packs_v1';

  Future<Directory> _offlineDir() async {
    final base = await _baseDirectoryProvider();
    final dir = Directory('${base.path}${Platform.pathSeparator}waqod_offline');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  File _packFile(Directory dir, OfflinePackId id) =>
      File('${dir.path}${Platform.pathSeparator}${id.name}.json');

  File _tempPackFile(Directory dir, OfflinePackId id) =>
      File('${dir.path}${Platform.pathSeparator}${id.name}.json.tmp');

  /// Loads persisted pack states and cleans up any interrupted/partial downloads.
  Future<List<OfflinePackState>> loadAllPackStates() async {
    final dir = await _offlineDir();
    final raw = _prefs.getString(_metaKey);
    final Map<String, dynamic> metaMap =
        (raw != null && raw.isNotEmpty) ? _safeDecodeMap(raw) : {};

    final states = <OfflinePackState>[];
    var metaDirty = false;

    for (final packId in OfflinePackId.values) {
      final tempFile = _tempPackFile(dir, packId);
      if (await tempFile.exists()) {
        await tempFile.delete();
      }

      final entry = metaMap[packId.name] as Map<String, dynamic>?;
      final statusName = entry?['status'] as String?;
      final status = OfflineDownloadStatus.values.firstWhere(
        (s) => s.name == statusName,
        orElse: () => OfflineDownloadStatus.notDownloaded,
      );

      // Recover safely from app interruption mid-download/validation.
      if (status == OfflineDownloadStatus.downloading ||
          status == OfflineDownloadStatus.validating) {
        metaMap.remove(packId.name);
        metaDirty = true;
        states.add(OfflinePackState(id: packId));
        continue;
      }

      final file = _packFile(dir, packId);
      if (status == OfflineDownloadStatus.completed && await file.exists()) {
        final bytes = await file.length();
        final downloadedAtStr = entry?['downloadedAt'] as String?;
        states.add(
          OfflinePackState(
            id: packId,
            status: OfflineDownloadStatus.completed,
            progress: 1,
            sizeBytes: bytes,
            downloadedAt: downloadedAtStr != null
                ? DateTime.tryParse(downloadedAtStr)
                : null,
          ),
        );
      } else {
        if (entry != null) {
          metaMap.remove(packId.name);
          metaDirty = true;
        }
        states.add(OfflinePackState(id: packId));
      }
    }

    if (metaDirty) {
      await _prefs.setString(_metaKey, jsonEncode(metaMap));
    }
    return states;
  }

  /// Atomically writes validated JSON payload for [packId] and returns measured bytes.
  Future<int> saveValidatedPack({
    required OfflinePackId packId,
    required Object payload,
    required DateTime downloadedAt,
  }) async {
    final dir = await _offlineDir();
    final tempFile = _tempPackFile(dir, packId);
    final finalFile = _packFile(dir, packId);

    final encoded = jsonEncode(payload);
    await tempFile.writeAsString(encoded, flush: true);
    if (await finalFile.exists()) {
      await finalFile.delete();
    }
    await tempFile.rename(finalFile.path);
    final bytes = await finalFile.length();

    final raw = _prefs.getString(_metaKey);
    final metaMap =
        (raw != null && raw.isNotEmpty) ? _safeDecodeMap(raw) : <String, dynamic>{};
    metaMap[packId.name] = {
      'status': OfflineDownloadStatus.completed.name,
      'sizeBytes': bytes,
      'downloadedAt': downloadedAt.toIso8601String(),
    };
    await _prefs.setString(_metaKey, jsonEncode(metaMap));
    return bytes;
  }

  Future<void> cleanupTempFile(OfflinePackId packId) async {
    final dir = await _offlineDir();
    final tempFile = _tempPackFile(dir, packId);
    if (await tempFile.exists()) {
      await tempFile.delete();
    }
  }

  Future<void> deletePack(OfflinePackId packId) async {
    final dir = await _offlineDir();
    final file = _packFile(dir, packId);
    if (await file.exists()) {
      await file.delete();
    }
    await cleanupTempFile(packId);

    final raw = _prefs.getString(_metaKey);
    if (raw != null && raw.isNotEmpty) {
      final metaMap = _safeDecodeMap(raw);
      metaMap.remove(packId.name);
      await _prefs.setString(_metaKey, jsonEncode(metaMap));
    }
  }

  Future<void> deleteAllPacks() async {
    for (final packId in OfflinePackId.values) {
      await deletePack(packId);
    }
  }

  Future<int> getTotalStorageBytes() async {
    final dir = await _offlineDir();
    var total = 0;
    for (final packId in OfflinePackId.values) {
      final file = _packFile(dir, packId);
      if (await file.exists()) {
        total += await file.length();
      }
    }
    return total;
  }

  Future<List<SurahSummary>?> readOfflineSurahs() async {
    final dir = await _offlineDir();
    final file = _packFile(dir, OfflinePackId.quranSurahList);
    if (!await file.exists()) return null;

    try {
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is Map<String, dynamic>) {
        return SurahListResponseModel.fromJson(decoded).surahs;
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<SurahDetail?> readOfflineSurahDetail(int surahNumber) async {
    final dir = await _offlineDir();
    for (final packId in [
      OfflinePackId.quranSelectedSurahs,
      OfflinePackId.quranJuz30,
    ]) {
      if (!packId.surahNumbers.contains(surahNumber)) continue;
      final file = _packFile(dir, packId);
      if (!await file.exists()) continue;

      try {
        final decoded = jsonDecode(await file.readAsString());
        if (decoded is Map<String, dynamic>) {
          final surahJson = decoded['$surahNumber'];
          if (surahJson is Map<String, dynamic>) {
            return SurahDetailResponseModel.fromJson(surahJson).detail;
          }
        }
      } catch (_) {
        continue;
      }
    }
    return null;
  }

  Future<HadithPageResult?> readOfflineHadithPage({
    int page = 1,
    int limit = 15,
  }) async {
    final all = await _readOfflineHadiths();
    if (all == null || all.isEmpty) return null;

    final start = (page - 1) * limit;
    if (start >= all.length) return null;
    final end = (start + limit).clamp(0, all.length);
    final totalPages = (all.length / limit).ceil();

    return HadithPageResult(
      items: all.sublist(start, end),
      currentPage: page,
      totalPages: totalPages,
      totalData: all.length,
      hasNext: page < totalPages,
      hasPrev: page > 1,
    );
  }

  Future<Hadith?> readOfflineHadithDetail(int id) async {
    final all = await _readOfflineHadiths();
    if (all == null) return null;
    return all.where((h) => h.id == id).firstOrNull;
  }

  Future<List<Hadith>?> _readOfflineHadiths() async {
    final dir = await _offlineDir();
    final file = _packFile(dir, OfflinePackId.hadithStarter);
    if (!await file.exists()) return null;

    try {
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is! List) return null;
      final items = <Hadith>[];
      for (final pageJson in decoded) {
        if (pageJson is Map<String, dynamic>) {
          items.addAll(HadithListResponseModel.fromJson(pageJson).pageResult.items);
        }
      }
      return items;
    } catch (_) {
      return null;
    }
  }

  static Map<String, dynamic> _safeDecodeMap(String raw) {
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map<String, dynamic> ? decoded : <String, dynamic>{};
    } catch (_) {
      return <String, dynamic>{};
    }
  }
}
