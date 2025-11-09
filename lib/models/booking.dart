class Booking {
  final String id;
  final String userId;
  final String userName;
  final String userEmail;
  final String cakeId;
  final String cakeName;
  final String cakeImageUrl;
  final double cakePrice;
  final String fullName;
  final String phoneNumber;
  final DateTime deliveryDate;
  final String description;
  final String status; // 'processing', 'confirmed', 'completed', 'cancelled'
  final DateTime createdAt;

  Booking({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userEmail,
    required this.cakeId,
    required this.cakeName,
    required this.cakeImageUrl,
    required this.cakePrice,
    required this.fullName,
    required this.phoneNumber,
    required this.deliveryDate,
    required this.description,
    required this.status,
    required this.createdAt,
  });

  // Convert to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'userName': userName,
      'userEmail': userEmail,
      'cakeId': cakeId,
      'cakeName': cakeName,
      'cakeImageUrl': cakeImageUrl,
      'cakePrice': cakePrice,
      'fullName': fullName,
      'phoneNumber': phoneNumber,
      'deliveryDate': deliveryDate.toIso8601String(),
      'description': description,
      'status': status,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  // Create Booking from Firestore document
  factory Booking.fromMap(Map<String, dynamic> map) {
    return Booking(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      userName: map['userName'] ?? '',
      userEmail: map['userEmail'] ?? '',
      cakeId: map['cakeId'] ?? '',
      cakeName: map['cakeName'] ?? '',
      cakeImageUrl: map['cakeImageUrl'] ?? '',
      cakePrice: (map['cakePrice'] ?? 0).toDouble(),
      fullName: map['fullName'] ?? '',
      phoneNumber: map['phoneNumber'] ?? '',
      deliveryDate: DateTime.parse(map['deliveryDate'] ?? DateTime.now().toIso8601String()),
      description: map['description'] ?? '',
      status: map['status'] ?? 'processing',
      createdAt: DateTime.parse(map['createdAt'] ?? DateTime.now().toIso8601String()),
    );
  }
}

