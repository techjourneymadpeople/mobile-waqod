import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:waqod/features/hadith/presentation/pages/hadith_detail_page.dart';
import 'package:waqod/features/hadith/presentation/pages/hadith_page.dart';
import 'package:waqod/features/home/presentation/pages/home_page.dart';
import 'package:waqod/features/prayer/presentation/pages/prayer_page.dart';
import 'package:waqod/features/quran/presentation/pages/quran_page.dart';
import 'package:waqod/features/quran/presentation/pages/surah_reader_page.dart';
import 'package:waqod/shared/widgets/waqod_scaffold_shell.dart';
import 'package:waqod/shared/widgets/waqod_state_view.dart';

/// Named route paths for Waqod navigation.
abstract final class AppRoutes {
  static const String home = '/home';
  static const String quran = '/quran';
  static const String prayer = '/prayer';
  static const String hadith = '/hadith';
  static const String calendar = '/calendar';
  static const String settings = '/settings';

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
                builder: (context, state) => const _ShellDestinationPage(
                  destination: WaqodDestination.calendar,
                  description:
                      'Kalender Hijriah bulanan, konversi tanggal, dan hari penting Islam.',
                ),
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
        path: AppRoutes.settings,
        builder: (context, state) => const _SettingsPlaceholderPage(),
      ),
    ],
  );
});

class _ShellDestinationPage extends StatelessWidget {
  const _ShellDestinationPage({
    required this.destination,
    required this.description,
  });

  final WaqodDestination destination;
  final String description;

  @override
  Widget build(BuildContext context) {
    return WaqodEmptyView(
      icon: destination.icon,
      title: destination.label,
      message: description,
    );
  }
}

class _SettingsPlaceholderPage extends StatelessWidget {
  const _SettingsPlaceholderPage();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengaturan'),
      ),
      body: const WaqodEmptyView(
        icon: Icons.settings_outlined,
        title: 'Pengaturan',
        message:
            'Tema, ukuran teks Al-Qur\'an, notifikasi salat, dan manajemen konten offline.',
      ),
    );
  }
}
