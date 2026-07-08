abstract class ComplaintMediaRepository {
  Future<String> uploadImage({
    required String complaintId,
    required String localPath,
  });

  Future<String> uploadAudio({
    required String complaintId,
    required String localPath,
  });
}
