import 'package:janmitra_ai/src/data/datasources/local/location_datasource.dart';
import 'package:janmitra_ai/src/domain/entities/citizen/complaint_location.dart';
import 'package:janmitra_ai/src/domain/repositories/citizen/location_repository.dart';

class LocationRepositoryImpl implements LocationRepository {
  LocationRepositoryImpl(this._dataSource);

  final LocationDataSource _dataSource;

  @override
  Future<ComplaintLocation> getCurrentLocation() => _dataSource.getCurrentLocation();
}
