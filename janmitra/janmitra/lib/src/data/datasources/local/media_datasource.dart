import 'package:image_picker/image_picker.dart';

class MediaDataSource {
  MediaDataSource(this._picker);

  final ImagePicker _picker;

  Future<String?> pickImageFromGallery() async {
    final XFile? file = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    return file?.path;
  }

  Future<String?> captureImageFromCamera() async {
    final XFile? file = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 85,
    );
    return file?.path;
  }
}
