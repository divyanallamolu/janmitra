import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:janmitra_ai/src/data/datasources/local/location_datasource.dart';
import 'package:janmitra_ai/src/data/datasources/local/media_datasource.dart';
import 'package:janmitra_ai/src/data/datasources/local/voice_recording_datasource.dart';
import 'package:janmitra_ai/src/data/repositories/citizen/ai_processing_repository_impl.dart';
import 'package:janmitra_ai/src/data/repositories/citizen/complaint_repository_impl.dart';
import 'package:janmitra_ai/src/data/repositories/citizen/location_repository_impl.dart';
import 'package:janmitra_ai/src/data/repositories/citizen/media_repository_impl.dart';
import 'package:janmitra_ai/src/data/repositories/citizen/voice_recording_repository_impl.dart';
import 'package:janmitra_ai/src/domain/entities/citizen/citizen_dashboard_stats.dart';
import 'package:janmitra_ai/src/domain/repositories/citizen/ai_processing_repository.dart';
import 'package:janmitra_ai/src/domain/repositories/citizen/complaint_repository.dart';
import 'package:janmitra_ai/src/domain/repositories/citizen/location_repository.dart';
import 'package:janmitra_ai/src/domain/repositories/citizen/media_repository.dart';
import 'package:janmitra_ai/src/domain/repositories/citizen/voice_recording_repository.dart';
import 'package:janmitra_ai/src/domain/usecases/citizen/get_citizen_dashboard.dart';
import 'package:janmitra_ai/src/domain/usecases/citizen/get_current_location.dart';
import 'package:janmitra_ai/src/domain/usecases/citizen/process_complaint_with_ai.dart';
import 'package:janmitra_ai/src/domain/usecases/citizen/submit_complaint.dart';
import 'package:janmitra_ai/src/presentation/providers/ai/ai_intelligence_providers.dart';
import 'package:janmitra_ai/src/presentation/providers/app_providers.dart';
import 'package:record/record.dart';

final Provider<LocationDataSource> locationDataSourceProvider =
    Provider<LocationDataSource>(
  (Ref ref) => LocationDataSource(),
);

final Provider<MediaDataSource> mediaDataSourceProvider = Provider<MediaDataSource>(
  (Ref ref) => MediaDataSource(ImagePicker()),
);

final Provider<AudioRecorder> audioRecorderProvider = Provider<AudioRecorder>(
  (Ref ref) => AudioRecorder(),
);

final Provider<VoiceRecordingDataSource> voiceRecordingDataSourceProvider =
    Provider<VoiceRecordingDataSource>(
  (Ref ref) {
  final VoiceRecordingDataSource dataSource =
      VoiceRecordingDataSource(ref.watch(audioRecorderProvider));
  ref.onDispose(dataSource.dispose);
  return dataSource;
});

final Provider<ComplaintRepository> complaintRepositoryProvider =
    Provider<ComplaintRepository>(
  (Ref ref) {
    return ComplaintRepositoryImpl(ref.watch(firestoreComplaintDataSourceProvider));
  },
);

final Provider<LocationRepository> locationRepositoryProvider =
    Provider<LocationRepository>(
  (Ref ref) {
    return LocationRepositoryImpl(ref.watch(locationDataSourceProvider));
  },
);

final Provider<MediaRepository> mediaRepositoryProvider = Provider<MediaRepository>(
  (Ref ref) {
    return MediaRepositoryImpl(ref.watch(mediaDataSourceProvider));
  },
);

final Provider<VoiceRecordingRepository> voiceRecordingRepositoryProvider =
    Provider<VoiceRecordingRepository>(
  (Ref ref) {
    return VoiceRecordingRepositoryImpl(ref.watch(voiceRecordingDataSourceProvider));
  },
);

final Provider<AiProcessingRepository> aiProcessingRepositoryProvider =
    Provider<AiProcessingRepository>(
  (Ref ref) {
    return AiProcessingRepositoryImpl(
      ref.watch(complaintMediaRepositoryProvider),
      ref.watch(complaintIntelligenceRepositoryProvider),
    );
  },
);

final Provider<GetCitizenDashboard> getCitizenDashboardProvider =
    Provider<GetCitizenDashboard>(
  (Ref ref) {
    return GetCitizenDashboard(ref.watch(complaintRepositoryProvider));
  },
);

final Provider<SubmitComplaint> submitComplaintProvider = Provider<SubmitComplaint>(
  (Ref ref) {
    return SubmitComplaint(ref.watch(complaintRepositoryProvider));
  },
);

final Provider<GetCurrentLocation> getCurrentLocationProvider =
    Provider<GetCurrentLocation>(
  (Ref ref) {
    return GetCurrentLocation(ref.watch(locationRepositoryProvider));
  },
);

final Provider<ProcessComplaintWithAi> processComplaintWithAiProvider =
    Provider<ProcessComplaintWithAi>(
  (Ref ref) {
    return ProcessComplaintWithAi(ref.watch(aiProcessingRepositoryProvider));
  },
);

final StreamProvider<CitizenDashboardStats> citizenDashboardProvider =
    StreamProvider<CitizenDashboardStats>(
  (Ref ref) async* {
    final ComplaintRepository repository = ref.watch(complaintRepositoryProvider);
    await for (final List<dynamic> _ in repository.watchComplaints()) {
      yield await repository.getDashboardStats();
    }
  },
);

