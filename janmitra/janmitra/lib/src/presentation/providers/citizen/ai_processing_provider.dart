import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:janmitra_ai/src/domain/entities/citizen/ai_processing_step.dart';
import 'package:janmitra_ai/src/domain/entities/citizen/complaint.dart';
import 'package:janmitra_ai/src/presentation/providers/citizen/citizen_providers.dart';

final StateProvider<Complaint?> pendingComplaintProvider =
    StateProvider<Complaint?>((Ref ref) => null);

final StreamProviderFamily<List<AiProcessingStep>, Complaint>
    aiProcessingStepsProvider = StreamProvider.family<List<AiProcessingStep>, Complaint>(
  (Ref ref, Complaint complaint) {
    return ref.watch(processComplaintWithAiProvider).call(complaint);
  },
);

