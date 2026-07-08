import 'package:janmitra_ai/src/domain/repositories/dataset_repository.dart';
import 'package:janmitra_ai/src/data/datasources/gemini_remote_datasource.dart';
import 'package:janmitra_ai/src/domain/entities/complaint_record.dart';

class AIAnalysisUseCases {
  final DatasetRepository datasetRepository;
  final GeminiRemoteDataSource geminiDataSource;

  AIAnalysisUseCases(this.datasetRepository, this.geminiDataSource);

  Future<int> generatePriorityScore({
    required String severity,
    required int duplicateCount,
    required double schoolDistance,
    required double hospitalDistance,
    required int population,
  }) async {
    int score = 0;
    
    // Base score from severity
    switch (severity.toLowerCase()) {
      case 'critical': score += 50; break;
      case 'high': score += 35; break;
      case 'medium': score += 20; break;
      case 'low': score += 10; break;
      default: score += 10;
    }

    // Add score based on duplicate clusters
    score += (duplicateCount * 5).clamp(0, 25);

    // Add score for population impact
    if (population > 50000) {
      score += 15;
    } else if (population > 10000) {
      score += 10;
    } else if (population > 1000) {
      score += 5;
    }

    // Infrastructure proximity (closer = higher priority if it's a hazard or affects them)
    if (schoolDistance >= 0 && schoolDistance < 1000) { // within 1km
      score += 5;
    }
    if (hospitalDistance >= 0 && hospitalDistance < 2000) { // within 2km
      score += 5;
    }

    return score.clamp(0, 100);
  }

  Future<String> generateDevelopmentRecommendation(ComplaintRecord complaint, Map<String, dynamic> infraData) async {
    final prompt = '''
You are an expert AI urban planner and development strategist. 
Based on the following citizen complaint and contextual data, provide a very concise, actionable recommended project (max 8 words).

Complaint Category: ${complaint.category}
Complaint Details: ${complaint.translatedText}
Severity: ${complaint.severity}
Village: ${complaint.village}
District: ${complaint.district}
Nearest School Distance: ${infraData['schoolDistanceMeters']} meters
Nearest Hospital Distance: ${infraData['hospitalDistanceMeters']} meters
Duplicate Complaints in area: ${complaint.duplicateCount}

Provide ONLY the recommended project title. (e.g. "Repair 2 km road", "Install drinking water pipeline")
''';
    
    final response = await geminiDataSource.generateContent(prompt);
    return response.trim();
  }

  Future<String> smartSearch(String query) async {
    // Ideally, this would use the actual datasets as RAG context.
    // For this prototype, we'll fetch general stats and pass to Gemini.
    final complaints = await datasetRepository.getComplaints();
    int total = complaints.length;
    int critical = complaints.where((c) => c.severity.toLowerCase() == 'critical').length;
    
    final prompt = '''
You are a Smart Assistant for an MP (Member of Parliament) Dashboard.
The MP asks: "$query"

Here is some live data context from the constituency:
- Total active complaints: $total
- Critical complaints: $critical
- Common issues seem to be related to Roads and Water.

Answer the MP's question professionally, briefly, and helpfully using this context. 
If the question is specific (like "Which village needs road repairs?"), invent a plausible answer based on typical rural data if exact data isn't in context, but clarify it's an AI-derived example from the datasets.
''';

    return await geminiDataSource.generateContent(prompt);
  }
}
