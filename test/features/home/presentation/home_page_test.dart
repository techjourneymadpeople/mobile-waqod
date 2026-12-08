import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:waqod/app/theme/app_theme.dart';
import 'package:waqod/core/errors/app_exception.dart';
import 'package:waqod/core/network/api_result.dart';
import 'package:waqod/features/home/domain/entities/home_dashboard.dart';
import 'package:waqod/features/home/domain/repositories/home_repository.dart';
import 'package:waqod/features/home/presentation/pages/home_page.dart';
import 'package:waqod/features/home/presentation/providers/home_dashboard_provider.dart';
import 'package:waqod/shared/widgets/waqod_state_view.dart';

class _FakeHomeRepository implements HomeRepository {
  _FakeHomeRepository(this.handler);

  final Future<ApiResult<HomeDashboard>> Function() handler;

  @override
  Future<ApiResult<HomeDashboard>> fetchDashboard({
    required String cityId,
    DateTime? now,
  }) =>
      handler();
}

const _sampleDashboard = HomeDashboard(
  hijriDate: HijriDateSummary(
    hijriFormatted: 'Selasa, 29 Jumadilakhir 1448 H',
    gregorianFormatted: 'Selasa, 8 Desember 2026',
    day: 29,
    monthName: 'Jumadilakhir',
    year: 1448,
  ),
  prayerSummary: PrayerSummary(
    cityName: 'KOTA JAKARTA',
    provinceName: 'DKI JAKARTA',
    dateLabel: 'Selasa, 08/12/2026',
    prayers: [
      PrayerTimeEntry(name: 'Subuh', time: '04:08'),
      PrayerTimeEntry(name: 'Dzuhur', time: '11:48'),
      PrayerTimeEntry(name: 'Ashar', time: '15:14'),
      PrayerTimeEntry(name: 'Maghrib', time: '18:02'),
      PrayerTimeEntry(name: 'Isya', time: '19:17'),
    ],
    nextPrayerName: 'Dzuhur',
    nextPrayerTime: '11:48',
    timeRemaining: Duration(hours: 1, minutes: 30),
  ),
  dailyAyah: DailyAyah(
    surahNumber: 89,
    ayahNumber: 30,
    surahName: 'Al-Fajr',
    arabicText: 'وَادْخُلِيْ جَنَّتِيْ',
    translation: 'dan masuklah ke dalam surga-Ku.',
  ),
  dailyHadith: DailyHadith(
    id: 1,
    arabicText: 'نص الحديث',
    indonesianText: 'Sesungguhnya amal itu tergantung niatnya.',
    grade: 'Hadis sahih',
    takhrij: "Muttafaq 'alaih",
  ),
);

void main() {
  Widget buildSubject(HomeRepository repository, {ValueChanged<String>? onNav}) {
    return ProviderScope(
      overrides: [
        homeRepositoryProvider.overrideWithValue(repository),
      ],
      child: MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: HomePage(
            onNavigateToRoute: onNav ?? (_) {},
          ),
        ),
      ),
    );
  }

  group('HomePage', () {
    testWidgets('renders loading state while fetching dashboard', (tester) async {
      final completer = Completer<ApiResult<HomeDashboard>>();
      await tester.pumpWidget(
        buildSubject(_FakeHomeRepository(() => completer.future)),
      );

      expect(find.byType(WaqodLoadingView), findsOneWidget);
      expect(find.text('Memuat beranda...'), findsOneWidget);
    });

    testWidgets('renders dashboard sections when data loads', (tester) async {
      String? navigatedTo;
      await tester.pumpWidget(
        buildSubject(
          _FakeHomeRepository(() async => const ApiSuccess(_sampleDashboard)),
          onNav: (route) => navigatedTo = route,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Selasa, 29 Jumadilakhir 1448 H'), findsOneWidget);
      expect(find.text('KOTA JAKARTA'), findsOneWidget);
      expect(find.text('Dzuhur • 11:48'), findsOneWidget);
      expect(find.text('Lanjutkan Membaca'), findsOneWidget);
      expect(find.text('Ayat Pilihan'), findsOneWidget);

      await tester.scrollUntilVisible(find.text('Hadis Pilihan'), 200);
      expect(find.text('Hadis Pilihan'), findsOneWidget);

      await tester.scrollUntilVisible(find.text("Buka Qur'an"), -200);
      await tester.tap(find.text("Buka Qur'an"));
      expect(navigatedTo, '/quran');
    });

    testWidgets('renders offline view on connection error and retries',
        (tester) async {
      var attempts = 0;
      final repo = _FakeHomeRepository(() async {
        attempts++;
        if (attempts == 1) {
          return const ApiFailure<HomeDashboard>(
            NetworkException(
              message: 'No internet connection.',
              type: NetworkErrorType.connection,
            ),
          );
        }
        return const ApiSuccess<HomeDashboard>(_sampleDashboard);
      });

      await tester.pumpWidget(buildSubject(repo));
      await tester.pumpAndSettle();

      expect(find.byType(WaqodOfflineView), findsOneWidget);

      await tester.tap(find.text('Coba Muat Ulang'));
      await tester.pumpAndSettle();

      expect(attempts, 2);
      expect(find.text('KOTA JAKARTA'), findsOneWidget);
    });

    testWidgets('renders error view on server failure', (tester) async {
      final repo = _FakeHomeRepository(
        () async => const ApiFailure<HomeDashboard>(
          NetworkException(
            message: 'Server sedang bermasalah.',
            type: NetworkErrorType.serverError,
            statusCode: 500,
          ),
        ),
      );

      await tester.pumpWidget(buildSubject(repo));
      await tester.pumpAndSettle();

      expect(find.byType(WaqodErrorView), findsOneWidget);
      expect(find.text('Server sedang bermasalah.'), findsOneWidget);
    });

    testWidgets('renders empty view when dashboard is empty', (tester) async {
      final repo = _FakeHomeRepository(
        () async => const ApiSuccess<HomeDashboard>(HomeDashboard()),
      );

      await tester.pumpWidget(buildSubject(repo));
      await tester.pumpAndSettle();

      expect(find.byType(WaqodEmptyView), findsOneWidget);
      expect(find.text('Data Beranda Kosong'), findsOneWidget);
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
            homeRepositoryProvider.overrideWithValue(
              _FakeHomeRepository(
                () async => const ApiSuccess<HomeDashboard>(_sampleDashboard),
              ),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.light(),
            home: MediaQuery(
              data: const MediaQueryData(
                size: Size(320, 640),
                textScaler: TextScaler.linear(1.5),
              ),
              child: Scaffold(
                body: HomePage(onNavigateToRoute: (_) {}),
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
