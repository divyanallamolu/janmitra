import 'package:janmitra_ai/src/domain/entities/citizen/complaint_location.dart';
import 'package:janmitra_ai/src/domain/repositories/citizen/location_repository.dart';

class GetCurrentLocation {
  const GetCurrentLocation(this._repository);

  final LocationRepository _repository;

  Future<ComplaintLocation> call() => _repository.getCurrentLocation();
}
