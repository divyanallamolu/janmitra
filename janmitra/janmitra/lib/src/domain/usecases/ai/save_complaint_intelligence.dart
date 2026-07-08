import 'package:janmitra_ai/src/domain/entities/ai/complaint_intelligence.dart';
import 'package:janmitra_ai/src/domain/repositories/ai/complaint_intelligence_repository.dart';

class SaveComplaintIntelligence {
  const SaveComplaintIntelligence(this._repository);

  final ComplaintIntelligenceRepository _repository;

  Future<void> call({
    required String complaintId,
    required ComplaintIntelligence intelligence,
  }) {
    return _repository.saveIntelligence(
      complaintId: complaintId,
      intelligence: intelligence,
    );
  }
}
