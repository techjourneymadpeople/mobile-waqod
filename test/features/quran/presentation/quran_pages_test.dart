import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:waqod/app/theme/app_theme.dart';
import 'package:waqod/core/errors/app_exception.dart';
import 'package:waqod/core/network/api_result.dart';
import 'package:waqod/core/services/preferences_service.dart';
import 'package:waqod/features/audio/presentation/providers/audio_player_provider.dart';
import 'package:waqod/features/quran/data/datasources/quran_local_datasource.dart';
import 'package:waqod/features/quran/domain/entities/quran_reading_state.dart';
import 'package:waqod/features/quran/domain/entities/surah.dart';
import 'package:waqod/features/quran/domain/repositories/quran_repository.dart';
import 'package:waqod/features/quran/presentation/pages/quran_page.dart';
import 'package:waqod/features/quran/presentation/pages/surah_reader_page.dart';
import 'package:waqod/features/quran/presentation/providers/quran_providers.dart';
import 'package:waqod/shared/widgets/waqod_state_view.dart';

import '../../audio/presentation/audio_player_provider_test.dart';

class _FakeQuranRepository implements QuranRepository {
  _FakeQuranRepository({
    required this.local,
    this.surahsResult,
    this.detailResult,
  });

  final QuranLocalDataSource local;
  final ApiResult<List<SurahSummary>>? surahsResult;
  final ApiResult<SurahDetail>? detailResult;

  @override
  Future<ApiResult<List<SurahSummary>>> getSurahs() async =>
      surahsResult ?? const ApiSuccess(_sampleSurahs);

  @override
  Future<ApiResult<SurahDetail>> getSurahDetail(int surahNumber) async =>
      detailResult ?? const ApiSuccess(_sampleDetail);

  @override
  Future<List<AyahBookmark>> getBookmarks() => local.getBookmarks();

  @override
  Future<void> toggleBookmark(AyahBookmark bookmark) =>
      local.toggleBookmark(bookmark);

  @override
  Future<List<ReadingHistoryEntry>> getReadingHistory() =>
      local.getReadingHistory();

  @override
  Future<ReadingHistoryEntry?> getLastReadingPosition() =>
      local.getLastReadingPosition();

  @override
  Future<void> saveReadingPosition(ReadingHistoryEntry entry) =>
      local.saveReadingPosition(entry);

  @override
  Future<QuranTypographySettings> getTypographySettings() =>
      local.getTypographySettings();

  @override
  Future<void> saveTypographySettings(QuranTypographySettings settings) =>
      local.saveTypographySettings(settings);
}

const _sampleSurahs = [
  SurahSummary(
    number: 1,
    name: 'Al-Fatihah',
    nameLatin: 'Al-Fatihah',
    numberOfAyahs: 7,
    translation: 'Pembukaan',
    revelation: 'Makkiyah',
    description: 'Pembukaan',
  ),
  SurahSummary(
    number: 2,
    name: 'Al-Baqarah',
    nameLatin: 'Al-Baqarah',
    numberOfAyahs: 286,
    translation: 'Sapi Betina',
    revelation: 'Madaniyah',
    description: 'Sapi Betina',
  ),
];

const _sampleDetail = SurahDetail(
  number: 1,
  name: 'Al-Fatihah',
  nameLatin: 'Al-Fatihah',
  nameArabic: 'الفاتحة',
  numberOfAyahs: 7,
  translation: 'Pembukaan',
  revelation: 'Makkiyah',
  description: 'Pembukaan',
  ayahs: [
    Ayah(
      id: 1,
      surahNumber: 1,
      ayahNumber: 1,
      arabicText: 'بِسْمِ اللّٰهِ الرَّحْمٰنِ الرَّحِيْمِ',
      translation: 'Dengan nama Allah Yang Maha Pengasih, Maha Penyayang.',
      audioUrl: 'https://cdn.myquran.com/audio/ayah/001001.mp3',
      tafsir: TafsirContent(
        kemenagShort: 'Tafsir ringkas ayat 1.',
        quraish: 'Tafsir Quraish ayat 1.',
      ),
    ),
  ],
);

void main() {
  late SharedPreferences prefs;
  late QuranLocalDataSource local;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    local = QuranLocalDataSource(prefs);
  });

  group('QuranPage', () {
    testWidgets('renders surah list and filters by search query',
        (tester) async {
      int? openedSurah;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            quranRepositoryProvider.overrideWithValue(
              _FakeQuranRepository(local: local),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.light(),
            home: Scaffold(
              body: QuranPage(
                onOpenSurah: (surahNumber, {ayah}) => openedSurah = surahNumber,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Al-Fatihah'), findsOneWidget);
      expect(find.text('Al-Baqarah'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'Baqarah');
      await tester.pumpAndSettle();

      expect(find.text('Al-Fatihah'), findsNothing);
      expect(find.text('Al-Baqarah'), findsOneWidget);

      await tester.tap(find.text('Al-Baqarah'));
      expect(openedSurah, 2);
    });

    testWidgets('plays ayah audio and shows mini-player bar', (tester) async {
      final fakeGateway = FakeAudioPlayerGateway();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            audioPlayerGatewayProvider.overrideWithValue(fakeGateway),
            quranRepositoryProvider.overrideWithValue(
              _FakeQuranRepository(local: local),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.light(),
            home: const SurahReaderPage(surahNumber: 1),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Putar Audio Ayat'));
      await tester.pumpAndSettle();

      expect(find.text('Al-Fatihah • Ayat 1'), findsOneWidget);
      expect(find.byTooltip('Jeda Audio Ayat'), findsOneWidget);
    });

    testWidgets('renders offline view on connection error', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            quranRepositoryProvider.overrideWithValue(
              _FakeQuranRepository(
                local: local,
                surahsResult: const ApiFailure(
                  NetworkException(
                    message: 'Offline',
                    type: NetworkErrorType.connection,
                  ),
                ),
              ),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.light(),
            home: Scaffold(
              body: QuranPage(onOpenSurah: (_, {ayah}) {}),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(WaqodOfflineView), findsOneWidget);
    });
  });

  group('SurahReaderPage', () {
    testWidgets('renders ayahs, toggles bookmark, marks last read, opens tafsir',
        (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            quranRepositoryProvider.overrideWithValue(
              _FakeQuranRepository(local: local),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.light(),
            home: const SurahReaderPage(surahNumber: 1),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Al-Fatihah'), findsWidgets);
      expect(find.text('بِسْمِ اللّٰهِ الرَّحْمٰنِ الرَّحِيْمِ'), findsOneWidget);

      await tester.tap(find.byTooltip('Simpan Bookmark'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Hapus Bookmark'), findsOneWidget);

      await tester.tap(find.byTooltip('Tandai Terakhir Dibaca'));
      await tester.pumpAndSettle();
      expect(find.text('Ayat 1 • Terakhir Dibaca'), findsOneWidget);

      await tester.tap(find.byTooltip('Lihat Tafsir'));
      await tester.pumpAndSettle();
      expect(find.text('Tafsir Al-Fatihah : 1'), findsOneWidget);
      expect(find.text('Tafsir ringkas ayat 1.'), findsOneWidget);
    });

    testWidgets('opens Arabic typography sheet and toggles translation',
        (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            quranRepositoryProvider.overrideWithValue(
              _FakeQuranRepository(local: local),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.light(),
            home: const SurahReaderPage(surahNumber: 1),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Dengan nama Allah Yang Maha Pengasih, Maha Penyayang.'),
        findsOneWidget,
      );

      await tester.tap(find.byTooltip('Tampilan Baca'));
      await tester.pumpAndSettle();
      expect(find.text("Tampilan Baca Qur'an"), findsOneWidget);

      await tester.tap(find.text('Tampilkan Terjemahan'));
      await tester.pumpAndSettle();
      Navigator.of(tester.element(find.text("Tampilan Baca Qur'an"))).pop();
      await tester.pumpAndSettle();

      expect(
        find.text('Dengan nama Allah Yang Maha Pengasih, Maha Penyayang.'),
        findsNothing,
      );
    });

    testWidgets('plays ayah audio and shows mini-player bar', (tester) async {
      final fakeGateway = FakeAudioPlayerGateway();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            audioPlayerGatewayProvider.overrideWithValue(fakeGateway),
            quranRepositoryProvider.overrideWithValue(
              _FakeQuranRepository(local: local),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.light(),
            home: const SurahReaderPage(surahNumber: 1),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Putar Audio Ayat'));
      await tester.pumpAndSettle();

      expect(find.text('Al-Fatihah • Ayat 1'), findsOneWidget);
      expect(find.byTooltip('Jeda Audio Ayat'), findsOneWidget);
    });

    testWidgets('renders offline view on connection error', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            quranRepositoryProvider.overrideWithValue(
              _FakeQuranRepository(
                local: local,
                detailResult: const ApiFailure(
                  NetworkException(
                    message: 'Offline',
                    type: NetworkErrorType.connection,
                  ),
                ),
              ),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.light(),
            home: const SurahReaderPage(surahNumber: 1),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(WaqodOfflineView), findsOneWidget);
    });

    testWidgets('renders without overflow at 320 dp width and 1.5x text scale',
        (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            quranRepositoryProvider.overrideWithValue(
              _FakeQuranRepository(local: local),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.light(),
            home: const MediaQuery(
              data: MediaQueryData(
                size: Size(320, 640),
                textScaler: TextScaler.linear(1.5),
              ),
              child: SurahReaderPage(surahNumber: 1),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });
  });
}
