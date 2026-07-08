import 'package:janmitra_ai/src/data/models/ai/image_analysis_result_model.dart';
import 'package:janmitra_ai/src/domain/entities/ai/complaint_intelligence.dart';

class ComplaintIntelligenceModel extends ComplaintIntelligence {
  const ComplaintIntelligenceModel({
    required super.language,
    required super.detectedLanguageCode,
    required super.originalText,
    required super.translatedText,
    required super.category,
    required super.subcategory,
    required super.severity,
    required super.priorityScore,
    required super.sentiment,
    required super.summaryShort,
    required super.summaryMedium,
    required super.recommendation,
    required super.confidence,
    required super.analyzedAt,
    super.duplicateCluster,
    super.similarityScore,
    super.priorityExplanation,
    super.imageAnalysis,
    super.imageUrl,
    super.audioUrl,
  });

  factory ComplaintIntelligenceModel.fromJson(Map<String, dynamic> json) {
    return ComplaintIntelligenceModel(
      language: json['language'] as String? ?? 'English',
      detectedLanguageCode: json['detectedLanguageCode'] as String? ?? 'en',
      originalText: json['originalText'] as String? ?? '',
      translatedText: json['translatedText'] as String? ?? '',
      category: json['category'] as String? ?? 'Other',
      subcategory: json['subcategory'] as String? ?? 'General',
      severity: json['severity'] as String? ?? 'Medium',
      priorityScore: (json['priorityScore'] as num?)?.toInt() ?? 0,
      sentiment: json['sentiment'] as String? ?? 'Neutral',
      summaryShort: json['summaryShort'] as String? ??
          json['summary'] as String? ??
          '',
      summaryMedium: json['summaryMedium'] as String? ??
          json['summary'] as String? ??
          '',
      recommendation: json['recommendation'] as String? ?? '',
      confidence: (json['confidence'] as num?)?.toDouble() ?? 0,
      duplicateCluster: json['duplicateCluster'] as String?,
      similarityScore: (json['similarityScore'] as num?)?.toDouble(),
      priorityExplanation: json['priorityExplanation'] as String?,
      imageAnalysis: json['imageAnalysis'] is Map<String, dynamic>
          ? ImageAnalysisResultModel.fromJson(
              json['imageAnalysis'] as Map<String, dynamic>,
            )
          : null,
      imageUrl: json['imageUrl'] as String?,
      audioUrl: json['audioUrl'] as String?,
      analyzedAt: DateTime.tryParse(json['analyzedAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'language': language,
      'detectedLanguageCode': detectedLanguageCode,
      'originalText': originalText,
      'translatedText': translatedText,
      'category': category,
      'subcategory': subcategory,
      'severity': severity,
      'priorityScore': priorityScore,
      'sentiment': sentiment,
      'summaryShort': summaryShort,
      'summaryMedium': summaryMedium,
      'summary': summaryShort,
      'recommendation': recommendation,
      'confidence': confidence,
      'duplicateCluster': duplicateCluster,
      'similarityScore': similarityScore,
      'priorityExplanation': priorityExplanation,
      'imageAnalysis': imageAnalysis is ImageAnalysisResultModel
          ? (imageAnalysis! as ImageAnalysisResultModel).toJson()
          : null,
      'imageUrl': imageUrl,
      'audioUrl': audioUrl,
      'analyzedAt': analyzedAt.toIso8601String(),
    };
  }
}
