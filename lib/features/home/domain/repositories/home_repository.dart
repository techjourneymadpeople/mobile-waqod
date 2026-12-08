import 'package:waqod/core/network/api_result.dart';
import 'package:waqod/features/home/domain/entities/home_dashboard.dart';

/// Repository contract for fetching Home Dashboard data.
abstract interface class HomeRepository {
  Future<ApiResult<HomeDashboard>> fetchDashboard({
    required String cityId,
    DateTime? now,
  });
}
