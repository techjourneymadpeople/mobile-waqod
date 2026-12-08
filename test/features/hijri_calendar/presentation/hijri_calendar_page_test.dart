import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:waqod/app/theme/app_theme.dart';
import 'package:waqod/core/errors/app_exception.dart';
import 'package:waqod/core/network/api_result.dart';
import 'package:waqod/features/hijri_calendar/domain/entities/calendar_date_info.dart';
import 'package:waqod/features/hijri_calendar/domain/repositories/calendar_repository.dart';
import 'package:waqod/features/hijri_calendar/presentation/pages/hijri_calendar_page.dart';
import 'package:waqod/features/hijri_calendar/presentation/providers/calendar_providers.dart';
import 'package:waqod/shared/widgets/waqod_state_view.dart';

class _FakeCalendarRepository implements CalendarRepository {
  _FakeCalendarRepository({this.error});

  final AppException? error;

  @override
  Future<ApiResult<CalendarDateInfo>> getToday() =>
      gregorianToHijri(DateTime(2026, 12, 8));

  @override
  Future<ApiResult<CalendarDateInfo>> gregorianToHijri(DateTime date) async {
    if (error != null) return ApiFailure(error!);
    return ApiSuccess(
      CalendarDateInfo(
        gregorianDate: date,
        gregorianFormatted: '${date.day}/${date.month}/${date.year}',
        hijriFormatted: '${date.day} Jumadilakhir 1448 H',
        hijriDay: 22,
        hijriMonth: 6,
        hijriMonthName: 'Jumadilakhir',
        hijriYear: 1448,
        method: 'standar',
      ),
    );
  }

  @override
  Future<ApiResult<CalendarDateInfo>> hijriToGregorian({
    required int year,
    required int month,
    required int day,
  }) async {
    if (error != null) return ApiFailure(error!);
    return ApiSuccess(
      CalendarDateInfo(
        gregorianDate: DateTime(2026, 12, 8),
        gregorianFormatted: 'Selasa, 8 Desember 2026',
        hijriFormatted: '$day/$month/$year H',
        hijriDay: day,
        hijriMonth: month,
        hijriMonthName: 'Jumadilakhir',
        hijriYear: year,
        method: 'standar',
      ),
    );
  }
}

void main() {
  group('HijriCalendarPage', () {
    testWidgets('renders grid, navigates months, and converts dates',
        (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            calendarRepositoryProvider.overrideWithValue(
              _FakeCalendarRepository(),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.light(),
            home: const Scaffold(body: HijriCalendarPage()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Jumadilakhir 1448 H'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Tanggal Terpilih'), 200);
      expect(find.text('Tanggal Terpilih'), findsOneWidget);

      await tester.scrollUntilVisible(find.byTooltip('Bulan Berikutnya'), -200);
      await tester.tap(find.byTooltip('Bulan Berikutnya'));
      await tester.pumpAndSettle();
      expect(find.text('Jumadilakhir 1448 H'), findsOneWidget);

      await tester.tap(find.text('Konversi Tanggal'));
      await tester.pumpAndSettle();
      expect(find.text('Masehi → Hijriah'), findsOneWidget);

      await tester.tap(find.text('Hijriah → Masehi'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Konversi ke Masehi'));
      await tester.pumpAndSettle();

      expect(find.text('Selasa, 8 Desember 2026'), findsOneWidget);
    });

    testWidgets('renders offline view on connection error', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            calendarRepositoryProvider.overrideWithValue(
              _FakeCalendarRepository(
                error: const NetworkException(
                  message: 'Offline',
                  type: NetworkErrorType.connection,
                ),
              ),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.light(),
            home: const Scaffold(body: HijriCalendarPage()),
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
            calendarRepositoryProvider.overrideWithValue(
              _FakeCalendarRepository(),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.light(),
            home: const MediaQuery(
              data: MediaQueryData(
                size: Size(320, 640),
                textScaler: TextScaler.linear(1.5),
              ),
              child: Scaffold(body: HijriCalendarPage()),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });
  });
}
