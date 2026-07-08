import 'package:janmitra_ai/src/domain/entities/citizen/citizen_dashboard_stats.dart';
import 'package:janmitra_ai/src/domain/entities/citizen/complaint.dart';

abstract class ComplaintRepository {
  Future<void> submitComplaint(Complaint complaint);
  Stream<List<Complaint>> watchComplaints();
  Future<CitizenDashboardStats> getDashboardStats();
}
