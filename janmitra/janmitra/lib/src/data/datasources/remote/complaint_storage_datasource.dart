import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:janmitra_ai/src/domain/entities/ai/ai_pipeline_failure.dart';

class ComplaintStorageDataSource {
  ComplaintStorageDataSource(this._storage);

  final FirebaseStorage _storage;

  Future<String> uploadFile({
    required String complaintId,
    required String localPath,
    required String mediaType,
  }) async {
    try {
      final File file = File(localPath);
      if (!file.existsSync()) {
        throw StorageAiFailure('Local file not found: $localPath');
      }

      final String fileName = localPath.split(Platform.pathSeparator).last;
      final Reference ref = _storage.ref().child(
            'complaints/$complaintId/$mediaType/$fileName',
          );

      final String? userId = FirebaseAuth.instance.currentUser?.uid;
      final SettableMetadata metadata = SettableMetadata(
        customMetadata: <String, String>{
          if (userId != null) 'userId': userId,
        },
      );

      final UploadTask uploadTask = ref.putFile(file, metadata);
      final TaskSnapshot snapshot = await uploadTask;
      return await snapshot.ref.getDownloadURL();
    } on FirebaseException catch (error) {
      throw StorageAiFailure(error.message ?? 'Storage upload failed.');
    } catch (error) {
      if (error is AiPipelineFailure) rethrow;
      throw StorageAiFailure(error.toString());
    }
  }
}
