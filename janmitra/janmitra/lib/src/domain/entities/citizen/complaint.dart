import 'package:equatable/equatable.dart';
import 'package:janmitra_ai/src/domain/entities/ai/complaint_intelligence.dart';
import 'package:janmitra_ai/src/domain/entities/citizen/complaint_location.dart';
import 'package:janmitra_ai/src/domain/entities/citizen/complaint_status.dart';
import 'package:janmitra_ai/src/domain/entities/citizen/submission_type.dart';

class Complaint extends Equatable {
  const Complaint({
    required this.id,
    required this.title,
    required this.description,
    required this.languageCode,
    required this.submissionType,
    required this.status,
    required this.createdAt,
    this.transcript = '',
    this.imagePath,
    this.imageUrl,
    this.audioPath,
    this.audioUrl,
    this.location = const ComplaintLocation(),
    this.severity,
    this.aiSummary,
    this.intelligence,
  });

  final String id;
  final String title;
  final String description;
  final String languageCode;
  final SubmissionType submissionType;
  final ComplaintStatus status;
  final DateTime createdAt;
  final String transcript;
  final String? imagePath;
  final String? imageUrl;
  final String? audioPath;
  final String? audioUrl;
  final ComplaintLocation location;
  final String? severity;
  final String? aiSummary;
  final ComplaintIntelligence? intelligence;

  bool get hasVoiceInput =>
      transcript.isNotEmpty || (audioPath?.isNotEmpty ?? false) || (audioUrl?.isNotEmpty ?? false);
  bool get hasTextInput => description.trim().isNotEmpty;
  bool get hasImageInput =>
      (imagePath?.isNotEmpty ?? false) || (imageUrl?.isNotEmpty ?? false);

  @override
  List<Object?> get props => <Object?>[
        id,
        title,
        description,
        languageCode,
        submissionType,
        status,
        createdAt,
        transcript,
        imagePath,
        imageUrl,
        audioPath,
        audioUrl,
        location,
        severity,
        aiSummary,
        intelligence,
      ];
}
