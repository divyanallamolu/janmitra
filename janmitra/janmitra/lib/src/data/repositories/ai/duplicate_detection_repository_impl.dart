import 'package:janmitra_ai/src/data/datasources/remote/cloud_functions_datasource.dart';
import 'package:janmitra_ai/src/domain/entities/ai/complaint_analysis_input.dart';
import 'package:janmitra_ai/src/domain/entities/ai/duplicate_match_result.dart';
import 'package:janmitra_ai/src/domain/entities/citizen/complaint_location.dart';
import 'package:janmitra_ai/src/domain/repositories/ai/duplicate_detection_repository.dart';

/// Duplicate detection is currently derived from the main analyzeComplaint response.
/// This repository exists as a dedicated contract for future vector-search backends.
class DuplicateDetectionRepositoryImpl implements DuplicateDetectionRepository {
  DuplicateDetectionRepositoryImpl(this._cloudFunctionsDataSource);

  final CloudFunctionsDataSource _cloudFunctionsDataSource;

  @override
  Future<DuplicateMatchResult> findSimilarComplaints({
    required String complaintId,
    required String text,
    String? category,
    String? locationKey,
  }) async {
    final ComplaintAnalysisInput input = ComplaintAnalysisInput(
      complaintId: complaintId,
      languageCode: 'en',
      text: text,
      location: const ComplaintLocation(),
    );

    final intelligence = await _cloudFunctionsDataSource.analyzeComplaint(input);

    return DuplicateMatchResult(
      duplicateCluster: intelligence.duplicateCluster,
      similarityScore: intelligence.similarityScore ?? 0,
      isDuplicate: (intelligence.similarityScore ?? 0) >= 0.85,
    );
  }
}
