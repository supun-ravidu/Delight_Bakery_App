import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';
import 'dart:math' show cos, sqrt, asin;
import '../models/delivery_info.dart';
import '../models/delivery_settings.dart';

class DeliveryService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get delivery settings
  Future<DeliverySettings> getDeliverySettings() async {
    try {
      DocumentSnapshot doc = await _firestore
          .collection('delivery_settings')
          .doc('default')
          .get();

      if (doc.exists) {
        return DeliverySettings.fromFirestore(doc);
      } else {
        // Create default settings
        DeliverySettings defaultSettings = DeliverySettings.defaultSettings();
        await _firestore
            .collection('delivery_settings')
            .doc('default')
            .set(defaultSettings.toMap());
        return defaultSettings;
      }
    } catch (e) {
      return DeliverySettings.defaultSettings();
    }
  }

  // Update delivery settings (Admin only)
  Future<void> updateDeliverySettings(DeliverySettings settings) async {
    await _firestore
        .collection('delivery_settings')
        .doc('default')
        .set(settings.toMap());
  }

  // Calculate distance between two coordinates (Haversine formula)
  double calculateDistance(
      double lat1, double lon1, double lat2, double lon2) {
    const p = 0.017453292519943295; // Math.PI / 180
    final a = 0.5 -
        cos((lat2 - lat1) * p) / 2 +
        cos(lat1 * p) * cos(lat2 * p) * (1 - cos((lon2 - lon1) * p)) / 2;
    return 12742 * asin(sqrt(a)); // 2 * R; R = 6371 km
  }

  // Calculate delivery fee based on distance
  Future<Map<String, dynamic>> calculateDeliveryFee(
      double userLat, double userLon) async {
    DeliverySettings settings = await getDeliverySettings();

    double distance =
        calculateDistance(settings.bakeryLatitude, settings.bakeryLongitude,
            userLat, userLon);

    bool withinRadius = distance <= settings.deliveryRadiusKm;
    double fee = 0.0;

    if (withinRadius) {
      fee = settings.baseFee + (distance * settings.perKmFee);
      fee = double.parse(fee.toStringAsFixed(2));
    }

    return {
      'distance': double.parse(distance.toStringAsFixed(2)),
      'fee': fee,
      'withinRadius': withinRadius,
      'maxRadius': settings.deliveryRadiusKm,
      'freeDeliveryAbove': settings.freeDeliveryAbove,
    };
  }

  // Check if location is within delivery radius
  Future<bool> isWithinDeliveryRadius(double userLat, double userLon) async {
    DeliverySettings settings = await getDeliverySettings();
    double distance = calculateDistance(
        settings.bakeryLatitude, settings.bakeryLongitude, userLat, userLon);
    return distance <= settings.deliveryRadiusKm;
  }

  // Create delivery info
  Future<void> createDeliveryInfo(DeliveryInfo deliveryInfo) async {
    await _firestore
        .collection('delivery_info')
        .doc(deliveryInfo.id)
        .set(deliveryInfo.toMap());
  }

  // Get delivery info by booking ID
  Future<DeliveryInfo?> getDeliveryInfoByBookingId(String bookingId) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('delivery_info')
          .where('bookingId', isEqualTo: bookingId)
          .limit(1)
          .get();

      if (snapshot.docs.isNotEmpty) {
        return DeliveryInfo.fromFirestore(snapshot.docs.first);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // Update delivery info
  Future<void> updateDeliveryInfo(DeliveryInfo deliveryInfo) async {
    await _firestore
        .collection('delivery_info')
        .doc(deliveryInfo.id)
        .update(deliveryInfo.toMap());
  }

  // Update delivery status
  Future<void> updateDeliveryStatus(String deliveryId, String status) async {
    await _firestore.collection('delivery_info').doc(deliveryId).update({
      'status': status,
      'updatedAt': DateTime.now().toIso8601String(),
    });
  }

  // Update driver location (for real-time tracking)
  Future<void> updateDriverLocation(
      String deliveryId, double lat, double lon) async {
    await _firestore.collection('delivery_info').doc(deliveryId).update({
      'driverLatitude': lat,
      'driverLongitude': lon,
      'updatedAt': DateTime.now().toIso8601String(),
    });
  }

  // Assign driver to delivery
  Future<void> assignDriver(
      String deliveryId, String driverName, String driverPhone) async {
    await _firestore.collection('delivery_info').doc(deliveryId).update({
      'driverName': driverName,
      'driverPhone': driverPhone,
      'status': 'out_for_delivery',
      'updatedAt': DateTime.now().toIso8601String(),
    });
  }

  // Stream delivery info for real-time updates
  Stream<DeliveryInfo?> streamDeliveryInfo(String bookingId) {
    return _firestore
        .collection('delivery_info')
        .where('bookingId', isEqualTo: bookingId)
        .limit(1)
        .snapshots()
        .map((snapshot) {
      if (snapshot.docs.isNotEmpty) {
        return DeliveryInfo.fromFirestore(snapshot.docs.first);
      }
      return null;
    });
  }

  // Get all active deliveries (Admin)
  Stream<List<DeliveryInfo>> streamActiveDeliveries() {
    return _firestore
        .collection('delivery_info')
        .where('deliveryType', isEqualTo: 'delivery')
        .where('status',
            whereIn: ['pending', 'preparing', 'out_for_delivery'])
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => DeliveryInfo.fromFirestore(doc)).toList());
  }

  // Get current location
  Future<Position?> getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return null;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return null;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return null;
    }

    return await Geolocator.getCurrentPosition();
  }

  // Get estimated delivery time
  DateTime getEstimatedDeliveryTime(double distanceKm) {
    // Assume 30 minutes preparation + 5 minutes per km travel
    int preparationMinutes = 30;
    int travelMinutes = (distanceKm * 5).round();
    return DateTime.now().add(Duration(minutes: preparationMinutes + travelMinutes));
  }
}

