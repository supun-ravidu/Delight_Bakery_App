import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

class DeliveryMapScreen extends StatefulWidget {
  final double bakeryLat;
  final double bakeryLon;
  final String bakeryName;
  final String bakeryAddress;
  final double? userLat;
  final double? userLon;
  final double? driverLat;
  final double? driverLon;

  const DeliveryMapScreen({
    Key? key,
    required this.bakeryLat,
    required this.bakeryLon,
    required this.bakeryName,
    required this.bakeryAddress,
    this.userLat,
    this.userLon,
    this.driverLat,
    this.driverLon,
  }) : super(key: key);

  @override
  State<DeliveryMapScreen> createState() => _DeliveryMapScreenState();
}

class _DeliveryMapScreenState extends State<DeliveryMapScreen> {
  GoogleMapController? _mapController;
  Set<Marker> _markers = {};
  Set<Circle> _circles = {};

  @override
  void initState() {
    super.initState();
    _setupMarkers();
  }

  void _setupMarkers() {
    // Bakery marker
    _markers.add(
      Marker(
        markerId: const MarkerId('bakery'),
        position: LatLng(widget.bakeryLat, widget.bakeryLon),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange),
        infoWindow: InfoWindow(
          title: widget.bakeryName,
          snippet: widget.bakeryAddress,
        ),
      ),
    );

    // Delivery radius circle (10km)
    _circles.add(
      Circle(
        circleId: const CircleId('deliveryRadius'),
        center: LatLng(widget.bakeryLat, widget.bakeryLon),
        radius: 10000, // 10km in meters
        fillColor: Colors.blue.withOpacity(0.1),
        strokeColor: Colors.blue,
        strokeWidth: 2,
      ),
    );

    // User location marker
    if (widget.userLat != null && widget.userLon != null) {
      _markers.add(
        Marker(
          markerId: const MarkerId('user'),
          position: LatLng(widget.userLat!, widget.userLon!),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
          infoWindow: const InfoWindow(
            title: 'Your Location',
            snippet: 'Delivery destination',
          ),
        ),
      );
    }

    // Driver location marker
    if (widget.driverLat != null && widget.driverLon != null) {
      _markers.add(
        Marker(
          markerId: const MarkerId('driver'),
          position: LatLng(widget.driverLat!, widget.driverLon!),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
          infoWindow: const InfoWindow(
            title: 'Delivery Driver',
            snippet: 'On the way',
          ),
        ),
      );
    }
  }

  Future<void> _openInGoogleMaps() async {
    final url = 'https://www.google.com/maps/search/?api=1&query=${widget.bakeryLat},${widget.bakeryLon}';
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open Google Maps')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Location Map'),
        backgroundColor: Colors.pink.shade400,
        actions: [
          IconButton(
            icon: const Icon(Icons.directions),
            onPressed: _openInGoogleMaps,
            tooltip: 'Open in Google Maps',
          ),
        ],
      ),
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: CameraPosition(
              target: LatLng(widget.bakeryLat, widget.bakeryLon),
              zoom: 12,
            ),
            markers: _markers,
            circles: _circles,
            myLocationEnabled: true,
            myLocationButtonEnabled: true,
            mapType: MapType.normal,
            onMapCreated: (controller) {
              _mapController = controller;
            },
          ),

          // Legend at bottom
          Positioned(
            bottom: 16,
            left: 16,
            right: 16,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildLegendItem(Icons.location_on, 'Bakery Location', Colors.orange),
                  if (widget.userLat != null)
                    _buildLegendItem(Icons.home, 'Your Location', Colors.green),
                  if (widget.driverLat != null)
                    _buildLegendItem(Icons.delivery_dining, 'Driver', Colors.blue),
                  const SizedBox(height: 8),
                  const Text(
                    '🔵 Blue circle = 10km delivery radius',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegendItem(IconData icon, String label, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }
}

