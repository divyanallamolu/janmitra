import 'package:janmitra_ai/src/domain/entities/citizen/complaint_location.dart';

class ComplaintLocationModel extends ComplaintLocation {
  const ComplaintLocationModel({
    super.latitude,
    super.longitude,
    super.address,
    super.village,
    super.district,
    super.state,
  });

  factory ComplaintLocationModel.fromJson(Map<String, dynamic> json) {
    return ComplaintLocationModel(
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      address: json['address'] as String? ?? '',
      village: json['village'] as String? ?? '',
      district: json['district'] as String? ?? '',
      state: json['state'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'latitude': latitude,
      'longitude': longitude,
      'address': address,
      'village': village,
      'district': district,
      'state': state,
    };
  }
}
