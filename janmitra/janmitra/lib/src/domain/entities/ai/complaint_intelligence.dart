import 'package:equatable/equatable.dart';
import 'package:janmitra_ai/src/domain/entities/ai/image_analysis_result.dart';

class ComplaintIntelligence extends Equatable {
  const ComplaintIntelligence({
    required this.language,
    required this.detectedLanguageCode,
    required this.originalText,
    required this.translatedText,
    required this.category,
    required this.subcategory,
    required this.severity,
    required this.priorityScore,
    required this.sentiment,
    required this.summaryShort,
    required this.summaryMedium,
    required this.recommendation,
    required this.confidence,
    required this.analyzedAt,
    this.duplicateCluster,
    this.similarityScore,
    this.priorityExplanation,
    this.imageAnalysis,
    this.imageUrl,
    this.audioUrl,
  });

  final String language;
  final String detectedLanguageCode;
  final String originalText;
  final String translatedText;
  final String category;
  final String subcategory;
  final String severity;
  final int priorityScore;
  final String sentiment;
  final String summaryShort;
  final String summaryMedium;
  final String recommendation;
  final double confidence;
  final String? duplicateCluster;
  final double? similarityScore;
  final String? priorityExplanation;
  final ImageAnalysisResult? imageAnalysis;
  final String? imageUrl;
  final String? audioUrl;
  final DateTime analyzedAt;

  @override
  List<Object?> get props => <Object?>[
        language,
        detectedLanguageCode,
        originalText,
        translatedText,
        category,
        subcategory,
        severity,
        priorityScore,
        sentiment,
        summaryShort,
        summaryMedium,
        recommendation,
        confidence,
        duplicateCluster,
        similarityScore,
        priorityExplanation,
        imageAnalysis,
        imageUrl,
        audioUrl,
        analyzedAt,
      ];
}
