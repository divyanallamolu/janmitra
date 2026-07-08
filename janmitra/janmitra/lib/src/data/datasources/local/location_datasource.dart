import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:janmitra_ai/src/data/models/citizen/complaint_location_model.dart';

class LocationDataSource {
  Future<ComplaintLocationModel> getCurrentLocation() async {
    final bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception('GPS is disabled. Please enable location services to proceed.');
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('We need your location to accurately route your complaint. Please try again.');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception('Location access is disabled. Please enter your village and district manually below.');
    }

    final Position position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
      ),
    );

    String address = '';
    String village = '';
    String district = '';
    String state = '';

    try {
      final List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (placemarks.isNotEmpty) {
        final Placemark place = placemarks.first;
        address = _joinNonEmpty(<String?>[
          place.street,
          place.subLocality,
          place.locality,
        ]);
        village = place.subLocality ?? place.locality ?? '';
        district = place.subAdministrativeArea ?? place.locality ?? '';
        state = place.administrativeArea ?? '';
      }
    } catch (_) {
      address = '${position.latitude.toStringAsFixed(4)}, '
          '${position.longitude.toStringAsFixed(4)}';
    }

    return ComplaintLocationModel(
      latitude: position.latitude,
      longitude: position.longitude,
      address: address,
      village: village,
      district: district,
      state: state,
    );
  }

  String _joinNonEmpty(List<String?> parts) {
    return parts.where((String? part) => part != null && part.isNotEmpty).join(', ');
  }
}
