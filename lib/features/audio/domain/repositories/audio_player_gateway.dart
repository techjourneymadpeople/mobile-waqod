import 'package:waqod/features/audio/domain/entities/audio_track.dart';

/// Abstraction over the underlying audio engine (`just_audio`) for testability.
abstract interface class AudioPlayerGateway {
  Stream<Duration> get positionStream;

  Stream<Duration?> get durationStream;

  Stream<AudioPlaybackStatus> get statusStream;

  Stream<int?> get currentIndexStream;

  Future<void> setQueue(List<AudioTrack> tracks, {int initialIndex = 0});

  Future<void> play();

  Future<void> pause();

  Future<void> stop();

  Future<void> seek(Duration position);

  Future<void> seekToIndex(int index);

  Future<void> setRepeatMode(AudioRepeatMode mode);

  Future<void> dispose();
}
