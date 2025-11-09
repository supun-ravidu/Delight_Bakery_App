import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import '../models/delivery_settings.dart';
import '../models/delivery_info.dart';
import '../services/delivery_service.dart';
import '../models/cake.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'delivery_map_screen.dart';

class DeliveryOptionsScreen extends StatefulWidget {
  final Cake cake;
  final String bookingId;

  const DeliveryOptionsScreen({
    Key? key,
    required this.cake,
    required this.bookingId,
  }) : super(key: key);

  @override
  State<DeliveryOptionsScreen> createState() => _DeliveryOptionsScreenState();
}

class _DeliveryOptionsScreenState extends State<DeliveryOptionsScreen> {
  final DeliveryService _deliveryService = DeliveryService();
  DeliverySettings? _settings;
  String _selectedType = 'pickup'; // 'pickup' or 'delivery'
  bool _isLoading = true;
  Position? _currentPosition;
  String _currentAddress = '';
  double _deliveryFee = 0.0;
  double _distance = 0.0;
  bool _withinRadius = false;
  bool _isCalculating = false;
  final TextEditingController _addressController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    setState(() => _isLoading = true);
    _settings = await _deliveryService.getDeliverySettings();
    setState(() => _isLoading = false);
  }

  Future<void> _getCurrentLocation() async {
    setState(() => _isCalculating = true);
    try {
      Position? position = await _deliveryService.getCurrentLocation();
      if (position != null) {
        setState(() => _currentPosition = position);

        // Get address from coordinates
        List<Placemark> placemarks = await placemarkFromCoordinates(
          position.latitude,
          position.longitude,
        );

        if (placemarks.isNotEmpty) {
          Placemark place = placemarks[0];
          _currentAddress = '${place.street}, ${place.locality}, ${place.country}';
          _addressController.text = _currentAddress;
        }

        await _calculateDeliveryFee();
      } else {
        _showError('Unable to get location. Please enable location services.');
      }
    } catch (e) {
      _showError('Error getting location: $e');
    }
    setState(() => _isCalculating = false);
  }

  Future<void> _calculateDeliveryFee() async {
    if (_currentPosition == null) return;

    Map<String, dynamic> result = await _deliveryService.calculateDeliveryFee(
      _currentPosition!.latitude,
      _currentPosition!.longitude,
    );

    setState(() {
      _distance = result['distance'];
      _deliveryFee = result['fee'];
      _withinRadius = result['withinRadius'];
    });
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  Future<void> _confirmDeliveryOption() async {
    if (_selectedType == 'delivery') {
      if (_currentPosition == null) {
        _showError('Please select your delivery location');
        return;
      }
      if (!_withinRadius) {
        _showError('Sorry, this location is outside our delivery radius');
        return;
      }
    }

    setState(() => _isLoading = true);

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      DeliveryInfo deliveryInfo = DeliveryInfo(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        bookingId: widget.bookingId,
        deliveryType: _selectedType,
        status: 'pending',
        deliveryAddress: _selectedType == 'delivery' ? _currentAddress : null,
        latitude: _selectedType == 'delivery' ? _currentPosition?.latitude : null,
        longitude: _selectedType == 'delivery' ? _currentPosition?.longitude : null,
        deliveryFee: _selectedType == 'delivery' ? _deliveryFee : 0.0,
        distanceKm: _selectedType == 'delivery' ? _distance : null,
        estimatedDeliveryTime: _selectedType == 'delivery'
            ? _deliveryService.getEstimatedDeliveryTime(_distance)
            : null,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await _deliveryService.createDeliveryInfo(deliveryInfo);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_selectedType == 'delivery'
                ? 'Delivery option selected successfully!'
                : 'Pickup option selected successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context, deliveryInfo);
      }
    } catch (e) {
      _showError('Error: $e');
    }

    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Delivery Options'),
        backgroundColor: Colors.pink.shade400,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Cake Info Card
                  _buildCakeInfoCard(),
                  const SizedBox(height: 24),

                  // Delivery Type Selection
                  const Text(
                    'Choose Delivery Option',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),

                  // Pickup Option
                  _buildOptionCard(
                    'pickup',
                    'Pickup from Store',
                    'Collect your order from our bakery',
                    Icons.store,
                    Colors.orange,
                    _settings?.pickupEnabled ?? true,
                  ),
                  const SizedBox(height: 12),

                  // Delivery Option
                  _buildOptionCard(
                    'delivery',
                    'Home Delivery',
                    'We deliver to your doorstep',
                    Icons.delivery_dining,
                    Colors.blue,
                    _settings?.deliveryEnabled ?? true,
                  ),
                  const SizedBox(height: 24),

                  // Show details based on selection
                  if (_selectedType == 'pickup') _buildPickupDetails(),
                  if (_selectedType == 'delivery') _buildDeliveryDetails(),

                  const SizedBox(height: 24),

                  // Confirm Button
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _isLoading || _isCalculating ? null : _confirmDeliveryOption,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.pink.shade400,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: _isLoading || _isCalculating
                          ? const CircularProgressIndicator(color: Colors.white)
                          : Text(
                              'Confirm ${_selectedType == 'pickup' ? 'Pickup' : 'Delivery'}',
                              style: const TextStyle(fontSize: 18, color: Colors.white),
                            ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildCakeInfoCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.pink.shade50, Colors.orange.shade50],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.network(
              widget.cake.imageUrl,
              width: 80,
              height: 80,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) =>
                  Container(
                    width: 80,
                    height: 80,
                    color: Colors.grey.shade300,
                    child: const Icon(Icons.cake, size: 40),
                  ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.cake.name,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'LKR ${widget.cake.price.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.pink.shade600,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOptionCard(
    String type,
    String title,
    String subtitle,
    IconData icon,
    Color color,
    bool enabled,
  ) {
    bool isSelected = _selectedType == type;
    return GestureDetector(
      onTap: enabled
          ? () {
              setState(() => _selectedType = type);
              if (type == 'delivery' && _currentPosition == null) {
                _getCurrentLocation();
              }
            }
          : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.1) : Colors.white,
          border: Border.all(
            color: isSelected ? color : Colors.grey.shade300,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: color.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ]
              : [],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 32),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: isSelected ? color : Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              Icon(Icons.check_circle, color: color, size: 28),
          ],
        ),
      ),
    );
  }

  Widget _buildPickupDetails() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.orange.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.orange.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.info_outline, color: Colors.orange.shade700),
              const SizedBox(width: 8),
              const Text(
                'Pickup Instructions',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildInfoRow(Icons.store, 'Location', _settings?.bakeryAddress ?? ''),
          _buildInfoRow(Icons.phone, 'Phone', _settings?.bakeryPhone ?? ''),
          _buildInfoRow(Icons.access_time, 'Hours',
              '${_settings?.openingTime ?? ''} - ${_settings?.closingTime ?? ''}'),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              _settings?.pickupInstructions ?? '',
              style: TextStyle(fontSize: 14, color: Colors.grey.shade700),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => DeliveryMapScreen(
                      bakeryLat: _settings?.bakeryLatitude ?? 6.9271,
                      bakeryLon: _settings?.bakeryLongitude ?? 79.8612,
                      bakeryName: _settings?.bakeryName ?? 'Delight Bakery',
                      bakeryAddress: _settings?.bakeryAddress ?? '',
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.map),
              label: const Text('View on Map'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDeliveryDetails() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.blue.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.location_on, color: Colors.blue.shade700),
              const SizedBox(width: 8),
              const Text(
                'Delivery Details',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Address Input
          TextField(
            controller: _addressController,
            decoration: InputDecoration(
              labelText: 'Delivery Address',
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              prefixIcon: const Icon(Icons.home),
            ),
            maxLines: 2,
            readOnly: true,
          ),
          const SizedBox(height: 12),

          // Get Location Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _isCalculating ? null : _getCurrentLocation,
              icon: _isCalculating
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.my_location),
              label: Text(_isCalculating ? 'Getting Location...' : 'Use Current Location'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue.shade600,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),

          if (_currentPosition != null) ...[
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 12),
            _buildDeliveryInfo(
              'Distance',
              '${_distance.toStringAsFixed(2)} km',
              Icons.straighten,
            ),
            _buildDeliveryInfo(
              'Delivery Fee',
              'LKR ${_deliveryFee.toStringAsFixed(2)}',
              Icons.payments,
            ),
            _buildDeliveryInfo(
              'Status',
              _withinRadius ? 'Within delivery area ✓' : 'Outside delivery area ✗',
              Icons.info,
              color: _withinRadius ? Colors.green : Colors.red,
            ),

            if (_withinRadius && widget.cake.price >= (_settings?.freeDeliveryAbove ?? 5000)) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green.shade100,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.green.shade300),
                ),
                child: Row(
                  children: [
                    Icon(Icons.celebration, color: Colors.green.shade700),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'Free Delivery! (Order above minimum)',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey.shade600),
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
                  ),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDeliveryInfo(String label, String value, IconData icon,
      {Color? color}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 20, color: color ?? Colors.grey.shade600),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade700,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: color ?? Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _addressController.dispose();
    super.dispose();
  }
}

