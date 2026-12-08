import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:waqod/app/theme/app_theme.dart';
import 'package:waqod/core/errors/app_exception.dart';
import 'package:waqod/core/network/api_result.dart';
import 'package:waqod/core/services/preferences_service.dart';
import 'package:waqod/features/hadith/data/datasources/hadith_local_datasource.dart';
import 'package:waqod/features/hadith/domain/entities/hadith.dart';
import 'package:waqod/features/hadith/domain/repositories/hadith_repository.dart';
import 'package:waqod/features/hadith/presentation/pages/hadith_detail_page.dart';
import 'package:waqod/features/hadith/presentation/pages/hadith_page.dart';
import 'package:waqod/features/hadith/presentation/providers/hadith_providers.dart';
import 'package:waqod/shared/widgets/waqod_state_view.dart';

class _FakeHadithRepository implements HadithRepository {
  _FakeHadithRepository({
    required this.local,
    this.exploreError,
  });

  final HadithLocalDataSource local;
  final AppException? exploreError;

  @override
  Future<ApiResult<HadithPageResult>> exploreHadiths({
    int page = 1,
    int limit = 15,
  }) async {
    if (exploreError != null) {
      return ApiFailure(exploreError!);
    }
    return ApiSuccess(
      HadithPageResult(
        items: [
          Hadith(
            id: page,
            arabicText: 'نص $page',
            indonesianText: 'Isi hadis halaman $page',
            grade: 'Hadis sahih',
            takhrij: 'Bukhari',
          ),
        ],
        currentPage: page,
        totalPages: 2,
        totalData: 2,
        hasNext: page < 2,
        hasPrev: page > 1,
      ),
    );
  }

  @override
  Future<ApiResult<HadithPageResult>> searchHadiths({
    required String keyword,
    int page = 1,
    int limit = 15,
  }) async {
    if (keyword == 'kosong') {
      return const ApiSuccess(
        HadithPageResult(
          items: [],
          currentPage: 1,
          totalPages: 1,
          totalData: 0,
          hasNext: false,
          hasPrev: false,
        ),
      );
    }
    return ApiSuccess(
      HadithPageResult(
        items: [
          Hadith(
            id: 99,
            arabicText: '',
            indonesianText: 'Hasil pencarian untuk $keyword',
            grade: 'Hadis sahih',
          ),
        ],
        currentPage: 1,
        totalPages: 1,
        totalData: 1,
        hasNext: false,
        hasPrev: false,
      ),
    );
  }

  @override
  Future<ApiResult<Hadith>> getHadithDetail(int id) async {
    return ApiSuccess(
      Hadith(
        id: id,
        arabicText: 'عربي $id',
        indonesianText: 'Detail hadis $id',
        grade: 'Hadis sahih',
        takhrij: 'Muslim',
        hikmah: 'Hikmah hadis $id',
        prevId: id > 1 ? id - 1 : null,
        nextId: id + 1,
      ),
    );
  }

  @override
  Future<List<HadithBookmark>> getBookmarks() => local.getBookmarks();

  @override
  Future<void> toggleBookmark(HadithBookmark bookmark) =>
      local.toggleBookmark(bookmark);
}

void main() {
  late SharedPreferences prefs;
  late HadithLocalDataSource local;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    local = HadithLocalDataSource(prefs);
  });

  group('HadithPage', () {
    testWidgets('renders explore list, paginates, searches, and bookmarks',
        (tester) async {
      int? openedId;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            hadithRepositoryProvider.overrideWithValue(
              _FakeHadithRepository(local: local),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.light(),
            home: Scaffold(
              body: HadithPage(onOpenHadith: (id) => openedId = id),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Hadis #1'), findsOneWidget);
      expect(find.text('Muat Lebih Banyak (1/2)'), findsOneWidget);

      await tester.tap(find.text('Muat Lebih Banyak (1/2)'));
      await tester.pumpAndSettle();
      expect(find.text('Hadis #2'), findsOneWidget);

      await tester.tap(find.byTooltip('Simpan Bookmark').first);
      await tester.pumpAndSettle();
      expect(find.text('Bookmark (1)'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'niat');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();
      expect(find.text('Hasil pencarian untuk niat'), findsOneWidget);

      await tester.tap(find.text('Hadis #99'));
      expect(openedId, 99);
    });

    testWidgets('renders offline view on connection error', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            hadithRepositoryProvider.overrideWithValue(
              _FakeHadithRepository(
                local: local,
                exploreError: const NetworkException(
                  message: 'Offline',
                  type: NetworkErrorType.connection,
                ),
              ),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.light(),
            home: Scaffold(body: HadithPage(onOpenHadith: (_) {})),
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
            hadithRepositoryProvider.overrideWithValue(
              _FakeHadithRepository(local: local),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.light(),
            home: MediaQuery(
              data: const MediaQueryData(
                size: Size(320, 640),
                textScaler: TextScaler.linear(1.5),
              ),
              child: Scaffold(body: HadithPage(onOpenHadith: (_) {})),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });
  });

  group('HadithDetailPage', () {
    testWidgets('renders detail, hikmah, bookmark, and prev/next navigation',
        (tester) async {
      int? navigatedId;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            hadithRepositoryProvider.overrideWithValue(
              _FakeHadithRepository(local: local),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.light(),
            home: HadithDetailPage(
              hadithId: 10,
              onNavigateHadith: (id) => navigatedId = id,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Hadis #10'), findsOneWidget);
      expect(find.text('Detail hadis 10'), findsOneWidget);
      expect(find.text('Hikmah hadis 10'), findsOneWidget);

      await tester.tap(find.byTooltip('Simpan Bookmark'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Hapus Bookmark'), findsOneWidget);

      await tester.tap(find.text('Berikutnya'));
      expect(navigatedId, 11);
    });
  });
}
