import 'package:geolocator/geolocator.dart';
import 'package:janmitra_ai/src/domain/entities/village.dart';
import 'package:janmitra_ai/src/domain/entities/population.dart';
import 'package:janmitra_ai/src/domain/entities/school.dart';
import 'package:janmitra_ai/src/domain/entities/hospital.dart';
import 'package:janmitra_ai/src/domain/entities/complaint_record.dart';
import 'package:janmitra_ai/src/domain/repositories/dataset_repository.dart';
import 'package:janmitra_ai/src/data/datasources/dataset_local_datasource.dart';

class DatasetRepositoryImpl implements DatasetRepository {
  final DatasetLocalDataSource localDataSource;
  
  DatasetRepositoryImpl(this.localDataSource);

  @override
  Future<void> loadDatasets() async {
    await localDataSource.init();
  }

  @override
  Future<Village?> getVillage(String name) async {
    final villages = await localDataSource.getVillages();
    try {
      return villages.firstWhere((v) => v.villageNameEnglish.toLowerCase() == name.toLowerCase());
    } catch (e) {
      return null;
    }
  }

  @override
  Future<Population?> getPopulation(String location) async {
    final pop = await localDataSource.getPopulation();
    try {
      return pop.firstWhere((p) => p.townVillage.toLowerCase() == location.toLowerCase());
    } catch (e) {
      return null;
    }
  }

  @override
  Future<School?> getNearestSchool(double lat, double lon) async {
    final schools = await localDataSource.getSchools();
    if (schools.isEmpty) return null;

    School? nearest;
    double minDistance = double.infinity;

    for (var school in schools) {
      if (school.latitude == 0.0 || school.longitude == 0.0) continue;
      double distance = Geolocator.distanceBetween(lat, lon, school.latitude, school.longitude);
      if (distance < minDistance) {
        minDistance = distance;
        nearest = school;
      }
    }
    return nearest;
  }

  @override
  Future<Hospital?> getNearestHospital(double lat, double lon) async {
    final hospitals = await localDataSource.getHospitals();
    if (hospitals.isEmpty) return null;

    Hospital? nearest;
    double minDistance = double.infinity;

    for (var hospital in hospitals) {
      if (hospital.latitude == 0.0 || hospital.longitude == 0.0) continue;
      double distance = Geolocator.distanceBetween(lat, lon, hospital.latitude, hospital.longitude);
      if (distance < minDistance) {
        minDistance = distance;
        nearest = hospital;
      }
    }
    return nearest;
  }

  @override
  Future<List<ComplaintRecord>> getComplaints() async {
    return await localDataSource.getComplaints();
  }

  @override
  Future<int> findDuplicateComplaints(ComplaintRecord complaint) async {
    final complaints = await localDataSource.getComplaints();
    int count = 0;
    for (var c in complaints) {
      if (c.complaintId != complaint.complaintId && c.category == complaint.category) {
        // Within ~5km distance
        double distance = Geolocator.distanceBetween(complaint.latitude, complaint.longitude, c.latitude, c.longitude);
        if (distance < 5000) {
          count++;
        }
      }
    }
    return count;
  }

  @override
  Future<Map<String, dynamic>> getInfrastructureData(double lat, double lon) async {
    final nearestSchool = await getNearestSchool(lat, lon);
    final nearestHospital = await getNearestHospital(lat, lon);
    
    double schoolDist = -1;
    if (nearestSchool != null) {
      schoolDist = Geolocator.distanceBetween(lat, lon, nearestSchool.latitude, nearestSchool.longitude);
    }
    
    double hospitalDist = -1;
    if (nearestHospital != null) {
      hospitalDist = Geolocator.distanceBetween(lat, lon, nearestHospital.latitude, nearestHospital.longitude);
    }

    return {
      'nearestSchool': nearestSchool?.schoolName,
      'schoolDistanceMeters': schoolDist,
      'nearestHospital': nearestHospital?.hospitalName,
      'hospitalDistanceMeters': hospitalDist,
    };
  }
}
