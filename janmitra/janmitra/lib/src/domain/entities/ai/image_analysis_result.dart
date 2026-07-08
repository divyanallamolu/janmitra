import 'package:equatable/equatable.dart';

class ImageAnalysisResult extends Equatable {
  const ImageAnalysisResult({
    required this.issueType,
    required this.severity,
    required this.description,
    required this.confidence,
    this.detectedIssues = const <String>[],
  });

  final String issueType;
  final String severity;
  final String description;
  final double confidence;
  final List<String> detectedIssues;

  @override
  List<Object?> get props => <Object?>[
        issueType,
        severity,
        description,
        confidence,
        detectedIssues,
      ];
}
