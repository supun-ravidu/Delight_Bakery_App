import 'package:cloud_firestore/cloud_firestore.dart';

class DeliveryInfo {
  final String id;
  final String bookingId;
  final String deliveryType; // 'delivery' or 'pickup'
  final String status; // 'pending', 'preparing', 'out_for_delivery', 'delivered', 'ready_for_pickup', 'picked_up'
  final String? deliveryAddress;
  final double? latitude;
  final double? longitude;
  final double? deliveryFee;
  final double? distanceKm;
  final String? driverName;
  final String? driverPhone;
  final double? driverLatitude;
  final double? driverLongitude;
  final DateTime? estimatedDeliveryTime;
  final DateTime? actualDeliveryTime;
  final String? deliveryNotes;
  final DateTime createdAt;
  final DateTime updatedAt;

  DeliveryInfo({
    required this.id,
    required this.bookingId,
    required this.deliveryType,
    required this.status,
    this.deliveryAddress,
    this.latitude,
    this.longitude,
    this.deliveryFee,
    this.distanceKm,
    this.driverName,
    this.driverPhone,
    this.driverLatitude,
    this.driverLongitude,
    this.estimatedDeliveryTime,
    this.actualDeliveryTime,
    this.deliveryNotes,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'bookingId': bookingId,
      'deliveryType': deliveryType,
      'status': status,
      'deliveryAddress': deliveryAddress,
      'latitude': latitude,
      'longitude': longitude,
      'deliveryFee': deliveryFee,
      'distanceKm': distanceKm,
      'driverName': driverName,
      'driverPhone': driverPhone,
      'driverLatitude': driverLatitude,
      'driverLongitude': driverLongitude,
      'estimatedDeliveryTime': estimatedDeliveryTime?.toIso8601String(),
      'actualDeliveryTime': actualDeliveryTime?.toIso8601String(),
      'deliveryNotes': deliveryNotes,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory DeliveryInfo.fromMap(Map<String, dynamic> map) {
    return DeliveryInfo(
      id: map['id'] ?? '',
      bookingId: map['bookingId'] ?? '',
      deliveryType: map['deliveryType'] ?? 'pickup',
      status: map['status'] ?? 'pending',
      deliveryAddress: map['deliveryAddress'],
      latitude: map['latitude']?.toDouble(),
      longitude: map['longitude']?.toDouble(),
      deliveryFee: map['deliveryFee']?.toDouble(),
      distanceKm: map['distanceKm']?.toDouble(),
      driverName: map['driverName'],
      driverPhone: map['driverPhone'],
      driverLatitude: map['driverLatitude']?.toDouble(),
      driverLongitude: map['driverLongitude']?.toDouble(),
      estimatedDeliveryTime: map['estimatedDeliveryTime'] != null
          ? DateTime.parse(map['estimatedDeliveryTime'])
          : null,
      actualDeliveryTime: map['actualDeliveryTime'] != null
          ? DateTime.parse(map['actualDeliveryTime'])
          : null,
      deliveryNotes: map['deliveryNotes'],
      createdAt: DateTime.parse(map['createdAt']),
      updatedAt: DateTime.parse(map['updatedAt']),
    );
  }

  factory DeliveryInfo.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return DeliveryInfo.fromMap(data);
  }

  DeliveryInfo copyWith({
    String? id,
    String? bookingId,
    String? deliveryType,
    String? status,
    String? deliveryAddress,
    double? latitude,
    double? longitude,
    double? deliveryFee,
    double? distanceKm,
    String? driverName,
    String? driverPhone,
    double? driverLatitude,
    double? driverLongitude,
    DateTime? estimatedDeliveryTime,
    DateTime? actualDeliveryTime,
    String? deliveryNotes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return DeliveryInfo(
      id: id ?? this.id,
      bookingId: bookingId ?? this.bookingId,
      deliveryType: deliveryType ?? this.deliveryType,
      status: status ?? this.status,
      deliveryAddress: deliveryAddress ?? this.deliveryAddress,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      deliveryFee: deliveryFee ?? this.deliveryFee,
      distanceKm: distanceKm ?? this.distanceKm,
      driverName: driverName ?? this.driverName,
      driverPhone: driverPhone ?? this.driverPhone,
      driverLatitude: driverLatitude ?? this.driverLatitude,
      driverLongitude: driverLongitude ?? this.driverLongitude,
      estimatedDeliveryTime: estimatedDeliveryTime ?? this.estimatedDeliveryTime,
      actualDeliveryTime: actualDeliveryTime ?? this.actualDeliveryTime,
      deliveryNotes: deliveryNotes ?? this.deliveryNotes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

