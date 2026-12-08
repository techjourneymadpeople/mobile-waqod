import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:waqod/features/audio/domain/entities/audio_track.dart';
import 'package:waqod/features/audio/domain/repositories/audio_player_gateway.dart';
import 'package:waqod/features/audio/presentation/providers/audio_player_provider.dart';

class FakeAudioPlayerGateway implements AudioPlayerGateway {
  final _positionController = StreamController<Duration>.broadcast();
  final _durationController = StreamController<Duration?>.broadcast();
  final _statusController = StreamController<AudioPlaybackStatus>.broadcast();
  final _indexController = StreamController<int?>.broadcast();

  bool shouldThrowOnSetQueue = false;
  AudioRepeatMode? lastRepeatMode;
  Duration? lastSeekPosition;
  int currentIndex = 0;

  @override
  Stream<Duration> get positionStream => _positionController.stream;

  @override
  Stream<Duration?> get durationStream => _durationController.stream;

  @override
  Stream<AudioPlaybackStatus> get statusStream => _statusController.stream;

  @override
  Stream<int?> get currentIndexStream => _indexController.stream;

  @override
  Future<void> setQueue(List<AudioTrack> tracks, {int initialIndex = 0}) async {
    if (shouldThrowOnSetQueue) {
      throw Exception('Network error');
    }
    currentIndex = initialIndex;
    _indexController.add(initialIndex);
    _durationController.add(const Duration(seconds: 30));
  }

  @override
  Future<void> play() async {
    _statusController.add(AudioPlaybackStatus.playing);
  }

  @override
  Future<void> pause() async {
    _statusController.add(AudioPlaybackStatus.paused);
  }

  @override
  Future<void> stop() async {
    _statusController.add(AudioPlaybackStatus.idle);
  }

  @override
  Future<void> seek(Duration position) async {
    lastSeekPosition = position;
    _positionController.add(position);
  }

  @override
  Future<void> seekToIndex(int index) async {
    currentIndex = index;
    _indexController.add(index);
  }

  @override
  Future<void> setRepeatMode(AudioRepeatMode mode) async {
    lastRepeatMode = mode;
  }

  @override
  Future<void> dispose() async {
    await _positionController.close();
    await _durationController.close();
    await _statusController.close();
    await _indexController.close();
  }
}

const _sampleTracks = [
  AudioTrack(
    id: '1:1',
    title: 'Al-Fatihah • Ayat 1',
    subtitle: 'Murottal Surah Al-Fatihah',
    url: 'https://cdn.myquran.com/audio/ayah/001001.mp3',
    surahNumber: 1,
    ayahNumber: 1,
  ),
  AudioTrack(
    id: '1:2',
    title: 'Al-Fatihah • Ayat 2',
    subtitle: 'Murottal Surah Al-Fatihah',
    url: 'https://cdn.myquran.com/audio/ayah/001002.mp3',
    surahNumber: 1,
    ayahNumber: 2,
  ),
];

void main() {
  group('AudioPlayerController', () {
    late FakeAudioPlayerGateway fakeGateway;
    late ProviderContainer container;

    setUp(() {
      fakeGateway = FakeAudioPlayerGateway();
      container = ProviderContainer(
        overrides: [
          audioPlayerGatewayProvider.overrideWithValue(fakeGateway),
        ],
      );
    });

    tearDown(() {
      container.dispose();
    });

    test('playQueue, togglePlayPause, seek, next, and previous work', () async {
      final controller = container.read(audioPlayerProvider.notifier);

      await controller.playQueue(_sampleTracks);
      await Future<void>.delayed(Duration.zero);

      var state = container.read(audioPlayerProvider);
      expect(state.status, AudioPlaybackStatus.playing);
      expect(state.currentTrack?.id, '1:1');
      expect(state.hasNext, isTrue);

      await controller.togglePlayPause();
      await Future<void>.delayed(Duration.zero);
      expect(
        container.read(audioPlayerProvider).status,
        AudioPlaybackStatus.paused,
      );

      await controller.seek(const Duration(seconds: 12));
      expect(fakeGateway.lastSeekPosition, const Duration(seconds: 12));
      expect(
        container.read(audioPlayerProvider).position,
        const Duration(seconds: 12),
      );

      await controller.next();
      await Future<void>.delayed(Duration.zero);
      expect(container.read(audioPlayerProvider).currentTrack?.id, '1:2');

      await controller.previous();
      await Future<void>.delayed(Duration.zero);
      expect(container.read(audioPlayerProvider).currentTrack?.id, '1:1');
    });

    test('cycleRepeatMode cycles off -> one -> all -> off', () async {
      final controller = container.read(audioPlayerProvider.notifier);

      expect(
        container.read(audioPlayerProvider).repeatMode,
        AudioRepeatMode.off,
      );

      await controller.cycleRepeatMode();
      expect(
        container.read(audioPlayerProvider).repeatMode,
        AudioRepeatMode.one,
      );
      expect(fakeGateway.lastRepeatMode, AudioRepeatMode.one);

      await controller.cycleRepeatMode();
      expect(
        container.read(audioPlayerProvider).repeatMode,
        AudioRepeatMode.all,
      );

      await controller.cycleRepeatMode();
      expect(
        container.read(audioPlayerProvider).repeatMode,
        AudioRepeatMode.off,
      );
    });

    test('handles audio error and recovers on retry', () async {
      fakeGateway.shouldThrowOnSetQueue = true;
      final controller = container.read(audioPlayerProvider.notifier);

      await controller.playQueue(_sampleTracks);
      var state = container.read(audioPlayerProvider);
      expect(state.status, AudioPlaybackStatus.error);
      expect(state.errorMessage, isNotNull);

      fakeGateway.shouldThrowOnSetQueue = false;
      await controller.retry();
      await Future<void>.delayed(Duration.zero);
      state = container.read(audioPlayerProvider);
      expect(state.status, AudioPlaybackStatus.playing);
      expect(state.errorMessage, isNull);
    });

    test('stop resets state to idle', () async {
      final controller = container.read(audioPlayerProvider.notifier);
      await controller.playQueue(_sampleTracks);
      await Future<void>.delayed(Duration.zero);

      await controller.stop();
      final state = container.read(audioPlayerProvider);
      expect(state.status, AudioPlaybackStatus.idle);
      expect(state.hasActiveTrack, isFalse);
    });
  });
}
