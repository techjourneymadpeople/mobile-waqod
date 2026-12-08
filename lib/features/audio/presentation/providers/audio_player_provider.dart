import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:waqod/features/audio/data/services/just_audio_player_gateway.dart';
import 'package:waqod/features/audio/domain/entities/audio_track.dart';
import 'package:waqod/features/audio/domain/repositories/audio_player_gateway.dart';

final audioPlayerGatewayProvider = Provider<AudioPlayerGateway>((ref) {
  final gateway = JustAudioPlayerGateway();
  ref.onDispose(gateway.dispose);
  return gateway;
});

/// Controls Quran murottal audio playback, queue navigation, seek, repeat, and errors.
class AudioPlayerController extends Notifier<AudioPlayerState> {
  StreamSubscription<Duration>? _positionSub;
  StreamSubscription<Duration?>? _durationSub;
  StreamSubscription<AudioPlaybackStatus>? _statusSub;
  StreamSubscription<int?>? _indexSub;

  AudioPlayerGateway get _gateway => ref.read(audioPlayerGatewayProvider);

  @override
  AudioPlayerState build() {
    _positionSub?.cancel();
    _durationSub?.cancel();
    _statusSub?.cancel();
    _indexSub?.cancel();

    _positionSub = _gateway.positionStream.listen((position) {
      if (state.status == AudioPlaybackStatus.idle) return;
      state = state.copyWith(position: position);
    });

    _durationSub = _gateway.durationStream.listen((duration) {
      if (state.status == AudioPlaybackStatus.idle) return;
      if (duration != null) {
        state = state.copyWith(duration: duration);
      }
    });

    _statusSub = _gateway.statusStream.listen((status) {
      if (state.queue.isEmpty) return;
      if (state.status == AudioPlaybackStatus.error &&
          status == AudioPlaybackStatus.idle) {
        return;
      }
      state = state.copyWith(status: status);
    });

    _indexSub = _gateway.currentIndexStream.listen((index) {
      if (index != null && index >= 0 && index < state.queue.length) {
        state = state.copyWith(currentIndex: index);
      }
    });

    ref.onDispose(() {
      _positionSub?.cancel();
      _durationSub?.cancel();
      _statusSub?.cancel();
      _indexSub?.cancel();
    });

    return const AudioPlayerState();
  }

  Future<void> playQueue(
    List<AudioTrack> tracks, {
    int initialIndex = 0,
  }) async {
    if (tracks.isEmpty) return;
    final clampedIndex = initialIndex.clamp(0, tracks.length - 1);

    state = state.copyWith(
      status: AudioPlaybackStatus.loading,
      queue: tracks,
      currentIndex: clampedIndex,
      position: Duration.zero,
      duration: Duration.zero,
      clearError: true,
    );

    try {
      await _gateway.setQueue(tracks, initialIndex: clampedIndex);
      await _gateway.setRepeatMode(state.repeatMode);
      await _gateway.play();
    } catch (_) {
      state = state.copyWith(
        status: AudioPlaybackStatus.error,
        errorMessage:
            'Gagal memutar audio murottal. Periksa koneksi internet Anda.',
      );
    }
  }

  Future<void> togglePlayPause() async {
    if (!state.hasActiveTrack) return;
    try {
      if (state.status == AudioPlaybackStatus.playing) {
        await _gateway.pause();
      } else if (state.status == AudioPlaybackStatus.completed) {
        await _gateway.seek(Duration.zero);
        await _gateway.play();
      } else {
        await _gateway.play();
      }
    } catch (_) {
      state = state.copyWith(
        status: AudioPlaybackStatus.error,
        errorMessage: 'Gagal mengubah status pemutaran audio.',
      );
    }
  }

  Future<void> seek(Duration position) async {
    if (!state.hasActiveTrack) return;
    try {
      await _gateway.seek(position);
      state = state.copyWith(position: position);
    } catch (_) {
      state = state.copyWith(
        status: AudioPlaybackStatus.error,
        errorMessage: 'Gagal memindahkan posisi audio.',
      );
    }
  }

  Future<void> next() async {
    if (!state.hasNext) return;
    try {
      await _gateway.seekToIndex(state.currentIndex + 1);
      await _gateway.play();
    } catch (_) {
      state = state.copyWith(
        status: AudioPlaybackStatus.error,
        errorMessage: 'Gagal memutar ayat berikutnya.',
      );
    }
  }

  Future<void> previous() async {
    if (!state.hasPrevious) return;
    try {
      await _gateway.seekToIndex(state.currentIndex - 1);
      await _gateway.play();
    } catch (_) {
      state = state.copyWith(
        status: AudioPlaybackStatus.error,
        errorMessage: 'Gagal memutar ayat sebelumnya.',
      );
    }
  }

  Future<void> cycleRepeatMode() async {
    final nextMode = switch (state.repeatMode) {
      AudioRepeatMode.off => AudioRepeatMode.one,
      AudioRepeatMode.one => AudioRepeatMode.all,
      AudioRepeatMode.all => AudioRepeatMode.off,
    };
    state = state.copyWith(repeatMode: nextMode);
    try {
      await _gateway.setRepeatMode(nextMode);
    } catch (_) {
      // Keep UI repeat state consistent even if backend rejects temporarily.
    }
  }

  Future<void> retry() async {
    if (state.queue.isEmpty) return;
    await playQueue(state.queue, initialIndex: state.currentIndex);
  }

  Future<void> stop() async {
    try {
      await _gateway.stop();
    } catch (_) {
      // Ignore stop errors when resetting UI state.
    }
    state = const AudioPlayerState();
  }
}

final audioPlayerProvider =
    NotifierProvider<AudioPlayerController, AudioPlayerState>(
  AudioPlayerController.new,
);
