import 'package:firebase_storage/firebase_storage.dart';

class StorageDataSource {
  StorageDataSource(this._storage);

  final FirebaseStorage _storage;

  Reference citizenUploads(String userId, String fileName) {
    return _storage.ref().child('citizens/$userId/uploads/$fileName');
  }
}
