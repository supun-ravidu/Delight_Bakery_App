import 'package:flutter/material.dart';
import '../services/delivery_service.dart';
import '../models/delivery_settings.dart';
import 'package:url_launcher/url_launcher.dart';

class BakeryLocationScreen extends StatefulWidget {
  const BakeryLocationScreen({Key? key}) : super(key: key);

  @override
  State<BakeryLocationScreen> createState() => _BakeryLocationScreenState();
}

class _BakeryLocationScreenState extends State<BakeryLocationScreen> {
  final DeliveryService _deliveryService = DeliveryService();
  DeliverySettings? _settings;
  bool _isLoading = true;

  // Delight Bakers Kandy coordinates
  final double _bakeryLat = 7.293166;
  final double _bakeryLon = 80.636761;

  // Your Google Maps URL
  final String _googleMapsUrl = 'https://maps.app.goo.gl/MzRtsrB1MJw8b3K28';

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    _settings = await _deliveryService.getDeliverySettings();
    setState(() => _isLoading = false);
  }

  Future<void> _openInGoogleMaps() async {
    // Open your Google Maps link directly
    if (await canLaunchUrl(Uri.parse(_googleMapsUrl))) {
      await launchUrl(Uri.parse(_googleMapsUrl), mode: LaunchMode.externalApplication);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open Google Maps')),
        );
      }
    }
  }

  Future<void> _callBakery() async {
    if (_settings == null) return;
    final url = 'tel:${_settings!.bakeryPhone}';
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    }
  }

  Future<void> _getDirections() async {
    // Open Google Maps with directions to Delight Bakers Kandy
    final url = 'https://www.google.com/maps/dir/?api=1&destination=$_bakeryLat,$_bakeryLon';
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Bakery Location',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: Colors.pink.shade400,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.directions),
            onPressed: _getDirections,
            tooltip: 'Get Directions',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Column(
                children: [
                  // Static Google Map Image (clickable)
                  GestureDetector(
                    onTap: _openInGoogleMaps,
                    child: Container(
                      height: 350,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Stack(
                        children: [
                          // Static map image from Google Maps
                          Image.network(
                            'https://maps.googleapis.com/maps/api/staticmap?center=$_bakeryLat,$_bakeryLon&zoom=15&size=600x350&markers=color:red%7Clabel:D%7C$_bakeryLat,$_bakeryLon&key=AIzaSyBrN5VaWoa98J1xJeGkhWCuh4ELMAiLfqs',
                            width: double.infinity,
                            height: 350,
                            fit: BoxFit.cover,
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) return child;
                              return Center(
                                child: CircularProgressIndicator(
                                  value: loadingProgress.expectedTotalBytes != null
                                      ? loadingProgress.cumulativeBytesLoaded /
                                          loadingProgress.expectedTotalBytes!
                                      : null,
                                ),
                              );
                            },
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                color: Colors.grey.shade300,
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.map, size: 64, color: Colors.grey.shade600),
                                    const SizedBox(height: 16),
                                    Text(
                                      'Delight Bakers Kandy',
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.grey.shade700,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      'Lat: $_bakeryLat, Lon: $_bakeryLon',
                                      style: TextStyle(color: Colors.grey.shade600),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),

                          // Overlay showing it's clickable
                          Positioned(
                            bottom: 16,
                            left: 16,
                            right: 16,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.7),
                                borderRadius: BorderRadius.circular(25),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.touch_app, color: Colors.white, size: 20),
                                  const SizedBox(width: 8),
                                  const Text(
                                    'Tap to open in Google Maps',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Bakery Information Card
                  Container(
                    margin: const EdgeInsets.all(16),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.2),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Bakery Name
                        Row(
                          children: [
                            Icon(Icons.store, color: Colors.pink.shade400, size: 28),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                _settings?.bakeryName ?? 'Delight Bakers Kandy',
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),

                        // Address
                        _buildInfoRow(
                          Icons.location_on,
                          'Address',
                          _settings?.bakeryAddress ?? 'Kandy, Sri Lanka',
                          Colors.red,
                        ),
                        const SizedBox(height: 16),

                        // Phone
                        _buildInfoRow(
                          Icons.phone,
                          'Phone',
                          _settings?.bakeryPhone ?? '+94 77 123 4567',
                          Colors.green,
                        ),
                        const SizedBox(height: 16),

                        // Hours
                        _buildInfoRow(
                          Icons.access_time,
                          'Business Hours',
                          '${_settings?.openingTime ?? '09:00 AM'} - ${_settings?.closingTime ?? '08:00 PM'}',
                          Colors.blue,
                        ),
                        const SizedBox(height: 16),

                        // Coordinates (for reference)
                        _buildInfoRow(
                          Icons.my_location,
                          'Coordinates',
                          '$_bakeryLat, $_bakeryLon',
                          Colors.orange,
                        ),
                      ],
                    ),
                  ),

                  // Pickup Instructions Card
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.pink.shade50, Colors.orange.shade50],
                      ),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.pink.shade200),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.info_outline, color: Colors.pink.shade600),
                            const SizedBox(width: 8),
                            Text(
                              'Pickup Instructions',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.pink.shade700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _settings?.pickupInstructions ??
                          '📍 Visit our store at Delight Bakers Kandy\n\n'
                          '⏰ Pickup Hours: 9:00 AM - 8:00 PM\n\n'
                          '✅ Show your order ID at the counter\n\n'
                          '🅿️ Free parking available\n\n'
                          '📞 Call us if you need help',
                          style: TextStyle(
                            fontSize: 14,
                            height: 1.5,
                            color: Colors.grey.shade700,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Action Buttons
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      children: [
                        // Get Directions Button
                        SizedBox(
                          width: double.infinity,
                          height: 56,
                          child: ElevatedButton.icon(
                            onPressed: _getDirections,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue.shade600,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            icon: const Icon(Icons.directions, size: 24),
                            label: const Text(
                              'Get Directions',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Call Bakery Button
                        SizedBox(
                          width: double.infinity,
                          height: 56,
                          child: ElevatedButton.icon(
                            onPressed: _callBakery,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green.shade600,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            icon: const Icon(Icons.phone, size: 24),
                            label: const Text(
                              'Call Bakery',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Open in Google Maps Button
                        SizedBox(
                          width: double.infinity,
                          height: 56,
                          child: OutlinedButton.icon(
                            onPressed: _openInGoogleMaps,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.pink.shade600,
                              side: BorderSide(color: Colors.pink.shade600, width: 2),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            icon: const Icon(Icons.map, size: 24),
                            label: const Text(
                              'Open in Google Maps',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 30),
                ],
              ),
            ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value, Color color) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
