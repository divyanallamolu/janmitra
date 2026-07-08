import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:csv/csv.dart';
import 'package:janmitra_ai/src/core/utilities/app_logger.dart';
import 'package:janmitra_ai/src/domain/entities/village.dart';
import 'package:janmitra_ai/src/domain/entities/population.dart';
import 'package:janmitra_ai/src/domain/entities/school.dart';
import 'package:janmitra_ai/src/domain/entities/hospital.dart';
import 'package:janmitra_ai/src/domain/entities/complaint_record.dart';

// Top-level parsing functions for isolates
List<Village> _parseVillages(String data) {
  final rows = Csv().decode(data);
  final List<Village> result = [];
  if (rows.length <= 1) return result;
  
  final header = rows[0].map((e) => e.toString().trim()).toList();
  final villageIdx = header.indexOf('villageNameEnglish');
  final mandalIdx = header.indexOf('subdistrictNameEnglish');
  final districtIdx = header.indexOf('districtNameEnglish');
  final stateIdx = header.indexOf('stateNameEnglish');

  if (villageIdx == -1) return result;

  for (int i = 1; i < rows.length; i++) {
    final row = rows[i];
    if (row.length <= villageIdx) continue;
    result.add(Village(
      villageNameEnglish: row[villageIdx].toString().trim(),
      subdistrictNameEnglish: mandalIdx != -1 && row.length > mandalIdx ? row[mandalIdx].toString().trim() : '',
      districtNameEnglish: districtIdx != -1 && row.length > districtIdx ? row[districtIdx].toString().trim() : '',
      stateNameEnglish: stateIdx != -1 && row.length > stateIdx ? row[stateIdx].toString().trim() : '',
    ));
  }
  return result;
}

List<Population> _parsePopulation(String data) {
  final rows = Csv().decode(data);
  final List<Population> result = [];
  if (rows.length <= 1) return result;

  final header = rows[0].map((e) => e.toString().trim()).toList();
  final nameIdx = header.indexOf('Name');
  final totPIdx = header.indexOf('TOT_P');
  
  if (nameIdx == -1) return result;

  for (int i = 1; i < rows.length; i++) {
    final row = rows[i];
    if (row.length <= nameIdx || row.length <= totPIdx) continue;
    result.add(Population(
      townVillage: row[nameIdx].toString().trim(),
      district: '',
      totP: int.tryParse(row[totPIdx].toString()) ?? 0,
    ));
  }
  return result;
}

List<School> _parseSchools(String data) {
  final rows = Csv().decode(data);
  final List<School> result = [];
  if (rows.length <= 1) return result;

  final header = rows[0].map((e) => e.toString().trim()).toList();
  final nameIdx = header.indexOf('school_name');
  final latIdx = header.indexOf('latitude');
  final lonIdx = header.indexOf('longitude');
  final vilIdx = header.indexOf('village_name');
  final distIdx = header.indexOf('district_name');

  if (nameIdx == -1) return result;

  for (int i = 1; i < rows.length; i++) {
    final row = rows[i];
    if (row.length <= nameIdx) continue;
    result.add(School(
      schoolName: row[nameIdx].toString().trim(),
      latitude: latIdx != -1 && row.length > latIdx ? (double.tryParse(row[latIdx].toString()) ?? 0.0) : 0.0,
      longitude: lonIdx != -1 && row.length > lonIdx ? (double.tryParse(row[lonIdx].toString()) ?? 0.0) : 0.0,
      villageName: vilIdx != -1 && row.length > vilIdx ? row[vilIdx].toString().trim() : '',
      districtName: distIdx != -1 && row.length > distIdx ? row[distIdx].toString().trim() : '',
    ));
  }
  return result;
}

List<Hospital> _parseHospitals(String data) {
  final rows = Csv().decode(data);
  final List<Hospital> result = [];
  if (rows.length <= 1) return result;

  final header = rows[0].map((e) => e.toString().trim()).toList();
  final nameIdx = header.indexOf('Hospital_Name');
  final coordsIdx = header.indexOf('Location_Coordinates');
  final distIdx = header.indexOf('District');

  if (nameIdx == -1) return result;

  for (int i = 1; i < rows.length; i++) {
    final row = rows[i];
    if (row.length <= nameIdx) continue;
    
    double lat = 0.0, lon = 0.0;
    if (coordsIdx != -1 && row.length > coordsIdx) {
      final coordsStr = row[coordsIdx].toString().trim();
      if (coordsStr.isNotEmpty) {
        final parts = coordsStr.split(',');
        if (parts.length == 2) {
          lat = double.tryParse(parts[0]) ?? 0.0;
          lon = double.tryParse(parts[1]) ?? 0.0;
        }
      }
    }
    
    result.add(Hospital(
      hospitalName: row[nameIdx].toString().trim(),
      latitude: lat,
      longitude: lon,
      district: distIdx != -1 && row.length > distIdx ? row[distIdx].toString().trim() : '',
    ));
  }
  return result;
}

List<ComplaintRecord> _parseComplaints(String data) {
  final rows = Csv().decode(data);
  final List<ComplaintRecord> result = [];
  if (rows.length <= 1) return result;

  final header = rows[0].map((e) => e.toString().trim()).toList();
  
  for (int i = 1; i < rows.length; i++) {
    final row = rows[i];
    if (row.length < header.length) continue;
    
    Map<String, dynamic> r = {};
    for (int j = 0; j < header.length; j++) {
      r[header[j]] = row[j];
    }

    result.add(ComplaintRecord(
      complaintId: r['complaint_id'].toString(),
      citizenName: r['citizen_name'].toString(),
      category: r['category'].toString(),
      complaintText: r['complaint_text'].toString(),
      translatedText: r['translated_text'].toString(),
      village: r['village'].toString(),
      mandal: r['mandal'].toString(),
      district: r['district'].toString(),
      latitude: double.tryParse(r['latitude'].toString()) ?? 0.0,
      longitude: double.tryParse(r['longitude'].toString()) ?? 0.0,
      severity: r['severity'].toString(),
      status: r['status'].toString(),
      submissionDate: r['submission_date'].toString(),
      duplicateCluster: r['duplicate_cluster'].toString(),
      duplicateCount: int.tryParse(r['duplicate_count'].toString()) ?? 0,
      aiPriorityScore: int.tryParse(r['ai_priority_score'].toString()) ?? 0,
      recommendedProject: r['recommended_project'].toString(),
      estimatedPeopleAffected: int.tryParse(r['estimated_people_affected'].toString()) ?? 0,
    ));
  }
  return result;
}

abstract class DatasetLocalDataSource {
  Future<List<Village>> getVillages();
  Future<List<Population>> getPopulation();
  Future<List<School>> getSchools();
  Future<List<Hospital>> getHospitals();
  Future<List<ComplaintRecord>> getComplaints();
  Future<void> init();
}

class DatasetLocalDataSourceImpl implements DatasetLocalDataSource {
  List<Village>? _villages;
  List<Population>? _population;
  List<School>? _schools;
  List<Hospital>? _hospitals;
  List<ComplaintRecord>? _complaints;

  @override
  Future<void> init() async {
    await Future.wait([
      _loadVillages(),
      _loadPopulation(),
      _loadSchools(),
      _loadHospitals(),
      _loadComplaints(),
    ]);
  }

  Future<void> _loadVillages() async {
    try {
      final data = await rootBundle.loadString('assets/datasets/villages/local_villages_directory.csv');
      _villages = await compute(_parseVillages, data);
    } catch (e) {
      appLogger.e('Error loading villages: $e');
    }
  }

  Future<void> _loadPopulation() async {
    try {
      final data = await rootBundle.loadString('assets/datasets/population/AndhraPradesh_population_2.csv');
      _population = await compute(_parsePopulation, data);
    } catch (e) {
      appLogger.e('Error loading population: $e');
    }
  }

  Future<void> _loadSchools() async {
    try {
      final data = await rootBundle.loadString('assets/datasets/schools/AndhraPradesh_Schools.csv');
      _schools = await compute(_parseSchools, data);
    } catch (e) {
      appLogger.e('Error loading schools: $e');
    }
  }

  Future<void> _loadHospitals() async {
    try {
      final data = await rootBundle.loadString('assets/datasets/hospitals/Hospitals.csv');
      _hospitals = await compute(_parseHospitals, data);
    } catch (e) {
      appLogger.e('Error loading hospitals: $e');
    }
  }

  Future<void> _loadComplaints() async {
    try {
      final data = await rootBundle.loadString('assets/datasets/complaints/sample_complaints.csv');
      _complaints = await compute(_parseComplaints, data);
    } catch (e) {
      appLogger.e('Error loading complaints: $e');
    }
  }

  @override
  Future<List<Village>> getVillages() async => _villages ?? [];
  @override
  Future<List<Population>> getPopulation() async => _population ?? [];
  @override
  Future<List<School>> getSchools() async => _schools ?? [];
  @override
  Future<List<Hospital>> getHospitals() async => _hospitals ?? [];
  @override
  Future<List<ComplaintRecord>> getComplaints() async => _complaints ?? [];
}
