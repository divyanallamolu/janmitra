import 'package:janmitra_ai/src/domain/entities/citizen/citizen_dashboard_stats.dart';
import 'package:janmitra_ai/src/domain/repositories/citizen/complaint_repository.dart';

class GetCitizenDashboard {
  const GetCitizenDashboard(this._repository);

  final ComplaintRepository _repository;

  Future<CitizenDashboardStats> call() => _repository.getDashboardStats();
}
