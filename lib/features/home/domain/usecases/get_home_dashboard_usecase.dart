import 'package:waqod/core/network/api_result.dart';
import 'package:waqod/features/home/domain/entities/home_dashboard.dart';
import 'package:waqod/features/home/domain/repositories/home_repository.dart';

/// Use case for loading the Home Dashboard summary.
class GetHomeDashboardUseCase {
  const GetHomeDashboardUseCase(this._repository);

  final HomeRepository _repository;

  Future<ApiResult<HomeDashboard>> call({
    required String cityId,
    DateTime? now,
  }) {
    return _repository.fetchDashboard(cityId: cityId, now: now);
  }
}
