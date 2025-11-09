import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/delivery_info.dart';
import '../models/booking.dart';
import '../services/delivery_service.dart';
import 'delivery_map_screen.dart';
import '../models/delivery_settings.dart';

class DeliveryTrackingScreen extends StatefulWidget {
  final String bookingId;
  final Booking booking;

  const DeliveryTrackingScreen({
    Key? key,
    required this.bookingId,
    required this.booking,
  }) : super(key: key);

  @override
  State<DeliveryTrackingScreen> createState() => _DeliveryTrackingScreenState();
}

class _DeliveryTrackingScreenState extends State<DeliveryTrackingScreen> {
  final DeliveryService _deliveryService = DeliveryService();
  DeliverySettings? _settings;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    _settings = await _deliveryService.getDeliverySettings();
    if (mounted) setState(() {});
  }

  Future<void> _callDriver(String phone) async {
    final url = 'tel:$phone';
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    }
  }

  String _getStatusText(String status) {
    switch (status) {
      case 'pending':
        return 'Order Received';
      case 'preparing':
        return 'Preparing Your Order';
      case 'out_for_delivery':
        return 'Out for Delivery';
      case 'delivered':
        return 'Delivered';
      case 'ready_for_pickup':
        return 'Ready for Pickup';
      case 'picked_up':
        return 'Picked Up';
      default:
        return 'Processing';
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'pending':
        return Icons.receipt_long;
      case 'preparing':
        return Icons.kitchen;
      case 'out_for_delivery':
        return Icons.delivery_dining;
      case 'delivered':
        return Icons.check_circle;
      case 'ready_for_pickup':
        return Icons.shopping_bag;
      case 'picked_up':
        return Icons.done_all;
      default:
        return Icons.schedule;
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending':
        return Colors.orange;
      case 'preparing':
        return Colors.blue;
      case 'out_for_delivery':
        return Colors.purple;
      case 'delivered':
      case 'picked_up':
        return Colors.green;
      case 'ready_for_pickup':
        return Colors.teal;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Track Your Order'),
        backgroundColor: Colors.pink.shade400,
      ),
      body: StreamBuilder<DeliveryInfo?>(
        stream: _deliveryService.streamDeliveryInfo(widget.bookingId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.info_outline, size: 64, color: Colors.grey.shade400),
                  const SizedBox(height: 16),
                  Text(
                    'No delivery information available yet',
                    style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
                  ),
                ],
              ),
            );
          }

          DeliveryInfo delivery = snapshot.data!;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Order Info Card
                _buildOrderInfoCard(),
                const SizedBox(height: 24),

                // Delivery Type Badge
                _buildDeliveryTypeBadge(delivery),
                const SizedBox(height: 24),

                // Status Timeline
                _buildStatusTimeline(delivery),
                const SizedBox(height: 24),

                // Delivery Details
                if (delivery.deliveryType == 'delivery')
                  _buildDeliveryDetailsCard(delivery),

                // Pickup Details
                if (delivery.deliveryType == 'pickup')
                  _buildPickupDetailsCard(),

                const SizedBox(height: 24),

                // Action Buttons
                _buildActionButtons(delivery),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildOrderInfoCard() {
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  widget.booking.cakeImageUrl,
                  width: 80,
                  height: 80,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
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
                      widget.booking.cakeName,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'LKR ${widget.booking.cakePrice.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.pink.shade600,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Order ID: ${widget.booking.id.substring(0, 8)}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDeliveryTypeBadge(DeliveryInfo delivery) {
    bool isDelivery = delivery.deliveryType == 'delivery';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isDelivery ? Colors.blue.shade100 : Colors.orange.shade100,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDelivery ? Colors.blue.shade300 : Colors.orange.shade300,
        ),
      ),
      child: Row(
        children: [
          Icon(
            isDelivery ? Icons.delivery_dining : Icons.store,
            color: isDelivery ? Colors.blue.shade700 : Colors.orange.shade700,
          ),
          const SizedBox(width: 12),
          Text(
            isDelivery ? 'Home Delivery' : 'Store Pickup',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: isDelivery ? Colors.blue.shade700 : Colors.orange.shade700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusTimeline(DeliveryInfo delivery) {
    List<Map<String, dynamic>> steps = [];

    if (delivery.deliveryType == 'delivery') {
      steps = [
        {'status': 'pending', 'label': 'Order Received'},
        {'status': 'preparing', 'label': 'Preparing'},
        {'status': 'out_for_delivery', 'label': 'Out for Delivery'},
        {'status': 'delivered', 'label': 'Delivered'},
      ];
    } else {
      steps = [
        {'status': 'pending', 'label': 'Order Received'},
        {'status': 'preparing', 'label': 'Preparing'},
        {'status': 'ready_for_pickup', 'label': 'Ready'},
        {'status': 'picked_up', 'label': 'Picked Up'},
      ];
    }

    int currentIndex = steps.indexWhere((s) => s['status'] == delivery.status);
    if (currentIndex == -1) currentIndex = 0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _getStatusText(delivery.status),
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: _getStatusColor(delivery.status),
            ),
          ),
          const SizedBox(height: 24),
          Column(
            children: List.generate(steps.length, (index) {
              bool isCompleted = index <= currentIndex;
              bool isCurrent = index == currentIndex;
              return _buildTimelineStep(
                steps[index]['label'],
                isCompleted,
                isCurrent,
                index < steps.length - 1,
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineStep(
      String label, bool isCompleted, bool isCurrent, bool showLine) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: isCompleted ? Colors.green : Colors.grey.shade300,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isCurrent ? Colors.green : Colors.transparent,
                  width: 3,
                ),
              ),
              child: Icon(
                isCompleted ? Icons.check : Icons.circle,
                color: Colors.white,
                size: 16,
              ),
            ),
            if (showLine)
              Container(
                width: 2,
                height: 40,
                color: isCompleted ? Colors.green : Colors.grey.shade300,
              ),
          ],
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 6, bottom: 20),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 16,
                fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                color: isCompleted ? Colors.black87 : Colors.grey.shade600,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDeliveryDetailsCard(DeliveryInfo delivery) {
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
          _buildDetailRow(Icons.home, 'Address', delivery.deliveryAddress ?? 'N/A'),
          _buildDetailRow(Icons.straighten, 'Distance',
              '${delivery.distanceKm?.toStringAsFixed(2) ?? 'N/A'} km'),
          _buildDetailRow(Icons.payments, 'Delivery Fee',
              'LKR ${delivery.deliveryFee?.toStringAsFixed(2) ?? '0.00'}'),
          if (delivery.estimatedDeliveryTime != null)
            _buildDetailRow(
              Icons.access_time,
              'Estimated Time',
              _formatTime(delivery.estimatedDeliveryTime!),
            ),
          if (delivery.driverName != null) ...[
            const Divider(height: 24),
            _buildDetailRow(Icons.person, 'Driver', delivery.driverName!),
            if (delivery.driverPhone != null)
              _buildDetailRow(Icons.phone, 'Phone', delivery.driverPhone!),
          ],
        ],
      ),
    );
  }

  Widget _buildPickupDetailsCard() {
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
              Icon(Icons.store, color: Colors.orange.shade700),
              const SizedBox(width: 8),
              const Text(
                'Pickup Location',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildDetailRow(Icons.location_on, 'Address',
              _settings?.bakeryAddress ?? 'Loading...'),
          _buildDetailRow(
              Icons.phone, 'Phone', _settings?.bakeryPhone ?? 'Loading...'),
          _buildDetailRow(Icons.access_time, 'Hours',
              '${_settings?.openingTime ?? ''} - ${_settings?.closingTime ?? ''}'),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              _settings?.pickupInstructions ?? 'Loading instructions...',
              style: TextStyle(fontSize: 14, color: Colors.grey.shade700),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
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

  Widget _buildActionButtons(DeliveryInfo delivery) {
    return Column(
      children: [
        // View on Map
        SizedBox(
          width: double.infinity,
          height: 50,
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
                    userLat: delivery.latitude,
                    userLon: delivery.longitude,
                    driverLat: delivery.driverLatitude,
                    driverLon: delivery.driverLongitude,
                  ),
                ),
              );
            },
            icon: const Icon(Icons.map),
            label: const Text('View on Map'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue.shade600,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),

        // Call Driver/Bakery
        if (delivery.driverPhone != null || _settings?.bakeryPhone != null) ...[
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: OutlinedButton.icon(
              onPressed: () {
                String phone = delivery.driverPhone ?? _settings?.bakeryPhone ?? '';
                if (phone.isNotEmpty) {
                  _callDriver(phone);
                }
              },
              icon: const Icon(Icons.phone),
              label: Text(delivery.driverPhone != null
                  ? 'Call Driver'
                  : 'Call Bakery'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.green,
                side: const BorderSide(color: Colors.green, width: 2),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    final difference = time.difference(now);

    if (difference.isNegative) {
      return 'Delivered';
    }

    final hours = difference.inHours;
    final minutes = difference.inMinutes % 60;

    if (hours > 0) {
      return '$hours hr $minutes min';
    } else {
      return '$minutes minutes';
    }
  }
}

