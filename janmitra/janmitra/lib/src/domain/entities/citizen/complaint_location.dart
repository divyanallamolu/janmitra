import 'package:equatable/equatable.dart';

class ComplaintLocation extends Equatable {
  const ComplaintLocation({
    this.latitude,
    this.longitude,
    this.address = '',
    this.village = '',
    this.district = '',
    this.state = '',
  });

  final double? latitude;
  final double? longitude;
  final String address;
  final String village;
  final String district;
  final String state;

  bool get hasCoordinates => latitude != null && longitude != null;

  ComplaintLocation copyWith({
    double? latitude,
    double? longitude,
    String? address,
    String? village,
    String? district,
    String? state,
  }) {
    return ComplaintLocation(
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      address: address ?? this.address,
      village: village ?? this.village,
      district: district ?? this.district,
      state: state ?? this.state,
    );
  }

  @override
  List<Object?> get props => <Object?>[
        latitude,
        longitude,
        address,
        village,
        district,
        state,
      ];
}
