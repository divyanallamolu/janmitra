
import 'package:janmitra_ai/src/data/datasources/remote/firestore_mp_datasource.dart';
import 'package:janmitra_ai/src/data/models/citizen/complaint_model.dart';
import 'package:janmitra_ai/src/domain/entities/citizen/complaint.dart';
import 'package:janmitra_ai/src/domain/entities/citizen/complaint_status.dart';
import 'package:janmitra_ai/src/domain/entities/mp/ai_report.dart';
import 'package:janmitra_ai/src/domain/entities/mp/complaint_analytics.dart';
import 'package:janmitra_ai/src/domain/entities/mp/mp_dashboard_stats.dart';
import 'package:janmitra_ai/src/domain/repositories/mp/mp_dashboard_repository.dart';

class MpDashboardRepositoryImpl implements MpDashboardRepository {
  MpDashboardRepositoryImpl(this._dataSource);

  final FirestoreMpDataSource _dataSource;

  @override
  Future<MpDashboardStats> getDashboardStats() async {
    final snapshot = await _dataSource.getAllComplaints();
    final complaints = snapshot.docs
        .map((doc) => ComplaintModel.fromJson(doc.data()))
        .toList();

    int active = 0;
    int resolved = 0;
    int recommendationsCount = 0;
    double totalPriority = 0.0;
    int critical = 0;

    for (final complaint in complaints) {
      if (complaint.status == ComplaintStatus.resolved) {
        resolved++;
      } else {
        active++;
      }
      
      final intelligence = complaint.intelligence;
      if (intelligence != null) {
        if (intelligence.recommendation.isNotEmpty) {
          recommendationsCount++;
        }
        totalPriority += intelligence.priorityScore;
        if (intelligence.priorityScore >= 80) {
          critical++;
        }
      }
    }

    final double avgPriority = complaints.isNotEmpty
        ? totalPriority / complaints.length
        : 0.0;

    return MpDashboardStats(
      totalComplaints: complaints.length,
      activeComplaints: active,
      resolvedComplaints: resolved,
      aiRecommendationsCount: recommendationsCount,
      averagePriorityScore: avgPriority,
      criticalIssuesCount: critical,
    );
  }

  @override
  Future<ComplaintAnalytics> getComplaintAnalytics() async {
    final snapshot = await _dataSource.getAllComplaints();
    final complaints = snapshot.docs
        .map((doc) => ComplaintModel.fromJson(doc.data()))
        .toList();

    final Map<String, int> categoryDist = {};
    final Map<String, int> severityDist = {};
    final Map<String, int> monthlyTrends = {};
    final Map<String, int> villageDist = {};
    int resolved = 0;

    for (final complaint in complaints) {
      if (complaint.status == ComplaintStatus.resolved) {
        resolved++;
      }

      final intelligence = complaint.intelligence;
      if (intelligence != null) {
        categoryDist[intelligence.category] = (categoryDist[intelligence.category] ?? 0) + 1;
        severityDist[intelligence.severity] = (severityDist[intelligence.severity] ?? 0) + 1;
      }

      final dateKey = '${complaint.createdAt.year}-${complaint.createdAt.month.toString().padLeft(2, '0')}';
      monthlyTrends[dateKey] = (monthlyTrends[dateKey] ?? 0) + 1;

      // Extract village from location address placeholder
      final village = complaint.location.address.split(',').first.trim();
      if (village.isNotEmpty) {
        villageDist[village] = (villageDist[village] ?? 0) + 1;
      }
    }

    final double progress = complaints.isNotEmpty
        ? (resolved / complaints.length) * 100
        : 0.0;

    return ComplaintAnalytics(
      categoryDistribution: categoryDist,
      severityDistribution: severityDist,
      monthlyTrends: monthlyTrends,
      villageDistribution: villageDist,
      resolutionProgress: progress,
    );
  }

  @override
  Stream<List<Complaint>> watchAllComplaints() {
    return _dataSource.watchAllComplaints().map((snapshot) {
      return snapshot.docs
          .map((doc) => ComplaintModel.fromJson(doc.data()))
          .toList();
    });
  }

  @override
  Future<List<Complaint>> searchComplaints(String query) async {
    // Basic local text search for now since Firestore doesn't support full-text search easily
    final snapshot = await _dataSource.getAllComplaints();
    final complaints = snapshot.docs
        .map((doc) => ComplaintModel.fromJson(doc.data()))
        .toList();
    
    final lowerQuery = query.toLowerCase();
    return complaints.where((c) {
      final intel = c.intelligence;
      return c.description.toLowerCase().contains(lowerQuery) ||
             (intel != null && intel.category.toLowerCase().contains(lowerQuery)) ||
             (intel != null && intel.summaryShort.toLowerCase().contains(lowerQuery));
    }).toList();
  }

  @override
  Future<AiReport> generateAiReport(ReportType type) async {
    // Generate an AI report on the fly based on current complaints.
    final stats = await getDashboardStats();
    final analytics = await getComplaintAnalytics();
    
    final topCategories = analytics.categoryDistribution.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final topIssues = topCategories.take(3).map((e) => e.key).toList();

    return AiReport(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      type: type,
      generatedAt: DateTime.now(),
      summary: 'Overall priority score is ${stats.averagePriorityScore.toStringAsFixed(1)}. There are ${stats.criticalIssuesCount} critical issues requiring immediate attention.',
      topIssues: topIssues,
      trendAnalysis: 'Complaints show a steady trend. Main concerns are concentrated in the top categories.',
      recommendations: [
        'Deploy rapid response team for critical issues.',
        'Review budget allocation for ${topIssues.isNotEmpty ? topIssues.first : "general infrastructure"}.'
      ],
      priorityAreas: (() {
        final sorted = analytics.villageDistribution.entries.toList()
          ..sort((a, b) => b.value.compareTo(a.value));
        return sorted.take(2).map((e) => e.key).toList();
      })(),
    );
  }
}
