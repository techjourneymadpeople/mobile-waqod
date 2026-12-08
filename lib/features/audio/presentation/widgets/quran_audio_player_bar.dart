import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:waqod/app/theme/app_colors.dart';
import 'package:waqod/app/theme/app_spacing.dart';
import 'package:waqod/features/audio/domain/entities/audio_track.dart';
import 'package:waqod/features/audio/presentation/providers/audio_player_provider.dart';

/// Persistent bottom mini-player bar for Quran audio playback.
class QuranAudioPlayerBar extends ConsumerWidget {
  const QuranAudioPlayerBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final audioState = ref.watch(audioPlayerProvider);
    final track = audioState.currentTrack;
    if (!audioState.hasActiveTrack || track == null) {
      return const SizedBox.shrink();
    }

    final colorScheme = Theme.of(context).colorScheme;
    final semantic = context.semanticColors;
    final textTheme = Theme.of(context).textTheme;
    final controller = ref.read(audioPlayerProvider.notifier);

    final durationMs = audioState.duration.inMilliseconds;
    final positionMs = audioState.position.inMilliseconds.clamp(
      0,
      durationMs > 0 ? durationMs : 1,
    );

    return Material(
      color: colorScheme.surface,
      shape: Border(top: BorderSide(color: semantic.borderSubtle)),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.s16,
            AppSpacing.s8,
            AppSpacing.s16,
            AppSpacing.s8,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          track.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.titleMedium,
                        ),
                        Text(
                          track.subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.labelMedium,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: controller.stop,
                    tooltip: 'Tutup Pemutar',
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              if (audioState.status == AudioPlaybackStatus.error) ...[
                const SizedBox(height: AppSpacing.s4),
                Wrap(
                  spacing: AppSpacing.s8,
                  runSpacing: AppSpacing.s4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      audioState.errorMessage ?? 'Gagal memutar audio.',
                      style: textTheme.bodyMedium?.copyWith(
                        color: colorScheme.error,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: controller.retry,
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ] else ...[
                Row(
                  children: [
                    Text(
                      _formatDuration(audioState.position),
                      style: textTheme.labelMedium,
                    ),
                    Expanded(
                      child: Slider(
                        value: durationMs > 0 ? positionMs.toDouble() : 0,
                        max: durationMs > 0 ? durationMs.toDouble() : 1,
                        onChanged: durationMs > 0
                            ? (value) => controller.seek(
                                  Duration(milliseconds: value.round()),
                                )
                            : null,
                      ),
                    ),
                    Text(
                      _formatDuration(audioState.duration),
                      style: textTheme.labelMedium,
                    ),
                  ],
                ),
                Wrap(
                  alignment: WrapAlignment.spaceEvenly,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    IconButton(
                      onPressed: audioState.hasPrevious
                          ? controller.previous
                          : null,
                      tooltip: 'Sebelumnya',
                      icon: const Icon(Icons.skip_previous_rounded),
                    ),
                    if (audioState.status == AudioPlaybackStatus.loading)
                      const SizedBox(
                        width: AppSpacing.minTouchTarget,
                        height: AppSpacing.minTouchTarget,
                        child: Center(
                          child: SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(strokeWidth: 2.5),
                          ),
                        ),
                      )
                    else
                      IconButton.filled(
                        onPressed: controller.togglePlayPause,
                        tooltip: audioState.status == AudioPlaybackStatus.playing
                            ? 'Jeda'
                            : 'Putar',
                        icon: Icon(
                          audioState.status == AudioPlaybackStatus.playing
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                        ),
                      ),
                    IconButton(
                      onPressed: audioState.hasNext ? controller.next : null,
                      tooltip: 'Berikutnya',
                      icon: const Icon(Icons.skip_next_rounded),
                    ),
                    IconButton(
                      onPressed: controller.cycleRepeatMode,
                      tooltip: 'Ulangi: ${audioState.repeatMode.label}',
                      icon: Icon(
                        audioState.repeatMode == AudioRepeatMode.one
                            ? Icons.repeat_one_rounded
                            : Icons.repeat_rounded,
                        color: audioState.repeatMode == AudioRepeatMode.off
                            ? null
                            : colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  static String _formatDuration(Duration duration) {
    final totalSeconds = duration.inSeconds.clamp(0, 359999);
    final minutes = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }
}
