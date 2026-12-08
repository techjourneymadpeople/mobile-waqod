/// Repeat behavior for Quran audio playback.
enum AudioRepeatMode {
  off('Mati'),
  one('Ulang Ayat'),
  all('Ulang Semua');

  const AudioRepeatMode(this.label);

  final String label;
}

/// High-level playback lifecycle status.
enum AudioPlaybackStatus {
  idle,
  loading,
  playing,
  paused,
  completed,
  error,
}

/// Represents a single playable Quran audio item (Surah or Ayah).
class AudioTrack {
  const AudioTrack({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.url,
    required this.surahNumber,
    this.ayahNumber,
  });

  final String id;
  final String title;
  final String subtitle;
  final String url;
  final int surahNumber;
  final int? ayahNumber;
}

/// Immutable state of the Quran audio player.
class AudioPlayerState {
  const AudioPlayerState({
    this.status = AudioPlaybackStatus.idle,
    this.queue = const [],
    this.currentIndex = 0,
    this.position = Duration.zero,
    this.duration = Duration.zero,
    this.repeatMode = AudioRepeatMode.off,
    this.errorMessage,
  });

  final AudioPlaybackStatus status;
  final List<AudioTrack> queue;
  final int currentIndex;
  final Duration position;
  final Duration duration;
  final AudioRepeatMode repeatMode;
  final String? errorMessage;

  AudioTrack? get currentTrack =>
      (currentIndex >= 0 && currentIndex < queue.length)
          ? queue[currentIndex]
          : null;

  bool get hasActiveTrack =>
      currentTrack != null && status != AudioPlaybackStatus.idle;

  bool get hasNext => currentIndex + 1 < queue.length;

  bool get hasPrevious => currentIndex > 0;

  AudioPlayerState copyWith({
    AudioPlaybackStatus? status,
    List<AudioTrack>? queue,
    int? currentIndex,
    Duration? position,
    Duration? duration,
    AudioRepeatMode? repeatMode,
    String? errorMessage,
    bool clearError = false,
  }) {
    return AudioPlayerState(
      status: status ?? this.status,
      queue: queue ?? this.queue,
      currentIndex: currentIndex ?? this.currentIndex,
      position: position ?? this.position,
      duration: duration ?? this.duration,
      repeatMode: repeatMode ?? this.repeatMode,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}
