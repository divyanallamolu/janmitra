abstract class ContextualDatasetsRepository {
  Future<Map<String, dynamic>> getPopulationData(String villageId);
  Future<List<Map<String, dynamic>>> getHospitals(String villageId);
  Future<List<Map<String, dynamic>>> getSchools(String villageId);
  Future<List<Map<String, dynamic>>> getRoads(String villageId);
  Future<Map<String, dynamic>> getInfrastructureData(String regionId);
  Future<Map<String, dynamic>> getDemographics(String regionId);
  Future<List<Map<String, dynamic>>> getHistoricalComplaints(String regionId);
}
