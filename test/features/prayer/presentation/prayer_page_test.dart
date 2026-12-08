import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:waqod/app/theme/app_theme.dart';
import 'package:waqod/core/errors/app_exception.dart';
import 'package:waqod/core/network/api_result.dart';
import 'package:waqod/core/services/preferences_service.dart';
import 'package:waqod/features/prayer/data/datasources/prayer_local_datasource.dart';
import 'package:waqod/features/prayer/domain/entities/prayer_models.dart';
import 'package:waqod/features/prayer/domain/repositories/prayer_notification_gateway.dart';
import 'package:waqod/features/prayer/domain/repositories/prayer_repository.dart';
import 'package:waqod/features/prayer/presentation/pages/prayer_page.dart';
import 'package:waqod/features/prayer/presentation/providers/prayer_providers.dart';
import 'package:waqod/shared/widgets/waqod_state_view.dart';

class _FakePrayerRepository implements PrayerRepository {
  _FakePrayerRepository({
    required this.local,
    this.scheduleResult,
  });

  final PrayerLocalDataSource local;
  final ApiResult<PrayerScheduleResult>? scheduleResult;

  @override
  Future<ApiResult<List<PrayerCity>>> getCities({String? keyword}) async {
    const all = [
      PrayerCity(id: 'jkt', name: 'KOTA JAKARTA'),
      PrayerCity(id: 'bdg', name: 'KOTA BANDUNG'),
    ];
    if (keyword != null && keyword.isNotEmpty) {
      return ApiSuccess(
        all
            .where((c) => c.name.toLowerCase().contains(keyword.toLowerCase()))
            .toList(),
      );
    }
    return const ApiSuccess(all);
  }

  @override
  Future<ApiResult<PrayerScheduleResult>> getTodaySchedule({
    required PrayerCity city,
    DateTime? now,
  }) async {
    return scheduleResult ??
        ApiSuccess(
          PrayerScheduleResult(
            city: city,
            provinceName: 'DKI JAKARTA',
            schedule: _sampleSchedule,
          ),
        );
  }

  @override
  Future<PrayerCity> getSelectedCity() => local.getSelectedCity();

  @override
  Future<void> saveSelectedCity(PrayerCity city) => local.saveSelectedCity(city);

  @override
  Future<PrayerNotificationSettings> getNotificationSettings() =>
      local.getNotificationSettings();

  @override
  Future<void> saveNotificationSettings(PrayerNotificationSettings settings) =>
      local.saveNotificationSettings(settings);
}

class _FakeNotificationGateway implements PrayerNotificationGateway {
  bool permissionGranted = true;
  bool scheduledCalled = false;
  bool cancelledCalled = false;

  @override
  Future<bool> requestPermission() async => permissionGranted;

  @override
  Future<void> scheduleDailyPrayers({
    required DailyPrayerSchedule schedule,
    required PrayerCity city,
    required PrayerNotificationSettings settings,
    DateTime? now,
  }) async {
    scheduledCalled = true;
  }

  @override
  Future<void> cancelAll() async {
    cancelledCalled = true;
  }
}

const _sampleSchedule = DailyPrayerSchedule(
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
);

void main() {
  late SharedPreferences prefs;
  late PrayerLocalDataSource local;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    local = PrayerLocalDataSource(prefs);
  });

  group('PrayerPage', () {
    testWidgets('renders schedule, allows city change and notification setup',
        (tester) async {
      final notifGateway = _FakeNotificationGateway();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            prayerNotificationGatewayProvider.overrideWithValue(notifGateway),
            prayerRepositoryProvider.overrideWithValue(
              _FakePrayerRepository(local: local),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.light(),
            home: const Scaffold(body: PrayerPage()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('KOTA JAKARTA'), findsOneWidget);
      expect(find.text('Jadwal Hari Ini'), findsOneWidget);
      expect(find.text('04:08'), findsOneWidget);

      // Open city picker and switch to KOTA BANDUNG
      await tester.tap(find.text('Ganti Lokasi'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('KOTA BANDUNG'));
      await tester.pumpAndSettle();
      expect(find.text('KOTA BANDUNG'), findsOneWidget);

      // Open notification sheet, enable, and apply
      await tester.tap(find.text('Pengaturan Notifikasi'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Aktifkan Pengingat Salat'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Simpan & Terapkan'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Simpan & Terapkan'));
      await tester.pumpAndSettle();

      expect(notifGateway.scheduledCalled, isTrue);
    });

    testWidgets('renders cached banner when schedule is from offline cache',
        (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            prayerRepositoryProvider.overrideWithValue(
              _FakePrayerRepository(
                local: local,
                scheduleResult: const ApiSuccess(
                  PrayerScheduleResult(
                    city: PrayerCity(id: 'jkt', name: 'KOTA JAKARTA'),
                    provinceName: 'DKI JAKARTA',
                    schedule: _sampleSchedule,
                    isFromCache: true,
                  ),
                ),
              ),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.light(),
            home: const Scaffold(body: PrayerPage()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.textContaining('Menampilkan jadwal tersimpan (offline)'),
        findsOneWidget,
      );
    });

    testWidgets('renders offline view when connection fails without cache',
        (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            prayerRepositoryProvider.overrideWithValue(
              _FakePrayerRepository(
                local: local,
                scheduleResult: const ApiFailure(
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
            home: const Scaffold(body: PrayerPage()),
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
            prayerRepositoryProvider.overrideWithValue(
              _FakePrayerRepository(local: local),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.light(),
            home: const MediaQuery(
              data: MediaQueryData(
                size: Size(320, 640),
                textScaler: TextScaler.linear(1.5),
              ),
              child: Scaffold(body: PrayerPage()),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });
  });
}
