import 'package:equatable/equatable.dart';

class Issue extends Equatable {
  const Issue({
    required this.id,
    required this.title,
    required this.description,
    required this.languageCode,
  });

  final String id;
  final String title;
  final String description;
  final String languageCode;

  @override
  List<Object?> get props => <Object?>[id, title, description, languageCode];
}
