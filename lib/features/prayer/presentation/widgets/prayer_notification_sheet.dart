import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:waqod/app/theme/app_radius.dart';
import 'package:waqod/app/theme/app_spacing.dart';
import 'package:waqod/features/prayer/domain/entities/prayer_models.dart';
import 'package:waqod/features/prayer/presentation/providers/prayer_providers.dart';

/// Modal bottom sheet for managing prayer notifications and azan audio preferences.
class PrayerNotificationSheet extends ConsumerWidget {
  const PrayerNotificationSheet({
    super.key,
    required this.schedule,
    required this.city,
  });

  final DailyPrayerSchedule schedule;
  final PrayerCity city;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(prayerNotificationSettingsProvider).valueOrNull ??
        const PrayerNotificationSettings();
    final controller =
        ref.read(prayerNotificationSettingsProvider.notifier);
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.s24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Notifikasi & Audio Azan', style: textTheme.titleLarge),
            const SizedBox(height: AppSpacing.s12),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Aktifkan Pengingat Salat'),
              subtitle: const Text(
                'Jadwalkan notifikasi lokal sesuai waktu salat hari ini.',
              ),
              value: settings.enabled,
              onChanged: controller.setGlobalEnabled,
            ),
            const Divider(),
            const SizedBox(height: AppSpacing.s8),
            Text('Waktu Salat', style: textTheme.titleMedium),
            for (final prayer in PrayerName.values)
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('${prayer.label} (${schedule.timeFor(prayer)})'),
                value: settings.perPrayerEnabled[prayer] ?? true,
                onChanged: settings.enabled
                    ? (val) => controller.setPrayerEnabled(prayer, val)
                    : null,
              ),
            const SizedBox(height: AppSpacing.s12),
            Text('Pengaturan Audio Azan', style: textTheme.titleMedium),
            const SizedBox(height: AppSpacing.s8),
            Wrap(
              spacing: AppSpacing.s8,
              runSpacing: AppSpacing.s8,
              children: [
                for (final mode in AzanAudioMode.values)
                  ChoiceChip(
                    label: Text(mode.label),
                    selected: settings.azanAudioMode == mode,
                    onSelected: (_) => controller.setAzanAudioMode(mode),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.s16),
            Container(
              padding: const EdgeInsets.all(AppSpacing.s12),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHighest,
                borderRadius: AppRadius.mediumBorder,
              ),
              child: Text(
                'Catatan: Ketepatan waktu notifikasi bergantung pada kebijakan latar belakang dan penghemat baterai perangkat Android Anda.',
                style: textTheme.bodyMedium,
              ),
            ),
            const SizedBox(height: AppSpacing.s16),
            FilledButton(
              onPressed: () async {
                final ok = await controller.applyScheduleNotifications(
                  schedule: schedule,
                  city: city,
                );
                if (!context.mounted) return;
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      ok
                          ? (settings.enabled
                              ? 'Pengingat salat untuk ${city.name} dijadwalkan.'
                              : 'Pengingat salat dinonaktifkan.')
                          : 'Izin notifikasi diperlukan untuk menjadwalkan pengingat.',
                    ),
                  ),
                );
              },
              child: const Text('Simpan & Terapkan'),
            ),
          ],
        ),
      ),
    );
  }
}
