import 'package:janmitra_ai/src/data/datasources/remote/complaint_storage_datasource.dart';
import 'package:janmitra_ai/src/domain/repositories/ai/complaint_media_repository.dart';

class ComplaintMediaRepositoryImpl implements ComplaintMediaRepository {
  ComplaintMediaRepositoryImpl(this._dataSource);

  final ComplaintStorageDataSource _dataSource;

  @override
  Future<String> uploadAudio({
    required String complaintId,
    required String localPath,
  }) {
    return _dataSource.uploadFile(
      complaintId: complaintId,
      localPath: localPath,
      mediaType: 'audio',
    );
  }

  @override
  Future<String> uploadImage({
    required String complaintId,
    required String localPath,
  }) {
    return _dataSource.uploadFile(
      complaintId: complaintId,
      localPath: localPath,
      mediaType: 'images',
    );
  }
}
