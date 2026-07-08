import 'package:janmitra_ai/src/domain/entities/citizen/ai_processing_step.dart';
import 'package:janmitra_ai/src/domain/entities/citizen/complaint.dart';
import 'package:janmitra_ai/src/domain/repositories/citizen/ai_processing_repository.dart';

class ProcessComplaintWithAi {
  const ProcessComplaintWithAi(this._repository);

  final AiProcessingRepository _repository;

  Stream<List<AiProcessingStep>> call(Complaint complaint) {
    return _repository.processComplaint(complaint);
  }
}
