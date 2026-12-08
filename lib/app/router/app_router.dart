import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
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
                builder: (context, state) => const _ShellDestinationPage(
                  destination: WaqodDestination.home,
                  description:
                      'Ringkasan jadwal salat, tanggal Hijriah, lanjut baca, dan ayat harian.',
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.quran,
                builder: (context, state) => const _ShellDestinationPage(
                  destination: WaqodDestination.quran,
                  description:
                      'Daftar surah, Quran Reader, terjemahan, tafsir, dan bookmark ayat.',
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.prayer,
                builder: (context, state) => const _ShellDestinationPage(
                  destination: WaqodDestination.prayer,
                  description:
                      'Jadwal salat harian, countdown waktu salat berikutnya, dan lokasi.',
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.hadith,
                builder: (context, state) => const _ShellDestinationPage(
                  destination: WaqodDestination.hadith,
                  description:
                      'Eksplorasi koleksi hadis, pencarian, detail hadis, dan bookmark.',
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
