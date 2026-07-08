import 'package:janmitra_ai/src/domain/entities/mp/mp_dashboard_stats.dart';
import 'package:janmitra_ai/src/domain/repositories/mp/mp_dashboard_repository.dart';

class GetMpDashboardStats {
  const GetMpDashboardStats(this._repository);

  final MpDashboardRepository _repository;

  Future<MpDashboardStats> call() {
    return _repository.getDashboardStats();
  }
}
