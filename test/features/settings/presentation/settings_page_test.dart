import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:waqod/app/theme/app_theme.dart';
import 'package:waqod/core/network/api_result.dart';
import 'package:waqod/core/services/preferences_service.dart';
import 'package:waqod/features/hadith/domain/entities/hadith.dart';
import 'package:waqod/features/offline_content/domain/entities/offline_content_pack.dart';
import 'package:waqod/features/offline_content/domain/repositories/offline_content_repository.dart';
import 'package:waqod/features/offline_content/presentation/providers/offline_content_providers.dart';
import 'package:waqod/features/prayer/domain/entities/prayer_models.dart';
import 'package:waqod/features/prayer/domain/repositories/prayer_repository.dart';
import 'package:waqod/features/prayer/presentation/providers/prayer_providers.dart';
import 'package:waqod/features/quran/domain/entities/quran_reading_state.dart';
import 'package:waqod/features/quran/domain/entities/surah.dart';
import 'package:waqod/features/quran/domain/repositories/quran_repository.dart';
import 'package:waqod/features/quran/presentation/providers/quran_providers.dart';
import 'package:waqod/features/settings/presentation/pages/settings_page.dart';

class _StubOfflineRepo implements OfflineContentRepository {
  @override
  Future<void> cancelDownload(OfflinePackId packId) async {}
  @override
  Future<void> deleteAllPacks() async {}
  @override
  Future<void> deletePack(OfflinePackId packId) async {}
  @override
  Stream<OfflinePackState> downloadPack(OfflinePackId packId) =>
      const Stream.empty();
  @override
  Future<int> getTotalStorageBytes() async => 0;
  @override
  Future<List<OfflinePackState>> loadAllPackStates() async => const [];
  @override
  Future<Hadith?> readOfflineHadithDetail(int id) async => null;
  @override
  Future<HadithPageResult?> readOfflineHadithPage({
    int page = 1,
    int limit = 15,
  }) async =>
      null;
  @override
  Future<SurahDetail?> readOfflineSurahDetail(int surahNumber) async => null;
  @override
  Future<List<SurahSummary>?> readOfflineSurahs() async => null;
}

class _StubPrayerRepo implements PrayerRepository {
  @override
  Future<ApiResult<List<PrayerCity>>> getCities({String? keyword}) async =>
      const ApiSuccess([]);
  @override
  Future<PrayerNotificationSettings> getNotificationSettings() async =>
      const PrayerNotificationSettings();
  @override
  Future<PrayerCity> getSelectedCity() async =>
      const PrayerCity(id: 'jkt', name: 'KOTA JAKARTA');
  @override
  Future<ApiResult<PrayerScheduleResult>> getTodaySchedule({
    required PrayerCity city,
    DateTime? now,
  }) async =>
      ApiSuccess(
        PrayerScheduleResult(
          city: city,
          provinceName: 'DKI JAKARTA',
          schedule: const DailyPrayerSchedule(
            dateKey: '2026-12-08',
            dateLabel: 'Selasa, 08/12/2026',
            imsak: '03:58',
            subuh: '04:08',
            terbit: '05:27',
            dhuha: '05:56',
            dzuhur: '11:48',
            ashar: '15:14',
            maghrib: '18:02',
            isya: '19:17',
          ),
        ),
      );
  @override
  Future<void> saveNotificationSettings(
    PrayerNotificationSettings settings,
  ) async {}
  @override
  Future<void> saveSelectedCity(PrayerCity city) async {}
}

class _StubQuranRepo implements QuranRepository {
  @override
  Future<List<AyahBookmark>> getBookmarks() async => const [];
  @override
  Future<ReadingHistoryEntry?> getLastReadingPosition() async => null;
  @override
  Future<List<ReadingHistoryEntry>> getReadingHistory() async => const [];
  @override
  Future<ApiResult<SurahDetail>> getSurahDetail(int surahNumber) async =>
      throw UnimplementedError();
  @override
  Future<ApiResult<List<SurahSummary>>> getSurahs() async =>
      const ApiSuccess([]);
  @override
  Future<QuranTypographySettings> getTypographySettings() async =>
      const QuranTypographySettings();
  @override
  Future<void> saveReadingPosition(ReadingHistoryEntry entry) async {}
  @override
  Future<void> saveTypographySettings(QuranTypographySettings settings) async {}
  @override
  Future<void> toggleBookmark(AyahBookmark bookmark) async {}
}

void main() {
  late SharedPreferences prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  List<Override> buildOverrides() => [
        sharedPreferencesProvider.overrideWithValue(prefs),
        offlineContentRepositoryProvider.overrideWithValue(_StubOfflineRepo()),
        prayerRepositoryProvider.overrideWithValue(_StubPrayerRepo()),
        quranRepositoryProvider.overrideWithValue(_StubQuranRepo()),
      ];

  group('SettingsPage', () {
    testWidgets('changes and persists theme, opens typography, triggers offline',
        (tester) async {
      var openedOffline = false;
      final container = ProviderContainer(overrides: buildOverrides());
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.light(),
            home: SettingsPage(
              onOpenOfflineContent: () => openedOffline = true,
              onOpenPrayer: () {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Tema Aplikasi'), findsOneWidget);
      expect(find.text('Tentang Waqod'), findsOneWidget);

      await tester.tap(find.text('Gelap'));
      await tester.pumpAndSettle();
      expect(container.read(themeModeProvider), ThemeMode.dark);
      expect(prefs.getString('waqod_theme_mode'), 'dark');

      await tester.tap(find.text('Konten Offline & Penyimpanan'));
      expect(openedOffline, isTrue);

      await tester.tap(find.text('Tipografi Al-Qur\'an & Tafsir'));
      await tester.pumpAndSettle();
      expect(find.text("Tampilan Baca Qur'an"), findsOneWidget);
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
          child: MaterialApp(
            theme: AppTheme.light(),
            home: MediaQuery(
              data: const MediaQueryData(
                size: Size(320, 640),
                textScaler: TextScaler.linear(1.5),
              ),
              child: SettingsPage(
                onOpenOfflineContent: () {},
                onOpenPrayer: () {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });
  });
}
