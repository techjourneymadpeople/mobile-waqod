import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:waqod/app/theme/app_spacing.dart';
import 'package:waqod/app/theme/app_theme.dart';
import 'package:waqod/features/offline_content/presentation/providers/offline_content_providers.dart';
import 'package:waqod/features/prayer/domain/entities/prayer_models.dart';
import 'package:waqod/features/prayer/presentation/providers/prayer_providers.dart';
import 'package:waqod/features/prayer/presentation/widgets/prayer_notification_sheet.dart';
import 'package:waqod/features/quran/domain/entities/quran_reading_state.dart';
import 'package:waqod/features/quran/presentation/providers/quran_providers.dart';
import 'package:waqod/features/quran/presentation/widgets/quran_typography_sheet.dart';
import 'package:waqod/shared/widgets/waqod_surface_card.dart';

/// Application Settings page covering Theme, Quran typography,
/// Prayer notifications, Offline Content storage, and Attribution.
class SettingsPage extends ConsumerWidget {
  const SettingsPage({
    super.key,
    required this.onOpenOfflineContent,
    required this.onOpenPrayer,
  });

  final VoidCallback onOpenOfflineContent;
  final VoidCallback onOpenPrayer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final typography = ref.watch(quranTypographyProvider).valueOrNull ??
        const QuranTypographySettings();
    final notifSettings =
        ref.watch(prayerNotificationSettingsProvider).valueOrNull ??
            const PrayerNotificationSettings();
    final prayerSchedule = ref.watch(prayerScheduleProvider).valueOrNull;
    final offlineView = ref.watch(offlineContentProvider).valueOrNull;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengaturan'),
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.s16),
            children: [
              WaqodSurfaceCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Tema Aplikasi', style: textTheme.titleMedium),
                    const SizedBox(height: AppSpacing.s12),
                    Wrap(
                      spacing: AppSpacing.s8,
                      runSpacing: AppSpacing.s8,
                      children: [
                        ChoiceChip(
                          label: const Text('Sistem'),
                          selected: themeMode == ThemeMode.system,
                          onSelected: (_) => ref
                              .read(themeModeProvider.notifier)
                              .setThemeMode(ThemeMode.system),
                        ),
                        ChoiceChip(
                          label: const Text('Terang'),
                          selected: themeMode == ThemeMode.light,
                          onSelected: (_) => ref
                              .read(themeModeProvider.notifier)
                              .setThemeMode(ThemeMode.light),
                        ),
                        ChoiceChip(
                          label: const Text('Gelap'),
                          selected: themeMode == ThemeMode.dark,
                          onSelected: (_) => ref
                              .read(themeModeProvider.notifier)
                              .setThemeMode(ThemeMode.dark),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.s12),
              WaqodSurfaceCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.text_fields_rounded),
                      title: const Text('Tipografi Al-Qur\'an & Tafsir'),
                      subtitle: Text(
                        'Ukuran Arab ${typography.arabicFontSize.round()} sp • ${typography.tafsirSource.label}',
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () {
                        showModalBottomSheet<void>(
                          context: context,
                          isScrollControlled: true,
                          builder: (_) => const QuranTypographySheet(),
                        );
                      },
                    ),
                    const Divider(),
                    ListTile(
                      leading: const Icon(Icons.notifications_outlined),
                      title: const Text('Notifikasi Waktu Salat'),
                      subtitle: Text(
                        notifSettings.enabled
                            ? 'Aktif (${notifSettings.azanAudioMode.label})'
                            : 'Nonaktif',
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () {
                        if (prayerSchedule != null) {
                          showModalBottomSheet<void>(
                            context: context,
                            isScrollControlled: true,
                            builder: (_) => PrayerNotificationSheet(
                              schedule: prayerSchedule.schedule,
                              city: prayerSchedule.city,
                            ),
                          );
                        } else {
                          onOpenPrayer();
                        }
                      },
                    ),
                    const Divider(),
                    ListTile(
                      leading: const Icon(Icons.download_for_offline_outlined),
                      title: const Text('Konten Offline & Penyimpanan'),
                      subtitle: Text(
                        offlineView != null
                            ? 'Terpakai: ${_formatBytes(offlineView.totalStorageBytes)}'
                            : 'Kelola unduhan Al-Qur\'an & Hadis offline',
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: onOpenOfflineContent,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.s12),
              WaqodSurfaceCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Tentang Waqod', style: textTheme.titleMedium),
                    const SizedBox(height: AppSpacing.s8),
                    Text(
                      'Waqod — Your Daily Islamic Companion (v1.0.0)',
                      style: textTheme.bodyLarge,
                    ),
                    const SizedBox(height: AppSpacing.s4),
                    Text(
                      'Sumber data Al-Qur\'an, Jadwal Salat (Kemenag RI), Hadis, dan Kalender Hijriah: MyQuran API v3 (api.myquran.com/v3/doc).',
                      style: textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _formatBytes(int bytes) {
    if (bytes <= 0) return '0 KB';
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    }
    return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }
}
