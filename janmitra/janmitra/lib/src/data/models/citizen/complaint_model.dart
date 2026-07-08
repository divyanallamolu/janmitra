import 'package:janmitra_ai/src/data/models/citizen/complaint_location_model.dart';
import 'package:janmitra_ai/src/data/models/ai/complaint_intelligence_model.dart';
import 'package:janmitra_ai/src/domain/entities/citizen/complaint.dart';
import 'package:janmitra_ai/src/domain/entities/citizen/complaint_status.dart';
import 'package:janmitra_ai/src/domain/entities/citizen/submission_type.dart';

class ComplaintModel extends Complaint {
  const ComplaintModel({
    required super.id,
    required super.title,
    required super.description,
    required super.languageCode,
    required super.submissionType,
    required super.status,
    required super.createdAt,
    super.transcript,
    super.imagePath,
    super.imageUrl,
    super.audioPath,
    super.audioUrl,
    super.location,
    super.severity,
    super.aiSummary,
    super.intelligence,
  });

  factory ComplaintModel.fromJson(Map<String, dynamic> json) {
    return ComplaintModel(
      id: json['id'] as String,
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      languageCode: json['languageCode'] as String? ?? 'en',
      submissionType: SubmissionType.values.firstWhere(
        (SubmissionType type) => type.name == json['submissionType'],
        orElse: () => SubmissionType.text,
      ),
      status: ComplaintStatus.values.firstWhere(
        (ComplaintStatus status) => status.name == json['status'],
        orElse: () => ComplaintStatus.submitted,
      ),
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
      transcript: json['transcript'] as String? ?? '',
      imagePath: json['imagePath'] as String?,
      imageUrl: json['imageUrl'] as String?,
      audioPath: json['audioPath'] as String?,
      audioUrl: json['audioUrl'] as String?,
      location: ComplaintLocationModel.fromJson(
        json['location'] as Map<String, dynamic>? ?? <String, dynamic>{},
      ),
      severity: json['severity'] as String?,
      aiSummary: json['aiSummary'] as String?,
      intelligence: json['intelligence'] is Map<String, dynamic>
          ? ComplaintIntelligenceModel.fromJson(
              json['intelligence'] as Map<String, dynamic>,
            )
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'description': description,
      'languageCode': languageCode,
      'submissionType': submissionType.name,
      'status': status.name,
      'createdAt': createdAt.toIso8601String(),
      'transcript': transcript,
      'imagePath': imagePath,
      'imageUrl': imageUrl,
      'audioPath': audioPath,
      'audioUrl': audioUrl,
      'location': ComplaintLocationModel(
        latitude: location.latitude,
        longitude: location.longitude,
        address: location.address,
        village: location.village,
        district: location.district,
        state: location.state,
      ).toJson(),
      'severity': severity ?? intelligence?.severity,
      'aiSummary': aiSummary ?? intelligence?.summaryShort,
      'category': intelligence?.category,
      'subcategory': intelligence?.subcategory,
      'priorityScore': intelligence?.priorityScore,
      'sentiment': intelligence?.sentiment,
      'recommendation': intelligence?.recommendation,
      'confidence': intelligence?.confidence,
      'duplicateCluster': intelligence?.duplicateCluster,
      'similarityScore': intelligence?.similarityScore,
      'translatedText': intelligence?.translatedText,
      'originalText': intelligence?.originalText,
      'intelligence': intelligence is ComplaintIntelligenceModel
          ? (intelligence! as ComplaintIntelligenceModel).toJson()
          : intelligence != null
              ? ComplaintIntelligenceModel(
                  language: intelligence!.language,
                  detectedLanguageCode: intelligence!.detectedLanguageCode,
                  originalText: intelligence!.originalText,
                  translatedText: intelligence!.translatedText,
                  category: intelligence!.category,
                  subcategory: intelligence!.subcategory,
                  severity: intelligence!.severity,
                  priorityScore: intelligence!.priorityScore,
                  sentiment: intelligence!.sentiment,
                  summaryShort: intelligence!.summaryShort,
                  summaryMedium: intelligence!.summaryMedium,
                  recommendation: intelligence!.recommendation,
                  confidence: intelligence!.confidence,
                  analyzedAt: intelligence!.analyzedAt,
                  duplicateCluster: intelligence!.duplicateCluster,
                  similarityScore: intelligence!.similarityScore,
                  priorityExplanation: intelligence!.priorityExplanation,
                  imageAnalysis: intelligence!.imageAnalysis,
                  imageUrl: intelligence!.imageUrl,
                  audioUrl: intelligence!.audioUrl,
                ).toJson()
              : null,
    };
  }
}
