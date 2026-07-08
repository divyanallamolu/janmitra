import 'package:janmitra_ai/src/domain/entities/ai/complaint_analysis_input.dart';
import 'package:janmitra_ai/src/domain/entities/ai/complaint_intelligence.dart';
import 'package:janmitra_ai/src/domain/repositories/ai/complaint_intelligence_repository.dart';

class AnalyzeComplaintIntelligence {
  const AnalyzeComplaintIntelligence(this._repository);

  final ComplaintIntelligenceRepository _repository;

  Future<ComplaintIntelligence> call(ComplaintAnalysisInput input) {
    return _repository.analyzeComplaint(input);
  }
}
