import 'package:equatable/equatable.dart';
import 'package:janmitra_ai/src/domain/entities/citizen/complaint.dart';

class CitizenDashboardStats extends Equatable {
  const CitizenDashboardStats({
    required this.totalSubmitted,
    required this.processingCount,
    required this.underReviewCount,
    required this.resolvedCount,
    required this.recentComplaints,
  });

  final int totalSubmitted;
  final int processingCount;
  final int underReviewCount;
  final int resolvedCount;
  final List<Complaint> recentComplaints;

  @override
  List<Object?> get props => <Object?>[
        totalSubmitted,
        processingCount,
        underReviewCount,
        resolvedCount,
        recentComplaints,
      ];
}
