import 'package:janmitra_ai/src/domain/entities/ai/image_analysis_result.dart';

class ImageAnalysisResultModel extends ImageAnalysisResult {
  const ImageAnalysisResultModel({
    required super.issueType,
    required super.severity,
    required super.description,
    required super.confidence,
    super.detectedIssues,
  });

  factory ImageAnalysisResultModel.fromJson(Map<String, dynamic> json) {
    return ImageAnalysisResultModel(
      issueType: json['issueType'] as String? ?? 'Other',
      severity: json['severity'] as String? ?? 'Medium',
      description: json['description'] as String? ?? '',
      confidence: (json['confidence'] as num?)?.toDouble() ?? 0,
      detectedIssues: (json['detectedIssues'] as List<dynamic>?)
              ?.map((dynamic item) => item.toString())
              .toList() ??
          const <String>[],
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'issueType': issueType,
      'severity': severity,
      'description': description,
      'confidence': confidence,
      'detectedIssues': detectedIssues,
    };
  }
}
