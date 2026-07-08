import 'package:janmitra_ai/src/data/datasources/remote/cloud_functions_datasource.dart';
import 'package:janmitra_ai/src/data/datasources/remote/firestore_complaint_datasource.dart';
import 'package:janmitra_ai/src/data/models/ai/complaint_intelligence_model.dart';
import 'package:janmitra_ai/src/domain/entities/ai/complaint_analysis_input.dart';
import 'package:janmitra_ai/src/domain/entities/ai/complaint_intelligence.dart';
import 'package:janmitra_ai/src/domain/repositories/ai/complaint_intelligence_repository.dart';

class ComplaintIntelligenceRepositoryImpl implements ComplaintIntelligenceRepository {
  ComplaintIntelligenceRepositoryImpl(
    this._cloudFunctionsDataSource,
    this._firestoreDataSource,
  );

  final CloudFunctionsDataSource _cloudFunctionsDataSource;
  final FirestoreComplaintDataSource _firestoreDataSource;

  @override
  Future<ComplaintIntelligence> analyzeComplaint(ComplaintAnalysisInput input) {
    return _cloudFunctionsDataSource.analyzeComplaint(input);
  }

  @override
  Future<void> saveIntelligence({
    required String complaintId,
    required ComplaintIntelligence intelligence,
  }) async {
    final ComplaintIntelligenceModel model = intelligence is ComplaintIntelligenceModel
        ? intelligence
        : ComplaintIntelligenceModel(
            language: intelligence.language,
            detectedLanguageCode: intelligence.detectedLanguageCode,
            originalText: intelligence.originalText,
            translatedText: intelligence.translatedText,
            category: intelligence.category,
            subcategory: intelligence.subcategory,
            severity: intelligence.severity,
            priorityScore: intelligence.priorityScore,
            sentiment: intelligence.sentiment,
            summaryShort: intelligence.summaryShort,
            summaryMedium: intelligence.summaryMedium,
            recommendation: intelligence.recommendation,
            confidence: intelligence.confidence,
            analyzedAt: intelligence.analyzedAt,
            duplicateCluster: intelligence.duplicateCluster,
            similarityScore: intelligence.similarityScore,
            priorityExplanation: intelligence.priorityExplanation,
            imageAnalysis: intelligence.imageAnalysis,
            imageUrl: intelligence.imageUrl,
            audioUrl: intelligence.audioUrl,
          );

    await _firestoreDataSource.updateIntelligence(
      complaintId: complaintId,
      intelligence: model.toJson(),
      topLevelFields: <String, dynamic>{
        'severity': model.severity,
        'aiSummary': model.summaryShort,
        'category': model.category,
        'subcategory': model.subcategory,
        'priorityScore': model.priorityScore,
        'sentiment': model.sentiment,
        'recommendation': model.recommendation,
        'confidence': model.confidence,
        'duplicateCluster': model.duplicateCluster,
        'similarityScore': model.similarityScore,
        'translatedText': model.translatedText,
        'originalText': model.originalText,
        if (model.imageUrl != null) 'imageUrl': model.imageUrl,
        if (model.audioUrl != null) 'audioUrl': model.audioUrl,
      },
    );
  }
}
