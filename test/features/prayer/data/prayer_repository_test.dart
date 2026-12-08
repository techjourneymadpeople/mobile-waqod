import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:waqod/core/errors/app_exception.dart';
import 'package:waqod/core/network/api_result.dart';
import 'package:waqod/features/prayer/data/datasources/prayer_local_datasource.dart';
import 'package:waqod/features/prayer/data/datasources/prayer_remote_datasource.dart';
import 'package:waqod/features/prayer/data/models/prayer_api_models.dart';
import 'package:waqod/features/prayer/data/repositories/prayer_repository_impl.dart';
import 'package:waqod/features/prayer/domain/entities/prayer_models.dart';

class _MockPrayerRemoteDataSource extends Mock
    implements PrayerRemoteDataSource {}

void main() {
  group('Prayer API Models & Domain', () {
    test('PrayerCitiesResponseModel parses city list', () {
      final model = PrayerCitiesResponseModel.fromJson({
        'status': true,
        'data': [
          {'id': '1', 'lokasi': 'KOTA JAKARTA'},
          {'id': '2', 'lokasi': 'KOTA BANDUNG'},
        ],
      });

      expect(model.cities, hasLength(2));
      expect(model.cities[0].name, 'KOTA JAKARTA');
      expect(model.cities[1].id, '2');
    });

    test('DailyPrayerSchedule computes next prayer and rolls over after Isya',
        () {
      const schedule = DailyPrayerSchedule(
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

      final midday = schedule.nextPrayerFrom(DateTime(2026, 12, 8, 13, 14));
      expect(midday.prayer, PrayerName.ashar);
      expect(midday.time, '15:14');
      expect(midday.remaining, const Duration(hours: 2));

      final night = schedule.nextPrayerFrom(DateTime(2026, 12, 8, 22, 8));
      expect(night.prayer, PrayerName.subuh);
      expect(night.remaining, const Duration(hours: 6));
    });
  });

  group('PrayerRepositoryImpl Caching & Persistence', () {
    late PrayerLocalDataSource local;
    late _MockPrayerRemoteDataSource remote;
    late PrayerRepositoryImpl repository;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      local = PrayerLocalDataSource(prefs);
      remote = _MockPrayerRemoteDataSource();
      repository = PrayerRepositoryImpl(remote, local);
    });

    test('caches monthly schedule and falls back to cache when offline',
        () async {
      const city = PrayerCity(id: 'jkt', name: 'KOTA JAKARTA');
      final now = DateTime(2026, 12, 8, 10, 0);
      const daySchedule = DailyPrayerSchedule(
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

      when(
        () => remote.fetchMonthlySchedule(cityId: 'jkt', period: '2026-12'),
      ).thenAnswer(
        (_) async => const ApiSuccess(
          PrayerMonthScheduleResponseModel(
            cityName: 'KOTA JAKARTA',
            provinceName: 'DKI JAKARTA',
            schedulesByDate: {'2026-12-08': daySchedule},
          ),
        ),
      );

      final onlineResult =
          await repository.getTodaySchedule(city: city, now: now);
      expect(onlineResult, isA<ApiSuccess<PrayerScheduleResult>>());
      expect(
        (onlineResult as ApiSuccess<PrayerScheduleResult>).data.isFromCache,
        isFalse,
      );

      when(
        () => remote.fetchMonthlySchedule(cityId: 'jkt', period: '2026-12'),
      ).thenAnswer(
        (_) async => const ApiFailure(
          NetworkException(
            message: 'Offline',
            type: NetworkErrorType.connection,
          ),
        ),
      );

      final cachedResult =
          await repository.getTodaySchedule(city: city, now: now);
      expect(cachedResult, isA<ApiSuccess<PrayerScheduleResult>>());
      final cachedData =
          (cachedResult as ApiSuccess<PrayerScheduleResult>).data;
      expect(cachedData.isFromCache, isTrue);
      expect(cachedData.schedule.subuh, '04:08');
    });

    test('persists selected city and notification settings', () async {
      const bandung = PrayerCity(id: 'bdg', name: 'KOTA BANDUNG');
      await repository.saveSelectedCity(bandung);
      expect(await repository.getSelectedCity(), bandung);

      const settings = PrayerNotificationSettings(
        enabled: true,
        azanAudioMode: AzanAudioMode.silent,
      );
      await repository.saveNotificationSettings(settings);
      final loaded = await repository.getNotificationSettings();
      expect(loaded.enabled, isTrue);
      expect(loaded.azanAudioMode, AzanAudioMode.silent);
    });
  });
}
