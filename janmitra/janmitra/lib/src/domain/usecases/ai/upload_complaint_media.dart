import 'package:janmitra_ai/src/domain/repositories/ai/complaint_media_repository.dart';

class UploadComplaintMedia {
  const UploadComplaintMedia(this._repository);

  final ComplaintMediaRepository _repository;

  Future<String> uploadImage({
    required String complaintId,
    required String localPath,
  }) {
    return _repository.uploadImage(
      complaintId: complaintId,
      localPath: localPath,
    );
  }

  Future<String> uploadAudio({
    required String complaintId,
    required String localPath,
  }) {
    return _repository.uploadAudio(
      complaintId: complaintId,
      localPath: localPath,
    );
  }
}
