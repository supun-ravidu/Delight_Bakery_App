import 'package:cloud_firestore/cloud_firestore.dart';

class DeliverySettings {
  final String id;
  final String bakeryName;
  final String bakeryAddress;
  final double bakeryLatitude;
  final double bakeryLongitude;
  final String bakeryPhone;
  final String pickupInstructions;
  final double deliveryRadiusKm;
  final double baseFee;
  final double perKmFee;
  final double freeDeliveryAbove;
  final String openingTime;
  final String closingTime;
  final List<String> closedDays;
  final bool deliveryEnabled;
  final bool pickupEnabled;
  final DateTime updatedAt;

  DeliverySettings({
    required this.id,
    required this.bakeryName,
    required this.bakeryAddress,
    required this.bakeryLatitude,
    required this.bakeryLongitude,
    required this.bakeryPhone,
    required this.pickupInstructions,
    required this.deliveryRadiusKm,
    required this.baseFee,
    required this.perKmFee,
    required this.freeDeliveryAbove,
    required this.openingTime,
    required this.closingTime,
    required this.closedDays,
    required this.deliveryEnabled,
    required this.pickupEnabled,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'bakeryName': bakeryName,
      'bakeryAddress': bakeryAddress,
      'bakeryLatitude': bakeryLatitude,
      'bakeryLongitude': bakeryLongitude,
      'bakeryPhone': bakeryPhone,
      'pickupInstructions': pickupInstructions,
      'deliveryRadiusKm': deliveryRadiusKm,
      'baseFee': baseFee,
      'perKmFee': perKmFee,
      'freeDeliveryAbove': freeDeliveryAbove,
      'openingTime': openingTime,
      'closingTime': closingTime,
      'closedDays': closedDays,
      'deliveryEnabled': deliveryEnabled,
      'pickupEnabled': pickupEnabled,
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory DeliverySettings.fromMap(Map<String, dynamic> map) {
    return DeliverySettings(
      id: map['id'] ?? 'default',
      bakeryName: map['bakeryName'] ?? 'Delight Bakery',
      bakeryAddress: map['bakeryAddress'] ?? '123 Main Street, City',
      bakeryLatitude: map['bakeryLatitude']?.toDouble() ?? 6.9271,
      bakeryLongitude: map['bakeryLongitude']?.toDouble() ?? 79.8612,
      bakeryPhone: map['bakeryPhone'] ?? '+94 77 123 4567',
      pickupInstructions: map['pickupInstructions'] ??
          'Come to the main counter and provide your order ID. Pickup available during business hours.',
      deliveryRadiusKm: map['deliveryRadiusKm']?.toDouble() ?? 10.0,
      baseFee: map['baseFee']?.toDouble() ?? 200.0,
      perKmFee: map['perKmFee']?.toDouble() ?? 50.0,
      freeDeliveryAbove: map['freeDeliveryAbove']?.toDouble() ?? 5000.0,
      openingTime: map['openingTime'] ?? '09:00 AM',
      closingTime: map['closingTime'] ?? '08:00 PM',
      closedDays: List<String>.from(map['closedDays'] ?? []),
      deliveryEnabled: map['deliveryEnabled'] ?? true,
      pickupEnabled: map['pickupEnabled'] ?? true,
      updatedAt: map['updatedAt'] != null
          ? DateTime.parse(map['updatedAt'])
          : DateTime.now(),
    );
  }

  factory DeliverySettings.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return DeliverySettings.fromMap(data);
  }

  factory DeliverySettings.defaultSettings() {
    return DeliverySettings(
      id: 'default',
      bakeryName: 'Delight Bakers Kandy',
      bakeryAddress: 'Kandy, Sri Lanka',
      bakeryLatitude: 7.293166, // Actual coordinates from your Google Maps embed
      bakeryLongitude: 80.636761, // Actual coordinates from your Google Maps embed
      bakeryPhone: '+94 77 123 4567',
      pickupInstructions:
          '📍 Visit our store at Delight Bakers Kandy\n\n'
          '⏰ Pickup Hours: 9:00 AM - 8:00 PM\n\n'
          '✅ Show your order ID at the counter\n\n'
          '🅿️ Free parking available\n\n'
          '📞 Call us if you need help: +94 77 123 4567\n\n'
          '🗺️ Tap "View on Map" to get directions',
      deliveryRadiusKm: 10.0,
      baseFee: 200.0,
      perKmFee: 50.0,
      freeDeliveryAbove: 5000.0,
      openingTime: '09:00 AM',
      closingTime: '08:00 PM',
      closedDays: [],
      deliveryEnabled: true,
      pickupEnabled: true,
      updatedAt: DateTime.now(),
    );
  }
}
