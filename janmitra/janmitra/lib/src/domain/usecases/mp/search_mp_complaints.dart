import 'package:janmitra_ai/src/domain/entities/citizen/complaint.dart';
import 'package:janmitra_ai/src/domain/repositories/mp/mp_dashboard_repository.dart';

class SearchMpComplaints {
  const SearchMpComplaints(this._repository);

  final MpDashboardRepository _repository;

  Future<List<Complaint>> call(String query) {
    return _repository.searchComplaints(query);
  }
}
