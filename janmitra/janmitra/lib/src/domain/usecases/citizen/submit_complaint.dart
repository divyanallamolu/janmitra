import 'package:janmitra_ai/src/domain/entities/citizen/complaint.dart';
import 'package:janmitra_ai/src/domain/repositories/citizen/complaint_repository.dart';

class SubmitComplaint {
  const SubmitComplaint(this._repository);

  final ComplaintRepository _repository;

  Future<void> call(Complaint complaint) => _repository.submitComplaint(complaint);
}
