import 'package:janmitra_ai/src/domain/entities/issue.dart';

class IssueModel extends Issue {
  const IssueModel({
    required super.id,
    required super.title,
    required super.description,
    required super.languageCode,
  });

  factory IssueModel.fromJson(Map<String, dynamic> json) {
    return IssueModel(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      languageCode: json['languageCode'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'description': description,
      'languageCode': languageCode,
    };
  }
}
