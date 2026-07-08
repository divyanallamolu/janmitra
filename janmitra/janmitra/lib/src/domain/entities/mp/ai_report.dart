import 'package:equatable/equatable.dart';

enum ReportType { daily, weekly, monthly }

class AiReport extends Equatable {
  const AiReport({
    required this.id,
    required this.type,
    required this.generatedAt,
    required this.summary,
    required this.topIssues,
    required this.trendAnalysis,
    required this.recommendations,
    required this.priorityAreas,
  });

  final String id;
  final ReportType type;
  final DateTime generatedAt;
  final String summary;
  final List<String> topIssues;
  final String trendAnalysis;
  final List<String> recommendations;
  final List<String> priorityAreas;

  @override
  List<Object?> get props => <Object?>[
        id,
        type,
        generatedAt,
        summary,
        topIssues,
        trendAnalysis,
        recommendations,
        priorityAreas,
      ];
}
