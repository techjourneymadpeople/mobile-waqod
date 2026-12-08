import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:waqod/app/theme/app_colors.dart';
import 'package:waqod/app/theme/app_radius.dart';
import 'package:waqod/app/theme/app_spacing.dart';
import 'package:waqod/core/errors/app_exception.dart';
import 'package:waqod/features/prayer/domain/entities/prayer_models.dart';
import 'package:waqod/features/prayer/presentation/providers/prayer_providers.dart';
import 'package:waqod/features/prayer/presentation/widgets/city_picker_sheet.dart';
import 'package:waqod/features/prayer/presentation/widgets/prayer_notification_sheet.dart';
import 'package:waqod/shared/widgets/waqod_state_view.dart';
import 'package:waqod/shared/widgets/waqod_surface_card.dart';

/// Prayer Management tab displaying city selection, daily prayer schedule,
/// next prayer countdown, cache status, and notification settings.
class PrayerPage extends ConsumerWidget {
  const PrayerPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheduleAsync = ref.watch(prayerScheduleProvider);

    return scheduleAsync.when(
      loading: () => const WaqodLoadingView(message: 'Memuat jadwal salat...'),
      error: (error, _) {
        if (error is NetworkException &&
            error.type == NetworkErrorType.connection) {
          return WaqodOfflineView(
            onRetry: () => ref.read(prayerScheduleProvider.notifier).refresh(),
          );
        }
        final message = error is AppException
            ? error.message
            : 'Gagal memuat jadwal salat.';
        return WaqodErrorView(
          message: message,
          onRetry: () => ref.read(prayerScheduleProvider.notifier).refresh(),
        );
      },
      data: (result) => _PrayerScheduleContent(result: result),
    );
  }
}

class _PrayerScheduleContent extends ConsumerWidget {
  const _PrayerScheduleContent({required this.result});

  final PrayerScheduleResult result;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final semantic = context.semanticColors;
    final schedule = result.schedule;
    final next = schedule.nextPrayerFrom(DateTime.now());

    return RefreshIndicator(
      onRefresh: () => ref.read(prayerScheduleProvider.notifier).refresh(),
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(AppSpacing.s16),
            children: [
              WaqodSurfaceCard(
                child: Wrap(
                  spacing: AppSpacing.s12,
                  runSpacing: AppSpacing.s8,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(result.city.name, style: textTheme.titleMedium),
                        const SizedBox(height: AppSpacing.s4),
                        Text(
                          result.provinceName.isNotEmpty
                              ? '${schedule.dateLabel} • ${result.provinceName}'
                              : schedule.dateLabel,
                          style: textTheme.bodyMedium,
                        ),
                      ],
                    ),
                    OutlinedButton.icon(
                      onPressed: () {
                        showModalBottomSheet<void>(
                          context: context,
                          isScrollControlled: true,
                          builder: (_) => CityPickerSheet(
                            onSelectCity: (city) => ref
                                .read(selectedPrayerCityProvider.notifier)
                                .selectCity(city),
                          ),
                        );
                      },
                      icon: const Icon(Icons.location_on_outlined),
                      label: const Text('Ganti Lokasi'),
                    ),
                  ],
                ),
              ),
              if (result.isFromCache) ...[
                const SizedBox(height: AppSpacing.s8),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.s12),
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerHighest,
                    borderRadius: AppRadius.mediumBorder,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.offline_pin_outlined,
                        size: 18,
                        color: semantic.warning,
                      ),
                      const SizedBox(width: AppSpacing.s8),
                      Expanded(
                        child: Text(
                          'Menampilkan jadwal tersimpan (offline). Tarik ke bawah untuk menyegarkan saat online.',
                          style: textTheme.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.s12),
              WaqodSurfaceCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Salat Berikutnya',
                      style: textTheme.labelMedium?.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s4),
                    Wrap(
                      spacing: AppSpacing.s8,
                      runSpacing: AppSpacing.s8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      alignment: WrapAlignment.spaceBetween,
                      children: [
                        Text(
                          '${next.prayer.label} • ${next.time}',
                          style: textTheme.headlineLarge,
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.s12,
                            vertical: AppSpacing.s4,
                          ),
                          decoration: BoxDecoration(
                            color: colorScheme.primaryContainer,
                            borderRadius: AppRadius.smallBorder,
                          ),
                          child: Text(
                            _formatRemaining(next.remaining),
                            style: textTheme.labelLarge?.copyWith(
                              color: colorScheme.onPrimaryContainer,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.s12),
                    OutlinedButton.icon(
                      onPressed: () {
                        showModalBottomSheet<void>(
                          context: context,
                          isScrollControlled: true,
                          builder: (_) => PrayerNotificationSheet(
                            schedule: schedule,
                            city: result.city,
                          ),
                        );
                      },
                      icon: const Icon(Icons.notifications_outlined),
                      label: const Text('Pengaturan Notifikasi'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.s12),
              WaqodSurfaceCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Jadwal Hari Ini', style: textTheme.titleMedium),
                    const SizedBox(height: AppSpacing.s12),
                    for (var i = 0; i < schedule.allTimes.length; i++) ...[
                      if (i > 0) const Divider(),
                      _PrayerScheduleRow(
                        label: schedule.allTimes[i].label,
                        time: schedule.allTimes[i].time,
                        isNext: schedule.allTimes[i].prayerName == next.prayer,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.s12),
              Text(
                'Sumber jadwal: Kementerian Agama RI melalui MyQuran API v3.',
                style: textTheme.labelMedium,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _formatRemaining(Duration duration) {
    final totalMinutes = duration.inMinutes.clamp(0, 24 * 60);
    final hours = totalMinutes ~/ 60;
    final minutes = totalMinutes % 60;
    if (hours > 0) {
      return 'dalam $hours j $minutes m';
    }
    return 'dalam $minutes m';
  }
}

class _PrayerScheduleRow extends StatelessWidget {
  const _PrayerScheduleRow({
    required this.label,
    required this.time,
    required this.isNext,
  });

  final String label;
  final String time;
  final bool isNext;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.s8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: textTheme.bodyLarge?.copyWith(
                fontWeight: isNext ? FontWeight.w700 : FontWeight.w400,
                color: isNext ? colorScheme.primary : null,
              ),
            ),
          ),
          Text(
            time,
            style: textTheme.titleMedium?.copyWith(
              color: isNext ? colorScheme.primary : null,
            ),
          ),
        ],
      ),
    );
  }
}
