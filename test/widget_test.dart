import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:waqod/app/app.dart';
import 'package:waqod/app/theme/app_colors.dart';
import 'package:waqod/app/theme/app_theme.dart';
import 'package:waqod/core/network/api_result.dart';
import 'package:waqod/core/services/preferences_service.dart';
import 'package:waqod/features/home/domain/entities/home_dashboard.dart';
import 'package:waqod/features/home/domain/repositories/home_repository.dart';
import 'package:waqod/features/home/presentation/providers/home_dashboard_provider.dart';
import 'package:waqod/features/quran/domain/entities/quran_reading_state.dart';
import 'package:waqod/features/quran/domain/entities/surah.dart';
import 'package:waqod/features/quran/domain/repositories/quran_repository.dart';
import 'package:waqod/features/quran/presentation/providers/quran_providers.dart';

class _StubHomeRepository implements HomeRepository {
  @override
  Future<ApiResult<HomeDashboard>> fetchDashboard({
    required String cityId,
    DateTime? now,
  }) async {
    return const ApiSuccess(
      HomeDashboard(
        hijriDate: HijriDateSummary(
          hijriFormatted: 'Selasa, 29 Jumadilakhir 1448 H',
          gregorianFormatted: 'Selasa, 8 Desember 2026',
          day: 29,
          monthName: 'Jumadilakhir',
          year: 1448,
        ),
      ),
    );
  }
}

class _StubQuranRepository implements QuranRepository {
  @override
  Future<ApiResult<List<SurahSummary>>> getSurahs() async {
    return const ApiSuccess([
      SurahSummary(
        number: 1,
        name: 'Al-Fatihah',
        nameLatin: 'Al-Fatihah',
        numberOfAyahs: 7,
        translation: 'Pembukaan',
        revelation: 'Makkiyah',
        description: 'Pembukaan',
      ),
    ]);
  }

  @override
  Future<ApiResult<SurahDetail>> getSurahDetail(int surahNumber) async {
    return const ApiSuccess(
      SurahDetail(
        number: 1,
        name: 'Al-Fatihah',
        nameLatin: 'Al-Fatihah',
        nameArabic: 'الفاتحة',
        numberOfAyahs: 7,
        translation: 'Pembukaan',
        revelation: 'Makkiyah',
        description: 'Pembukaan',
        ayahs: [],
      ),
    );
  }

  @override
  Future<List<AyahBookmark>> getBookmarks() async => const [];

  @override
  Future<void> toggleBookmark(AyahBookmark bookmark) async {}

  @override
  Future<List<ReadingHistoryEntry>> getReadingHistory() async => const [];

  @override
  Future<ReadingHistoryEntry?> getLastReadingPosition() async => null;

  @override
  Future<void> saveReadingPosition(ReadingHistoryEntry entry) async {}

  @override
  Future<QuranTypographySettings> getTypographySettings() async =>
      const QuranTypographySettings();

  @override
  Future<void> saveTypographySettings(
    QuranTypographySettings settings,
  ) async {}
}

void main() {
  late SharedPreferences prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  List<Override> buildOverrides() => [
        sharedPreferencesProvider.overrideWithValue(prefs),
        homeRepositoryProvider.overrideWithValue(_StubHomeRepository()),
        quranRepositoryProvider.overrideWithValue(_StubQuranRepository()),
      ];

  group('WaqodApp Shell & Navigation Regression', () {
    testWidgets('renders 5 bottom navigation destinations and switches tabs',
        (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        ProviderScope(
          overrides: buildOverrides(),
          child: const WaqodApp(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.byType(NavigationRail), findsNothing);

      final navBar = find.byType(NavigationBar);
      expect(find.descendant(of: navBar, matching: find.text('Beranda')),
          findsOneWidget);
      expect(find.descendant(of: navBar, matching: find.text("Qur'an")),
          findsOneWidget);
      expect(find.descendant(of: navBar, matching: find.text('Salat')),
          findsOneWidget);
      expect(find.descendant(of: navBar, matching: find.text('Hadis')),
          findsOneWidget);
      expect(find.descendant(of: navBar, matching: find.text('Kalender')),
          findsOneWidget);

      await tester.tap(
        find.descendant(of: navBar, matching: find.text("Qur'an")),
      );
      await tester.pumpAndSettle();

      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.text("Qur'an"),
        ),
        findsOneWidget,
      );
    });

    testWidgets('navigates to Settings from AppBar action', (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        ProviderScope(
          overrides: buildOverrides(),
          child: const WaqodApp(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Pengaturan'));
      await tester.pumpAndSettle();

      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.text('Pengaturan'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('renders without overflow at 320 dp width and 1.5x text scale',
        (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        ProviderScope(
          overrides: buildOverrides(),
          child: const MediaQuery(
            data: MediaQueryData(
              size: Size(320, 640),
              textScaler: TextScaler.linear(1.5),
            ),
            child: WaqodApp(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(NavigationBar), findsOneWidget);
    });

    testWidgets('uses NavigationRail on tablet width (>= 600 dp)',
        (tester) async {
      tester.view.physicalSize = const Size(840, 1024);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        ProviderScope(
          overrides: buildOverrides(),
          child: const WaqodApp(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('applies Light and Dark mode via themeModeProvider',
        (tester) async {
      final container = ProviderContainer(
        overrides: buildOverrides(),
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const WaqodApp(),
        ),
      );
      await tester.pumpAndSettle();

      container.read(themeModeProvider.notifier).setThemeMode(ThemeMode.light);
      await tester.pumpAndSettle();
      expect(
        Theme.of(tester.element(find.byType(Scaffold).first))
            .scaffoldBackgroundColor,
        AppColors.lightBackground,
      );

      container.read(themeModeProvider.notifier).setThemeMode(ThemeMode.dark);
      await tester.pumpAndSettle();
      expect(
        Theme.of(tester.element(find.byType(Scaffold).first))
            .scaffoldBackgroundColor,
        AppColors.darkBackground,
      );
    });
  });
}
