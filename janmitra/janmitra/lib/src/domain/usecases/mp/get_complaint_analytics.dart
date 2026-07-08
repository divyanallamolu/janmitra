import 'package:janmitra_ai/src/domain/entities/mp/complaint_analytics.dart';
import 'package:janmitra_ai/src/domain/repositories/mp/mp_dashboard_repository.dart';

class GetComplaintAnalytics {
  const GetComplaintAnalytics(this._repository);

  final MpDashboardRepository _repository;

  Future<ComplaintAnalytics> call() {
    return _repository.getComplaintAnalytics();
  }
}
