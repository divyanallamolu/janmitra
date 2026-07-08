import 'package:janmitra_ai/src/domain/entities/citizen/complaint.dart';
import 'package:janmitra_ai/src/domain/entities/mp/ai_report.dart';
import 'package:janmitra_ai/src/domain/entities/mp/complaint_analytics.dart';
import 'package:janmitra_ai/src/domain/entities/mp/mp_dashboard_stats.dart';

abstract class MpDashboardRepository {
  Future<MpDashboardStats> getDashboardStats();
  Future<ComplaintAnalytics> getComplaintAnalytics();
  Stream<List<Complaint>> watchAllComplaints();
  Future<List<Complaint>> searchComplaints(String query);
  Future<AiReport> generateAiReport(ReportType type);
}
