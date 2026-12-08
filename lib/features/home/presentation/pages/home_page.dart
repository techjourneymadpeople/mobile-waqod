import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:waqod/app/router/app_router.dart';
import 'package:waqod/app/theme/app_spacing.dart';
import 'package:waqod/core/errors/app_exception.dart';
import 'package:waqod/features/home/domain/entities/home_dashboard.dart';
import 'package:waqod/features/home/presentation/providers/home_dashboard_provider.dart';
import 'package:waqod/features/home/presentation/widgets/continue_reading_card.dart';
import 'package:waqod/features/home/presentation/widgets/daily_ayah_card.dart';
import 'package:waqod/features/home/presentation/widgets/daily_hadith_card.dart';
import 'package:waqod/features/home/presentation/widgets/hijri_header_card.dart';
import 'package:waqod/features/home/presentation/widgets/prayer_summary_card.dart';
import 'package:waqod/features/home/presentation/widgets/quick_access_row.dart';
import 'package:waqod/shared/widgets/waqod_state_view.dart';

/// Home Dashboard screen displaying prayer summary, Hijri date,
/// continue reading, daily ayah, daily hadith, and quick access shortcuts.
class HomePage extends ConsumerWidget {
  const HomePage({
    super.key,
    required this.onNavigateToRoute,
  });

  final ValueChanged<String> onNavigateToRoute;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncDashboard = ref.watch(homeDashboardProvider);

    return asyncDashboard.when(
      loading: () => const WaqodLoadingView(message: 'Memuat beranda...'),
      error: (error, _) {
        if (error is NetworkException &&
            error.type == NetworkErrorType.connection) {
          return WaqodOfflineView(
            onRetry: () => ref.read(homeDashboardProvider.notifier).refresh(),
          );
        }
        final message = error is AppException
            ? error.message
            : 'Gagal memuat data beranda. Silakan coba lagi.';
        return WaqodErrorView(
          message: message,
          onRetry: () => ref.read(homeDashboardProvider.notifier).refresh(),
        );
      },
      data: (dashboard) {
        if (dashboard.isEmpty) {
          return WaqodEmptyView(
            title: 'Data Beranda Kosong',
            message: 'Belum ada ringkasan yang dapat ditampilkan saat ini.',
            action: OutlinedButton(
              onPressed: () =>
                  ref.read(homeDashboardProvider.notifier).refresh(),
              child: const Text('Muat Ulang'),
            ),
          );
        }

        return _HomeDashboardContent(
          dashboard: dashboard,
          onRefresh: () => ref.read(homeDashboardProvider.notifier).refresh(),
          onNavigateToRoute: onNavigateToRoute,
        );
      },
    );
  }
}

class _HomeDashboardContent extends StatelessWidget {
  const _HomeDashboardContent({
    required this.dashboard,
    required this.onRefresh,
    required this.onNavigateToRoute,
  });

  final HomeDashboard dashboard;
  final Future<void> Function() onRefresh;
  final ValueChanged<String> onNavigateToRoute;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(AppSpacing.s16),
            children: [
              if (dashboard.hijriDate != null) ...[
                HijriHeaderCard(
                  hijriDate: dashboard.hijriDate!,
                  onTap: () => onNavigateToRoute(AppRoutes.calendar),
                ),
                const SizedBox(height: AppSpacing.s12),
              ],
              if (dashboard.prayerSummary != null) ...[
                PrayerSummaryCard(
                  summary: dashboard.prayerSummary!,
                  onOpenPrayer: () => onNavigateToRoute(AppRoutes.prayer),
                ),
                const SizedBox(height: AppSpacing.s12),
              ],
              QuickAccessRow(
                onOpenQuran: () => onNavigateToRoute(AppRoutes.quran),
                onOpenPrayer: () => onNavigateToRoute(AppRoutes.prayer),
                onOpenHadith: () => onNavigateToRoute(AppRoutes.hadith),
                onOpenCalendar: () => onNavigateToRoute(AppRoutes.calendar),
              ),
              const SizedBox(height: AppSpacing.s12),
              ContinueReadingCard(
                continueReading: dashboard.continueReading,
                onOpenQuran: () {
                  final last = dashboard.continueReading;
                  if (last != null) {
                    onNavigateToRoute(
                      AppRoutes.quranSurah(
                        last.surahNumber,
                        ayah: last.ayahNumber,
                      ),
                    );
                  } else {
                    onNavigateToRoute(AppRoutes.quran);
                  }
                },
              ),
              if (dashboard.dailyAyah != null) ...[
                const SizedBox(height: AppSpacing.s12),
                DailyAyahCard(ayah: dashboard.dailyAyah!),
              ],
              if (dashboard.dailyHadith != null) ...[
                const SizedBox(height: AppSpacing.s12),
                DailyHadithCard(hadith: dashboard.dailyHadith!),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
