import 'package:janmitra_ai/src/domain/entities/ai/complaint_analysis_input.dart';
import 'package:janmitra_ai/src/domain/entities/ai/complaint_intelligence.dart';

abstract class ComplaintIntelligenceRepository {
  Future<ComplaintIntelligence> analyzeComplaint(ComplaintAnalysisInput input);
  Future<void> saveIntelligence({
    required String complaintId,
    required ComplaintIntelligence intelligence,
  });
}
