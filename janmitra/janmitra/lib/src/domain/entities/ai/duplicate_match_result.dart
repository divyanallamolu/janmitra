import 'package:equatable/equatable.dart';

class DuplicateMatchResult extends Equatable {
  const DuplicateMatchResult({
    this.duplicateCluster,
    this.similarityScore = 0,
    this.isDuplicate = false,
  });

  final String? duplicateCluster;
  final double similarityScore;
  final bool isDuplicate;

  @override
  List<Object?> get props => <Object?>[duplicateCluster, similarityScore, isDuplicate];
}
