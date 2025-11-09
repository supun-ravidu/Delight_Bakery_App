import 'package:flutter/material.dart';
import '../models/delivery_settings.dart';
import '../services/delivery_service.dart';
import 'delivery_map_screen.dart';

class DeliverySettingsScreen extends StatefulWidget {
  const DeliverySettingsScreen({Key? key}) : super(key: key);

  @override
  State<DeliverySettingsScreen> createState() => _DeliverySettingsScreenState();
}

class _DeliverySettingsScreenState extends State<DeliverySettingsScreen> {
  final DeliveryService _deliveryService = DeliveryService();
  final _formKey = GlobalKey<FormState>();

  bool _isLoading = true;
  bool _isSaving = false;

  final TextEditingController _bakeryNameController = TextEditingController();
  final TextEditingController _bakeryAddressController = TextEditingController();
  final TextEditingController _bakeryPhoneController = TextEditingController();
  final TextEditingController _pickupInstructionsController = TextEditingController();
  final TextEditingController _deliveryRadiusController = TextEditingController();
  final TextEditingController _baseFeeController = TextEditingController();
  final TextEditingController _perKmFeeController = TextEditingController();
  final TextEditingController _freeDeliveryAboveController = TextEditingController();
  final TextEditingController _openingTimeController = TextEditingController();
  final TextEditingController _closingTimeController = TextEditingController();
  final TextEditingController _latitudeController = TextEditingController();
  final TextEditingController _longitudeController = TextEditingController();

  bool _deliveryEnabled = true;
  bool _pickupEnabled = true;
  List<String> _closedDays = [];

  DeliverySettings? _currentSettings;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    setState(() => _isLoading = true);
    _currentSettings = await _deliveryService.getDeliverySettings();

    _bakeryNameController.text = _currentSettings!.bakeryName;
    _bakeryAddressController.text = _currentSettings!.bakeryAddress;
    _bakeryPhoneController.text = _currentSettings!.bakeryPhone;
    _pickupInstructionsController.text = _currentSettings!.pickupInstructions;
    _deliveryRadiusController.text = _currentSettings!.deliveryRadiusKm.toString();
    _baseFeeController.text = _currentSettings!.baseFee.toString();
    _perKmFeeController.text = _currentSettings!.perKmFee.toString();
    _freeDeliveryAboveController.text = _currentSettings!.freeDeliveryAbove.toString();
    _openingTimeController.text = _currentSettings!.openingTime;
    _closingTimeController.text = _currentSettings!.closingTime;
    _latitudeController.text = _currentSettings!.bakeryLatitude.toString();
    _longitudeController.text = _currentSettings!.bakeryLongitude.toString();
    _deliveryEnabled = _currentSettings!.deliveryEnabled;
    _pickupEnabled = _currentSettings!.pickupEnabled;
    _closedDays = List.from(_currentSettings!.closedDays);

    setState(() => _isLoading = false);
  }

  Future<void> _saveSettings() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      DeliverySettings newSettings = DeliverySettings(
        id: 'default',
        bakeryName: _bakeryNameController.text.trim(),
        bakeryAddress: _bakeryAddressController.text.trim(),
        bakeryLatitude: double.parse(_latitudeController.text.trim()),
        bakeryLongitude: double.parse(_longitudeController.text.trim()),
        bakeryPhone: _bakeryPhoneController.text.trim(),
        pickupInstructions: _pickupInstructionsController.text.trim(),
        deliveryRadiusKm: double.parse(_deliveryRadiusController.text.trim()),
        baseFee: double.parse(_baseFeeController.text.trim()),
        perKmFee: double.parse(_perKmFeeController.text.trim()),
        freeDeliveryAbove: double.parse(_freeDeliveryAboveController.text.trim()),
        openingTime: _openingTimeController.text.trim(),
        closingTime: _closingTimeController.text.trim(),
        closedDays: _closedDays,
        deliveryEnabled: _deliveryEnabled,
        pickupEnabled: _pickupEnabled,
        updatedAt: DateTime.now(),
      );

      await _deliveryService.updateDeliverySettings(newSettings);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Delivery settings saved successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving settings: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }

    setState(() => _isSaving = false);
  }

  void _toggleClosedDay(String day) {
    setState(() {
      if (_closedDays.contains(day)) {
        _closedDays.remove(day);
      } else {
        _closedDays.add(day);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Delivery Settings'),
        backgroundColor: Colors.teal.shade400,
        actions: [
          if (!_isLoading)
            IconButton(
              icon: const Icon(Icons.map),
              onPressed: () {
                if (_currentSettings != null) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => DeliveryMapScreen(
                        bakeryLat: _currentSettings!.bakeryLatitude,
                        bakeryLon: _currentSettings!.bakeryLongitude,
                        bakeryName: _currentSettings!.bakeryName,
                        bakeryAddress: _currentSettings!.bakeryAddress,
                      ),
                    ),
                  );
                }
              },
              tooltip: 'Preview on Map',
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Bakery Information Section
                    _buildSectionHeader('Bakery Information', Icons.store),
                    _buildTextField(
                      controller: _bakeryNameController,
                      label: 'Bakery Name',
                      icon: Icons.business,
                    ),
                    _buildTextField(
                      controller: _bakeryAddressController,
                      label: 'Address',
                      icon: Icons.location_on,
                      maxLines: 2,
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: _buildTextField(
                            controller: _latitudeController,
                            label: 'Latitude',
                            icon: Icons.map,
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildTextField(
                            controller: _longitudeController,
                            label: 'Longitude',
                            icon: Icons.map,
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ],
                    ),
                    _buildTextField(
                      controller: _bakeryPhoneController,
                      label: 'Phone Number',
                      icon: Icons.phone,
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: 24),

                    // Business Hours Section
                    _buildSectionHeader('Business Hours', Icons.access_time),
                    Row(
                      children: [
                        Expanded(
                          child: _buildTextField(
                            controller: _openingTimeController,
                            label: 'Opening Time',
                            icon: Icons.wb_sunny,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildTextField(
                            controller: _closingTimeController,
                            label: 'Closing Time',
                            icon: Icons.nightlight,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Closed Days',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']
                          .map((day) => FilterChip(
                                label: Text(day),
                                selected: _closedDays.contains(day),
                                onSelected: (selected) => _toggleClosedDay(day),
                                selectedColor: Colors.red.shade200,
                              ))
                          .toList(),
                    ),
                    const SizedBox(height: 24),

                    // Delivery Settings Section
                    _buildSectionHeader('Delivery Configuration', Icons.delivery_dining),
                    SwitchListTile(
                      title: const Text('Enable Delivery'),
                      subtitle: const Text('Allow customers to order delivery'),
                      value: _deliveryEnabled,
                      onChanged: (value) => setState(() => _deliveryEnabled = value),
                      activeColor: Colors.green,
                    ),
                    _buildTextField(
                      controller: _deliveryRadiusController,
                      label: 'Delivery Radius (km)',
                      icon: Icons.radio_button_checked,
                      keyboardType: TextInputType.number,
                    ),
                    _buildTextField(
                      controller: _baseFeeController,
                      label: 'Base Delivery Fee (LKR)',
                      icon: Icons.payments,
                      keyboardType: TextInputType.number,
                    ),
                    _buildTextField(
                      controller: _perKmFeeController,
                      label: 'Fee per KM (LKR)',
                      icon: Icons.attach_money,
                      keyboardType: TextInputType.number,
                    ),
                    _buildTextField(
                      controller: _freeDeliveryAboveController,
                      label: 'Free Delivery Above (LKR)',
                      icon: Icons.local_offer,
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 24),

                    // Pickup Settings Section
                    _buildSectionHeader('Pickup Configuration', Icons.shopping_bag),
                    SwitchListTile(
                      title: const Text('Enable Pickup'),
                      subtitle: const Text('Allow customers to pickup orders'),
                      value: _pickupEnabled,
                      onChanged: (value) => setState(() => _pickupEnabled = value),
                      activeColor: Colors.green,
                    ),
                    _buildTextField(
                      controller: _pickupInstructionsController,
                      label: 'Pickup Instructions',
                      icon: Icons.info,
                      maxLines: 5,
                    ),
                    const SizedBox(height: 32),

                    // Save Button
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton.icon(
                        onPressed: _isSaving ? null : _saveSettings,
                        icon: _isSaving
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.save),
                        label: Text(_isSaving ? 'Saving...' : 'Save Settings'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.teal.shade600,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Icon(icon, color: Colors.teal.shade600, size: 28),
          const SizedBox(width: 12),
          Text(
            title,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.teal.shade600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    int maxLines = 1,
    TextInputType? keyboardType,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          filled: true,
          fillColor: Colors.grey.shade50,
        ),
        maxLines: maxLines,
        keyboardType: keyboardType,
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'This field is required';
          }
          return null;
        },
      ),
    );
  }

  @override
  void dispose() {
    _bakeryNameController.dispose();
    _bakeryAddressController.dispose();
    _bakeryPhoneController.dispose();
    _pickupInstructionsController.dispose();
    _deliveryRadiusController.dispose();
    _baseFeeController.dispose();
    _perKmFeeController.dispose();
    _freeDeliveryAboveController.dispose();
    _openingTimeController.dispose();
    _closingTimeController.dispose();
    _latitudeController.dispose();
    _longitudeController.dispose();
    super.dispose();
  }
}

