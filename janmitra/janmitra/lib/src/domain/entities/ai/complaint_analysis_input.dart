import 'package:equatable/equatable.dart';
import 'package:janmitra_ai/src/domain/entities/ai/contextual_datasets.dart';
import 'package:janmitra_ai/src/domain/entities/citizen/complaint_location.dart';

class ComplaintAnalysisInput extends Equatable {
  const ComplaintAnalysisInput({
    required this.complaintId,
    required this.languageCode,
    required this.location,
    this.text,
    this.transcript,
    this.imageUrl,
    this.audioUrl,
    this.contextualDatasets,
  });

  final String complaintId;
  final String languageCode;
  final ComplaintLocation location;
  final String? text;
  final String? transcript;
  final String? imageUrl;
  final String? audioUrl;
  final ContextualDatasets? contextualDatasets;

  bool get hasVoice => (transcript?.isNotEmpty ?? false) || (audioUrl?.isNotEmpty ?? false);
  bool get hasText => text?.trim().isNotEmpty ?? false;
  bool get hasImage => imageUrl?.isNotEmpty ?? false;

  @override
  List<Object?> get props => <Object?>[
        complaintId,
        languageCode,
        location,
        text,
        transcript,
        imageUrl,
        audioUrl,
        contextualDatasets,
      ];
}
