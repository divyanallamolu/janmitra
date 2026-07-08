import 'package:janmitra_ai/src/data/datasources/local/media_datasource.dart';
import 'package:janmitra_ai/src/domain/repositories/citizen/media_repository.dart';

class MediaRepositoryImpl implements MediaRepository {
  MediaRepositoryImpl(this._dataSource);

  final MediaDataSource _dataSource;

  @override
  Future<String?> captureImageFromCamera() => _dataSource.captureImageFromCamera();

  @override
  Future<String?> pickImageFromGallery() => _dataSource.pickImageFromGallery();
}
