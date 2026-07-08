import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:janmitra_ai/src/presentation/providers/dataset_providers.dart';
import 'package:janmitra_ai/src/core/utils/error_handler.dart';
import 'package:janmitra_ai/src/presentation/widgets/common/glass_card.dart';

class MpMapView extends ConsumerStatefulWidget {
  const MpMapView({super.key});

  @override
  ConsumerState<MpMapView> createState() => _MpMapViewState();
}

class _MpMapViewState extends ConsumerState<MpMapView> {
  final Completer<GoogleMapController> _controller = Completer<GoogleMapController>();
  static const CameraPosition _initialPosition = CameraPosition(
    target: LatLng(15.9129, 79.7400), // Defaulting to AP Center
    zoom: 6.0,
  );
  bool _hasMapError = false;

  @override
  Widget build(BuildContext context) {
    final complaintsAsync = ref.watch(complaintsMapProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Priority Hotspots'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      extendBodyBehindAppBar: true,
      body: complaintsAsync.when(
        data: (complaints) => _buildMap(complaints),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.redAccent),
              const SizedBox(height: 16),
              Text(ErrorHandler.getFriendlyMessage(err), textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPlaceholderMap() {
    return Container(
      color: Colors.grey[200],
      child: const Center(
        child: GlassCard(
          child: Padding(
            padding: EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.location_off, size: 64, color: Colors.grey),
                SizedBox(height: 16),
                Text('Interactive Map Unavailable', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                SizedBox(height: 8),
                Text('Google Maps API Key is missing or invalid.', style: TextStyle(color: Colors.grey)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMap(List<dynamic> complaints) {
    if (_hasMapError) {
      return _buildPlaceholderMap();
    }
    final Set<Marker> markers = {};
    
    for (final complaint in complaints) {
      if (complaint.latitude != 0.0 && complaint.longitude != 0.0) {
        final priority = complaint.aiPriorityScore;
        
        // Color mapping: Red > 80, Orange > 50, Yellow > 30, Green otherwise
        double hue = BitmapDescriptor.hueGreen;
        if (priority >= 80) {
          hue = BitmapDescriptor.hueRed;
        } else if (priority >= 50) {
          hue = BitmapDescriptor.hueOrange;
        } else if (priority >= 30) {
          hue = BitmapDescriptor.hueYellow;
        }
        
        markers.add(
          Marker(
            markerId: MarkerId(complaint.complaintId),
            position: LatLng(complaint.latitude, complaint.longitude),
            icon: BitmapDescriptor.defaultMarkerWithHue(hue),
            infoWindow: InfoWindow(
              title: complaint.category,
              snippet: 'Priority: \$priority\n\${complaint.recommendedProject}',
            ),
          ),
        );
      }
    }

    return GoogleMap(
      mapType: MapType.normal,
      initialCameraPosition: _initialPosition,
      markers: markers,
      onMapCreated: (GoogleMapController controller) {
        try {
          if (!_controller.isCompleted) {
            _controller.complete(controller);
          }
          
          if (markers.isNotEmpty) {
            _fitMarkers(controller, markers);
          }
        } catch (e) {
          setState(() {
            _hasMapError = true;
          });
        }
      },
    );
  }

  void _fitMarkers(GoogleMapController controller, Set<Marker> markers) {
    if (markers.isEmpty) return;
    
    double minLat = markers.first.position.latitude;
    double maxLat = markers.first.position.latitude;
    double minLng = markers.first.position.longitude;
    double maxLng = markers.first.position.longitude;
    
    for (final m in markers) {
      if (m.position.latitude < minLat) minLat = m.position.latitude;
      if (m.position.latitude > maxLat) maxLat = m.position.latitude;
      if (m.position.longitude < minLng) minLng = m.position.longitude;
      if (m.position.longitude > maxLng) maxLng = m.position.longitude;
    }
    
    controller.animateCamera(CameraUpdate.newLatLngBounds(
      LatLngBounds(
        southwest: LatLng(minLat, minLng),
        northeast: LatLng(maxLat, maxLng),
      ),
      50.0,
    ));
  }
}
