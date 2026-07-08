import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:janmitra_ai/src/data/datasources/remote/cloud_functions_datasource.dart';
import 'package:janmitra_ai/src/data/datasources/remote/complaint_storage_datasource.dart';
import 'package:janmitra_ai/src/data/repositories/ai/complaint_intelligence_repository_impl.dart';
import 'package:janmitra_ai/src/data/repositories/ai/complaint_media_repository_impl.dart';
import 'package:janmitra_ai/src/data/repositories/ai/duplicate_detection_repository_impl.dart';
import 'package:janmitra_ai/src/domain/repositories/ai/complaint_intelligence_repository.dart';
import 'package:janmitra_ai/src/domain/repositories/ai/complaint_media_repository.dart';
import 'package:janmitra_ai/src/domain/repositories/ai/duplicate_detection_repository.dart';
import 'package:janmitra_ai/src/domain/usecases/ai/analyze_complaint_intelligence.dart';
import 'package:janmitra_ai/src/domain/usecases/ai/save_complaint_intelligence.dart';
import 'package:janmitra_ai/src/domain/usecases/ai/upload_complaint_media.dart';
import 'package:janmitra_ai/src/presentation/providers/app_providers.dart';

final Provider<FirebaseFunctions> firebaseFunctionsProvider =
    Provider<FirebaseFunctions>(
  (Ref ref) => FirebaseFunctions.instance,
);

final Provider<CloudFunctionsDataSource> cloudFunctionsDataSourceProvider =
    Provider<CloudFunctionsDataSource>(
  (Ref ref) {
    return CloudFunctionsDataSource(ref.watch(firebaseFunctionsProvider));
  },
);

final Provider<ComplaintStorageDataSource> complaintStorageDataSourceProvider =
    Provider<ComplaintStorageDataSource>(
  (Ref ref) {
    return ComplaintStorageDataSource(ref.watch(storageProvider));
  },
);

final Provider<ComplaintMediaRepository> complaintMediaRepositoryProvider =
    Provider<ComplaintMediaRepository>(
  (Ref ref) {
    return ComplaintMediaRepositoryImpl(
      ref.watch(complaintStorageDataSourceProvider),
    );
  },
);

final Provider<ComplaintIntelligenceRepository> complaintIntelligenceRepositoryProvider =
    Provider<ComplaintIntelligenceRepository>(
  (Ref ref) {
    return ComplaintIntelligenceRepositoryImpl(
      ref.watch(cloudFunctionsDataSourceProvider),
      ref.watch(firestoreComplaintDataSourceProvider),
    );
  },
);

final Provider<DuplicateDetectionRepository> duplicateDetectionRepositoryProvider =
    Provider<DuplicateDetectionRepository>(
  (Ref ref) {
    return DuplicateDetectionRepositoryImpl(
      ref.watch(cloudFunctionsDataSourceProvider),
    );
  },
);

final Provider<AnalyzeComplaintIntelligence> analyzeComplaintIntelligenceProvider =
    Provider<AnalyzeComplaintIntelligence>(
  (Ref ref) {
    return AnalyzeComplaintIntelligence(
      ref.watch(complaintIntelligenceRepositoryProvider),
    );
  },
);

final Provider<SaveComplaintIntelligence> saveComplaintIntelligenceProvider =
    Provider<SaveComplaintIntelligence>(
  (Ref ref) {
    return SaveComplaintIntelligence(
      ref.watch(complaintIntelligenceRepositoryProvider),
    );
  },
);

final Provider<UploadComplaintMedia> uploadComplaintMediaProvider =
    Provider<UploadComplaintMedia>(
  (Ref ref) {
    return UploadComplaintMedia(ref.watch(complaintMediaRepositoryProvider));
  },
);

