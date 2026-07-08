class ComplaintRecord {
  final String complaintId;
  final String citizenName;
  final String category;
  final String complaintText;
  final String translatedText;
  final String village;
  final String mandal;
  final String district;
  final double latitude;
  final double longitude;
  final String severity;
  final String status;
  final String submissionDate;
  final String duplicateCluster;
  final int duplicateCount;
  final int aiPriorityScore;
  final String recommendedProject;
  final int estimatedPeopleAffected;

  ComplaintRecord({
    required this.complaintId,
    required this.citizenName,
    required this.category,
    required this.complaintText,
    required this.translatedText,
    required this.village,
    required this.mandal,
    required this.district,
    required this.latitude,
    required this.longitude,
    required this.severity,
    required this.status,
    required this.submissionDate,
    required this.duplicateCluster,
    required this.duplicateCount,
    required this.aiPriorityScore,
    required this.recommendedProject,
    required this.estimatedPeopleAffected,
  });
}
