import 'package:equatable/equatable.dart';

/// Optional public datasets for future enrichment of AI priority scoring.
/// Not used in current pipeline — architecture placeholder only.
class ContextualDatasets extends Equatable {
  const ContextualDatasets({
    this.population,
    this.hospitals,
    this.schools,
    this.roads,
    this.demographics,
    this.publicInfrastructure,
    this.historicalComplaints,
  });

  final Map<String, dynamic>? population;
  final Map<String, dynamic>? hospitals;
  final Map<String, dynamic>? schools;
  final Map<String, dynamic>? roads;
  final Map<String, dynamic>? demographics;
  final Map<String, dynamic>? publicInfrastructure;
  final List<Map<String, dynamic>>? historicalComplaints;

  bool get hasAny =>
      population != null ||
      hospitals != null ||
      schools != null ||
      roads != null ||
      demographics != null ||
      publicInfrastructure != null ||
      (historicalComplaints != null && historicalComplaints!.isNotEmpty);

  @override
  List<Object?> get props => <Object?>[
        population,
        hospitals,
        schools,
        roads,
        demographics,
        publicInfrastructure,
        historicalComplaints,
      ];
}
