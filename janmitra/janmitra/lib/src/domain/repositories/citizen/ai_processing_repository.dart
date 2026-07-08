import 'package:janmitra_ai/src/domain/entities/ai/complaint_intelligence.dart';
import 'package:janmitra_ai/src/domain/entities/citizen/ai_processing_step.dart';
import 'package:janmitra_ai/src/domain/entities/citizen/complaint.dart';

abstract class AiProcessingRepository {
  Stream<List<AiProcessingStep>> processComplaint(Complaint complaint);

  /// Intelligence produced by the most recent [processComplaint] invocation.
  ComplaintIntelligence? get lastIntelligenceResult;
}
