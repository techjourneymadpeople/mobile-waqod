import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:waqod/core/network/api_result.dart';
import 'package:waqod/core/network/dio_client.dart';
import 'package:waqod/core/services/preferences_service.dart';
import 'package:waqod/features/home/presentation/providers/home_dashboard_provider.dart';
import 'package:waqod/features/prayer/data/datasources/prayer_local_datasource.dart';
import 'package:waqod/features/prayer/data/datasources/prayer_remote_datasource.dart';
import 'package:waqod/features/prayer/data/repositories/prayer_repository_impl.dart';
import 'package:waqod/features/prayer/data/services/local_prayer_notification_gateway.dart';
import 'package:waqod/features/prayer/domain/entities/prayer_models.dart';
import 'package:waqod/features/prayer/domain/repositories/prayer_notification_gateway.dart';
import 'package:waqod/features/prayer/domain/repositories/prayer_repository.dart';

final prayerRemoteDataSourceProvider = Provider<PrayerRemoteDataSource>((ref) {
  return PrayerRemoteDataSource(ref.watch(dioClientProvider));
});

final prayerLocalDataSourceProvider = Provider<PrayerLocalDataSource>((ref) {
  return PrayerLocalDataSource(ref.watch(sharedPreferencesProvider));
});

final prayerRepositoryProvider = Provider<PrayerRepository>((ref) {
  return PrayerRepositoryImpl(
    ref.watch(prayerRemoteDataSourceProvider),
    ref.watch(prayerLocalDataSourceProvider),
  );
});

final prayerNotificationGatewayProvider =
    Provider<PrayerNotificationGateway>((ref) {
  return LocalPrayerNotificationGateway();
});

class SelectedPrayerCityNotifier extends AsyncNotifier<PrayerCity> {
  @override
  Future<PrayerCity> build() {
    return ref.read(prayerRepositoryProvider).getSelectedCity();
  }

  Future<void> selectCity(PrayerCity city) async {
    await ref.read(prayerRepositoryProvider).saveSelectedCity(city);
    state = AsyncData<PrayerCity>(city);
    ref.invalidate(homeDashboardProvider);
  }
}

final selectedPrayerCityProvider =
    AsyncNotifierProvider<SelectedPrayerCityNotifier, PrayerCity>(
  SelectedPrayerCityNotifier.new,
);

class PrayerScheduleNotifier extends AsyncNotifier<PrayerScheduleResult> {
  @override
  Future<PrayerScheduleResult> build() async {
    final city = await ref.watch(selectedPrayerCityProvider.future);
    return _load(city);
  }

  Future<PrayerScheduleResult> _load(PrayerCity city) async {
    final result = await ref.read(prayerRepositoryProvider).getTodaySchedule(
          city: city,
        );
    return switch (result) {
      ApiSuccess(:final data) => data,
      ApiFailure(:final exception) => throw exception,
    };
  }

  Future<void> refresh() async {
    final city = await ref.read(selectedPrayerCityProvider.future);
    state = const AsyncLoading<PrayerScheduleResult>();
    state = await AsyncValue.guard(() => _load(city));
  }
}

final prayerScheduleProvider =
    AsyncNotifierProvider<PrayerScheduleNotifier, PrayerScheduleResult>(
  PrayerScheduleNotifier.new,
);

class PrayerCitySearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void setQuery(String value) => state = value;
}

final prayerCitySearchQueryProvider =
    NotifierProvider<PrayerCitySearchQueryNotifier, String>(
  PrayerCitySearchQueryNotifier.new,
);

final prayerCityListProvider = FutureProvider<List<PrayerCity>>((ref) async {
  final query = ref.watch(prayerCitySearchQueryProvider);
  final result = await ref.watch(prayerRepositoryProvider).getCities(
        keyword: query,
      );
  return switch (result) {
    ApiSuccess(:final data) => data,
    ApiFailure(:final exception) => throw exception,
  };
});

class PrayerNotificationSettingsNotifier
    extends AsyncNotifier<PrayerNotificationSettings> {
  @override
  Future<PrayerNotificationSettings> build() {
    return ref.read(prayerRepositoryProvider).getNotificationSettings();
  }

  Future<void> setGlobalEnabled(bool enabled) async {
    final current =
        state.valueOrNull ?? const PrayerNotificationSettings();
    final updated = current.copyWith(enabled: enabled);
    state = AsyncData<PrayerNotificationSettings>(updated);
    await ref.read(prayerRepositoryProvider).saveNotificationSettings(updated);
    if (!enabled) {
      await ref.read(prayerNotificationGatewayProvider).cancelAll();
    }
  }

  Future<void> setPrayerEnabled(PrayerName prayer, bool enabled) async {
    final current =
        state.valueOrNull ?? const PrayerNotificationSettings();
    final nextMap = Map<PrayerName, bool>.from(current.perPrayerEnabled)
      ..[prayer] = enabled;
    final updated = current.copyWith(perPrayerEnabled: nextMap);
    state = AsyncData<PrayerNotificationSettings>(updated);
    await ref.read(prayerRepositoryProvider).saveNotificationSettings(updated);
  }

  Future<void> setAzanAudioMode(AzanAudioMode mode) async {
    final current =
        state.valueOrNull ?? const PrayerNotificationSettings();
    final updated = current.copyWith(azanAudioMode: mode);
    state = AsyncData<PrayerNotificationSettings>(updated);
    await ref.read(prayerRepositoryProvider).saveNotificationSettings(updated);
  }

  /// Explicitly requests permission and schedules today's enabled notifications.
  Future<bool> applyScheduleNotifications({
    required DailyPrayerSchedule schedule,
    required PrayerCity city,
  }) async {
    final settings =
        state.valueOrNull ?? const PrayerNotificationSettings();
    final gateway = ref.read(prayerNotificationGatewayProvider);

    if (!settings.enabled) {
      await gateway.cancelAll();
      return true;
    }

    final granted = await gateway.requestPermission();
    if (!granted) return false;

    await gateway.scheduleDailyPrayers(
      schedule: schedule,
      city: city,
      settings: settings,
    );
    return true;
  }
}

final prayerNotificationSettingsProvider = AsyncNotifierProvider<
    PrayerNotificationSettingsNotifier, PrayerNotificationSettings>(
  PrayerNotificationSettingsNotifier.new,
);
