import 'package:equatable/equatable.dart';

class MpDashboardStats extends Equatable {
  const MpDashboardStats({
    required this.totalComplaints,
    required this.activeComplaints,
    required this.resolvedComplaints,
    required this.aiRecommendationsCount,
    required this.averagePriorityScore,
    required this.criticalIssuesCount,
  });

  final int totalComplaints;
  final int activeComplaints;
  final int resolvedComplaints;
  final int aiRecommendationsCount;
  final double averagePriorityScore;
  final int criticalIssuesCount;

  @override
  List<Object?> get props => <Object?>[
        totalComplaints,
        activeComplaints,
        resolvedComplaints,
        aiRecommendationsCount,
        averagePriorityScore,
        criticalIssuesCount,
      ];
}
