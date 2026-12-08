import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:waqod/core/network/api_constants.dart';
import 'package:waqod/core/network/api_result.dart';
import 'package:waqod/core/network/dio_client.dart';
import 'package:waqod/features/home/data/datasources/home_remote_datasource.dart';
import 'package:waqod/features/home/data/repositories/home_repository_impl.dart';
import 'package:waqod/features/home/domain/entities/home_dashboard.dart';
import 'package:waqod/features/home/domain/repositories/home_repository.dart';
import 'package:waqod/features/home/domain/usecases/get_home_dashboard_usecase.dart';
import 'package:waqod/features/prayer/presentation/providers/prayer_providers.dart';
import 'package:waqod/features/quran/presentation/providers/quran_providers.dart';

final homeRemoteDataSourceProvider = Provider<HomeRemoteDataSource>((ref) {
  return HomeRemoteDataSource(ref.watch(dioClientProvider));
});

final homeRepositoryProvider = Provider<HomeRepository>((ref) {
  return HomeRepositoryImpl(
    ref.watch(homeRemoteDataSourceProvider),
    loadCityId: () async {
      final city = await ref.read(prayerRepositoryProvider).getSelectedCity();
      return city.id;
    },
    loadContinueReading: () async {
      final last =
          await ref.read(quranRepositoryProvider).getLastReadingPosition();
      if (last == null) return null;
      return ContinueReadingSummary(
        surahNumber: last.surahNumber,
        surahName: last.surahName,
        ayahNumber: last.ayahNumber,
      );
    },
  );
});

final getHomeDashboardUseCaseProvider = Provider<GetHomeDashboardUseCase>((ref) {
  return GetHomeDashboardUseCase(ref.watch(homeRepositoryProvider));
});

/// State notifier for the Home Dashboard.
class HomeDashboardNotifier extends AsyncNotifier<HomeDashboard> {
  @override
  Future<HomeDashboard> build() => _load();

  Future<HomeDashboard> _load() async {
    final useCase = ref.read(getHomeDashboardUseCaseProvider);
    final result = await useCase(cityId: ApiConstants.defaultCityId);
    return switch (result) {
      ApiSuccess(:final data) => data,
      ApiFailure(:final exception) => throw exception,
    };
  }

  Future<void> refresh() async {
    state = const AsyncLoading<HomeDashboard>();
    state = await AsyncValue.guard(_load);
  }
}

final homeDashboardProvider =
    AsyncNotifierProvider<HomeDashboardNotifier, HomeDashboard>(
  HomeDashboardNotifier.new,
);
