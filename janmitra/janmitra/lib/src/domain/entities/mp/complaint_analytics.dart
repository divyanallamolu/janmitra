import 'package:equatable/equatable.dart';

class ComplaintAnalytics extends Equatable {
  const ComplaintAnalytics({
    required this.categoryDistribution,
    required this.severityDistribution,
    required this.monthlyTrends,
    required this.villageDistribution,
    required this.resolutionProgress,
  });

  final Map<String, int> categoryDistribution;
  final Map<String, int> severityDistribution;
  final Map<String, int> monthlyTrends; // Key: 'YYYY-MM', Value: count
  final Map<String, int> villageDistribution;
  final double resolutionProgress; // Percentage of resolved vs total

  @override
  List<Object?> get props => <Object?>[
        categoryDistribution,
        severityDistribution,
        monthlyTrends,
        villageDistribution,
        resolutionProgress,
      ];
}
