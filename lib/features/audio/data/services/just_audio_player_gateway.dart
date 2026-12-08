import 'package:just_audio/just_audio.dart';
import 'package:waqod/features/audio/domain/entities/audio_track.dart';
import 'package:waqod/features/audio/domain/repositories/audio_player_gateway.dart';

/// `just_audio` implementation of [AudioPlayerGateway].
class JustAudioPlayerGateway implements AudioPlayerGateway {
  JustAudioPlayerGateway({AudioPlayer? player})
      : _player = player ?? AudioPlayer();

  final AudioPlayer _player;

  @override
  Stream<Duration> get positionStream => _player.positionStream;

  @override
  Stream<Duration?> get durationStream => _player.durationStream;

  @override
  Stream<int?> get currentIndexStream => _player.currentIndexStream;

  @override
  Stream<AudioPlaybackStatus> get statusStream =>
      _player.playerStateStream.map((state) {
        switch (state.processingState) {
          case ProcessingState.idle:
            return AudioPlaybackStatus.idle;
          case ProcessingState.loading:
          case ProcessingState.buffering:
            return AudioPlaybackStatus.loading;
          case ProcessingState.ready:
            return state.playing
                ? AudioPlaybackStatus.playing
                : AudioPlaybackStatus.paused;
          case ProcessingState.completed:
            return AudioPlaybackStatus.completed;
        }
      });

  @override
  Future<void> setQueue(List<AudioTrack> tracks, {int initialIndex = 0}) async {
    final sources = tracks
        .map((track) => AudioSource.uri(Uri.parse(track.url), tag: track.id))
        .toList();
    final playlist = ConcatenatingAudioSource(children: sources);
    await _player.setAudioSource(
      playlist,
      initialIndex: initialIndex,
      initialPosition: Duration.zero,
    );
  }

  @override
  Future<void> play() => _player.play();

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> stop() => _player.stop();

  @override
  Future<void> seek(Duration position) => _player.seek(position);

  @override
  Future<void> seekToIndex(int index) =>
      _player.seek(Duration.zero, index: index);

  @override
  Future<void> setRepeatMode(AudioRepeatMode mode) {
    final loopMode = switch (mode) {
      AudioRepeatMode.off => LoopMode.off,
      AudioRepeatMode.one => LoopMode.one,
      AudioRepeatMode.all => LoopMode.all,
    };
    return _player.setLoopMode(loopMode);
  }

  @override
  Future<void> dispose() => _player.dispose();
}
