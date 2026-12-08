import 'package:waqod/core/errors/app_exception.dart';
import 'package:waqod/core/network/api_result.dart';
import 'package:waqod/features/home/data/datasources/home_remote_datasource.dart';
import 'package:waqod/features/home/domain/entities/home_dashboard.dart';
import 'package:waqod/features/home/domain/repositories/home_repository.dart';

/// Repository implementation aggregating Home Dashboard data from MyQuran API v3.
class HomeRepositoryImpl implements HomeRepository {
  const HomeRepositoryImpl(
    this._remoteDataSource, {
    this.loadContinueReading,
    this.loadCityId,
  });

  final HomeRemoteDataSource _remoteDataSource;
  final Future<ContinueReadingSummary?> Function()? loadContinueReading;
  final Future<String> Function()? loadCityId;

  @override
  Future<ApiResult<HomeDashboard>> fetchDashboard({
    required String cityId,
    DateTime? now,
  }) async {
    final effectiveCityId = await loadCityId?.call() ?? cityId;
    final hijriFuture = _remoteDataSource.fetchHijriToday();
    final prayerFuture = _remoteDataSource.fetchPrayerSummaryToday(
      cityId: effectiveCityId,
      now: now,
    );
    final ayahFuture = _remoteDataSource.fetchDailyAyah();
    final hadithFuture = _remoteDataSource.fetchDailyHadith();

    final hijriResult = await hijriFuture;
    final prayerResult = await prayerFuture;
    final ayahResult = await ayahFuture;
    final hadithResult = await hadithFuture;
    final continueReading = await loadContinueReading?.call();

    final hijriDate = switch (hijriResult) {
      ApiSuccess(:final data) => data,
      ApiFailure() => null,
    };
    final prayerSummary = switch (prayerResult) {
      ApiSuccess(:final data) => data,
      ApiFailure() => null,
    };
    final dailyAyah = switch (ayahResult) {
      ApiSuccess(:final data) => data,
      ApiFailure() => null,
    };
    final dailyHadith = switch (hadithResult) {
      ApiSuccess(:final data) => data,
      ApiFailure() => null,
    };

    final dashboard = HomeDashboard(
      hijriDate: hijriDate,
      prayerSummary: prayerSummary,
      dailyAyah: dailyAyah,
      dailyHadith: dailyHadith,
      continueReading: continueReading,
    );

    if (dashboard.isEmpty) {
      final firstFailure = <AppException>[
        if (prayerResult case ApiFailure(:final exception)) exception,
        if (hijriResult case ApiFailure(:final exception)) exception,
        if (ayahResult case ApiFailure(:final exception)) exception,
        if (hadithResult case ApiFailure(:final exception)) exception,
      ].firstOrNull;

      return ApiFailure<HomeDashboard>(
        firstFailure ??
            const NetworkException(
              message: 'Gagal memuat data beranda.',
              type: NetworkErrorType.unknown,
            ),
      );
    }

    return ApiSuccess<HomeDashboard>(dashboard);
  }
}
