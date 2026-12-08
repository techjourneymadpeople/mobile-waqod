/// Downloadable offline content packages supported by Waqod.
enum OfflinePackId {
  quranSurahList(
    title: 'Daftar 114 Surah',
    description: 'Metadata seluruh 114 surah Al-Qur\'an untuk penelusuran offline.',
  ),
  quranSelectedSurahs(
    title: 'Surah Pilihan',
    description:
        'Al-Fatihah, Al-Kahfi, Yasin, Ar-Rahman, Al-Waqiah, dan Al-Mulk beserta terjemahan & tafsir.',
  ),
  quranJuz30(
    title: 'Juz 30 (Juz Amma)',
    description:
        '37 surah (An-Naba\' hingga An-Nas) beserta teks Arab, terjemahan, dan tafsir.',
  ),
  hadithStarter(
    title: 'Hadis Pilihan (75 Hadis)',
    description:
        '5 halaman pertama koleksi Ensiklopedia Hadis untuk bacaan offline.',
  );

  const OfflinePackId({
    required this.title,
    required this.description,
  });

  final String title;
  final String description;

  /// Surah numbers included in Surah-based packs.
  List<int> get surahNumbers => switch (this) {
        OfflinePackId.quranSurahList => const [],
        OfflinePackId.quranSelectedSurahs => const [1, 18, 36, 55, 56, 67],
        OfflinePackId.quranJuz30 => [for (var i = 78; i <= 114; i++) i],
        OfflinePackId.hadithStarter => const [],
      };
}

/// Lifecycle state of an offline content pack download.
enum OfflineDownloadStatus {
  notDownloaded,
  downloading,
  validating,
  completed,
  failed,
  cancelled,
}

/// Immutable state for a single downloadable offline pack.
class OfflinePackState {
  const OfflinePackState({
    required this.id,
    this.status = OfflineDownloadStatus.notDownloaded,
    this.progress = 0,
    this.completedItems = 0,
    this.totalItems = 0,
    this.sizeBytes,
    this.downloadedAt,
    this.errorMessage,
  });

  final OfflinePackId id;
  final OfflineDownloadStatus status;
  final double progress;
  final int completedItems;
  final int totalItems;
  final int? sizeBytes;
  final DateTime? downloadedAt;
  final String? errorMessage;

  bool get isBusy =>
      status == OfflineDownloadStatus.downloading ||
      status == OfflineDownloadStatus.validating;

  bool get isCompleted => status == OfflineDownloadStatus.completed;

  OfflinePackState copyWith({
    OfflineDownloadStatus? status,
    double? progress,
    int? completedItems,
    int? totalItems,
    int? sizeBytes,
    bool clearSizeBytes = false,
    DateTime? downloadedAt,
    bool clearDownloadedAt = false,
    String? errorMessage,
    bool clearError = false,
  }) {
    return OfflinePackState(
      id: id,
      status: status ?? this.status,
      progress: progress ?? this.progress,
      completedItems: completedItems ?? this.completedItems,
      totalItems: totalItems ?? this.totalItems,
      sizeBytes: clearSizeBytes ? null : (sizeBytes ?? this.sizeBytes),
      downloadedAt:
          clearDownloadedAt ? null : (downloadedAt ?? this.downloadedAt),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}
