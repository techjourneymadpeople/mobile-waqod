import 'package:waqod/features/hadith/domain/entities/hadith.dart';
import 'package:waqod/features/offline_content/domain/entities/offline_content_pack.dart';
import 'package:waqod/features/quran/domain/entities/surah.dart';

/// Repository contract for managing optional offline content downloads and storage.
abstract interface class OfflineContentRepository {
  Future<List<OfflinePackState>> loadAllPackStates();

  Stream<OfflinePackState> downloadPack(OfflinePackId packId);

  Future<void> cancelDownload(OfflinePackId packId);

  Future<void> deletePack(OfflinePackId packId);

  Future<void> deleteAllPacks();

  Future<int> getTotalStorageBytes();

  Future<List<SurahSummary>?> readOfflineSurahs();

  Future<SurahDetail?> readOfflineSurahDetail(int surahNumber);

  Future<HadithPageResult?> readOfflineHadithPage({
    int page = 1,
    int limit = 15,
  });

  Future<Hadith?> readOfflineHadithDetail(int id);
}
