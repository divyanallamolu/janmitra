abstract class MediaRepository {
  Future<String?> pickImageFromGallery();
  Future<String?> captureImageFromCamera();
}
