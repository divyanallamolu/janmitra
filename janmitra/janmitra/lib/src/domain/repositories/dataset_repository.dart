import 'package:janmitra_ai/src/domain/entities/village.dart';
import 'package:janmitra_ai/src/domain/entities/population.dart';
import 'package:janmitra_ai/src/domain/entities/school.dart';
import 'package:janmitra_ai/src/domain/entities/hospital.dart';
import 'package:janmitra_ai/src/domain/entities/complaint_record.dart';

abstract class DatasetRepository {
  Future<void> loadDatasets();
  Future<Village?> getVillage(String name);
  Future<Population?> getPopulation(String location);
  Future<School?> getNearestSchool(double lat, double lon);
  Future<Hospital?> getNearestHospital(double lat, double lon);
  Future<List<ComplaintRecord>> getComplaints();
  Future<int> findDuplicateComplaints(ComplaintRecord complaint);
  Future<Map<String, dynamic>> getInfrastructureData(double lat, double lon);
}
