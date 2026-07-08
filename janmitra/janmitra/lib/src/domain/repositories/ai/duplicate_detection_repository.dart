import 'package:janmitra_ai/src/domain/entities/ai/duplicate_match_result.dart';

/// Contract for duplicate complaint detection.
/// Current implementation uses Gemini semantic similarity via Cloud Functions.
/// Future implementations may use vector search or dedicated ML models.
abstract class DuplicateDetectionRepository {
  Future<DuplicateMatchResult> findSimilarComplaints({
    required String complaintId,
    required String text,
    String? category,
    String? locationKey,
  });
}
