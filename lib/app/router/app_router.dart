import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:waqod/features/hadith/presentation/pages/hadith_detail_page.dart';
import 'package:waqod/features/hadith/presentation/pages/hadith_page.dart';
import 'package:waqod/features/hijri_calendar/presentation/pages/hijri_calendar_page.dart';
import 'package:waqod/features/home/presentation/pages/home_page.dart';
import 'package:waqod/features/offline_content/presentation/pages/offline_content_page.dart';
import 'package:waqod/features/prayer/presentation/pages/prayer_page.dart';
import 'package:waqod/features/quran/presentation/pages/quran_page.dart';
import 'package:waqod/features/quran/presentation/pages/surah_reader_page.dart';
import 'package:waqod/shared/widgets/waqod_scaffold_shell.dart';

/// Named route paths for Waqod navigation.
abstract final class AppRoutes {
  static const String home = '/home';
  static const String quran = '/quran';
  static const String prayer = '/prayer';
  static const String hadith = '/hadith';
  static const String calendar = '/calendar';
  static const String settings = '/settings';
  static const String offlineContent = '/offline-content';

  static String quranSurah(int surahNumber, {int? ayah}) {
    if (ayah != null) {
      return '/quran/surah/$surahNumber?ayah=$ayah';
    }
    return '/quran/surah/$surahNumber';
  }

  static String hadithDetail(int id) => '/hadith/$id';
}

/// Riverpod provider for the application [GoRouter].
final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppRoutes.home,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return WaqodScaffoldShell(
            navigationShell: navigationShell,
            onOpenSettings: () => context.push(AppRoutes.settings),
          );
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (context, state) => HomePage(
                  onNavigateToRoute: (route) => context.go(route),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.quran,
                builder: (context, state) => QuranPage(
                  onOpenSurah: (surahNumber, {ayah}) => context.push(
                    AppRoutes.quranSurah(surahNumber, ayah: ayah),
                  ),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.prayer,
                builder: (context, state) => const PrayerPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.hadith,
                builder: (context, state) => HadithPage(
                  onOpenHadith: (id) =>
                      context.push(AppRoutes.hadithDetail(id)),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.calendar,
                builder: (context, state) => const HijriCalendarPage(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/quran/surah/:surahNumber',
        builder: (context, state) {
          final surahNumber =
              int.tryParse(state.pathParameters['surahNumber'] ?? '') ?? 1;
          final initialAyah =
              int.tryParse(state.uri.queryParameters['ayah'] ?? '');
          return SurahReaderPage(
            surahNumber: surahNumber,
            initialAyah: initialAyah,
          );
        },
      ),
      GoRoute(
        path: '/hadith/:id',
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '') ?? 1;
          return HadithDetailPage(
            hadithId: id,
            onNavigateHadith: (nextId) =>
                context.pushReplacement(AppRoutes.hadithDetail(nextId)),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.offlineContent,
        builder: (context, state) => const OfflineContentPage(),
      ),
      GoRoute(
        path: AppRoutes.settings,
        builder: (context, state) => const _SettingsPlaceholderPage(),
      ),
    ],
  );
});

class _SettingsPlaceholderPage extends StatelessWidget {
  const _SettingsPlaceholderPage();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengaturan'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            leading: const Icon(Icons.download_for_offline_outlined),
            title: const Text('Konten Offline'),
            subtitle: const Text('Kelola unduhan Al-Qur\'an & Hadis offline'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => context.push(AppRoutes.offlineContent),
          ),
        ],
      ),
    );
  }
}
