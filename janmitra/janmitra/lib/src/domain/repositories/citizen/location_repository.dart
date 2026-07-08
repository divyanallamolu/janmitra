import 'package:janmitra_ai/src/domain/entities/citizen/complaint_location.dart';

abstract class LocationRepository {
  Future<ComplaintLocation> getCurrentLocation();
}
