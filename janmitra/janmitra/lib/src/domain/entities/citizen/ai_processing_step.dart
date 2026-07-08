import 'package:equatable/equatable.dart';

enum AiProcessingStepType {
  detectingLanguage,
  transcribingVoice,
  analyzingImage,
  findingDuplicates,
  calculatingSeverity,
  preparingSummary,
  uploadingToFirebase,
}

enum AiStepStatus {
  pending,
  active,
  completed,
  failed,
}

class AiProcessingStep extends Equatable {
  const AiProcessingStep({
    required this.type,
    required this.status,
  });

  final AiProcessingStepType type;
  final AiStepStatus status;

  AiProcessingStep copyWith({
    AiProcessingStepType? type,
    AiStepStatus? status,
  }) {
    return AiProcessingStep(
      type: type ?? this.type,
      status: status ?? this.status,
    );
  }

  @override
  List<Object?> get props => <Object?>[type, status];
}
