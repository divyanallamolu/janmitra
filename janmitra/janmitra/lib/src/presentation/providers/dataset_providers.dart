import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:janmitra_ai/src/data/datasources/dataset_local_datasource.dart';
import 'package:janmitra_ai/src/data/datasources/gemini_remote_datasource.dart';
import 'package:janmitra_ai/src/data/repositories/dataset_repository_impl.dart';
import 'package:janmitra_ai/src/domain/repositories/dataset_repository.dart';
import 'package:janmitra_ai/src/domain/usecases/ai_analysis_usecases.dart';
import 'package:janmitra_ai/src/domain/usecases/report_generation_usecase.dart';
import 'package:janmitra_ai/src/domain/entities/complaint_record.dart';

final datasetLocalDataSourceProvider = Provider<DatasetLocalDataSource>((ref) {
  return DatasetLocalDataSourceImpl();
});

final geminiRemoteDataSourceProvider = Provider<GeminiRemoteDataSource>((ref) {
  return GeminiRemoteDataSource();
});

final datasetRepositoryProvider = Provider<DatasetRepository>((ref) {
  final localDataSource = ref.watch(datasetLocalDataSourceProvider);
  return DatasetRepositoryImpl(localDataSource);
});

final aiAnalysisUseCasesProvider = Provider<AIAnalysisUseCases>((ref) {
  final repo = ref.watch(datasetRepositoryProvider);
  final gemini = ref.watch(geminiRemoteDataSourceProvider);
  return AIAnalysisUseCases(repo, gemini);
});

final generateReportUseCaseProvider = Provider<GenerateConstituencyReportUseCase>((ref) {
  final repo = ref.watch(datasetRepositoryProvider);
  return GenerateConstituencyReportUseCase(repo);
});

final datasetInitializationProvider = FutureProvider<void>((ref) async {
  final repo = ref.watch(datasetRepositoryProvider);
  await repo.loadDatasets();
});

// Dashboard stats provider
class DashboardStats {
  final int totalComplaints;
  final int criticalComplaints;
  final int resolvedComplaints;
  final Map<String, int> topCategories;
  final List<ComplaintRecord> recentComplaints;

  DashboardStats({
    required this.totalComplaints,
    required this.criticalComplaints,
    required this.resolvedComplaints,
    required this.topCategories,
    required this.recentComplaints,
  });
}

final dashboardStatsProvider = FutureProvider<DashboardStats>((ref) async {
  await ref.watch(datasetInitializationProvider.future);
  final repo = ref.watch(datasetRepositoryProvider);
  final complaints = await repo.getComplaints();

  int total = complaints.length;
  int critical = complaints.where((c) => c.severity.toLowerCase() == 'critical').length;
  int resolved = complaints.where((c) => c.status.toLowerCase() == 'completed').length;

  Map<String, int> categories = {};
  for (var c in complaints) {
    categories[c.category] = (categories[c.category] ?? 0) + 1;
  }

  // Sort by submission date (mocked here by taking first few for simplicity)
  final recent = complaints.take(5).toList();

  return DashboardStats(
    totalComplaints: total,
    criticalComplaints: critical,
    resolvedComplaints: resolved,
    topCategories: categories,
    recentComplaints: recent,
  );
});

// Map markers / Heatmap data provider
final complaintsMapProvider = FutureProvider<List<ComplaintRecord>>((ref) async {
  await ref.watch(datasetInitializationProvider.future);
  final repo = ref.watch(datasetRepositoryProvider);
  return repo.getComplaints();
});
