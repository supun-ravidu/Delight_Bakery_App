import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/booking.dart';

class BookingService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'bookings';

  // Create a new booking
  Future<String?> createBooking({
    required String userId,
    required String userName,
    required String userEmail,
    required String cakeId,
    required String cakeName,
    required String cakeImageUrl,
    required double cakePrice,
    required String fullName,
    required String phoneNumber,
    required DateTime deliveryDate,
    required String description,
  }) async {
    try {
      final docRef = _firestore.collection(_collection).doc();
      final booking = Booking(
        id: docRef.id,
        userId: userId,
        userName: userName,
        userEmail: userEmail,
        cakeId: cakeId,
        cakeName: cakeName,
        cakeImageUrl: cakeImageUrl,
        cakePrice: cakePrice,
        fullName: fullName,
        phoneNumber: phoneNumber,
        deliveryDate: deliveryDate,
        description: description,
        status: 'processing',
        createdAt: DateTime.now(),
      );

      await docRef.set(booking.toMap());

      return null; // Success
    } catch (e) {
      return 'Error creating booking: $e';
    }
  }

  // Create a new booking and return the booking ID (for delivery integration)
  Future<Map<String, dynamic>> createBookingWithId({
    required String userId,
    required String userName,
    required String userEmail,
    required String cakeId,
    required String cakeName,
    required String cakeImageUrl,
    required double cakePrice,
    required String fullName,
    required String phoneNumber,
    required DateTime deliveryDate,
    required String description,
  }) async {
    try {
      final docRef = _firestore.collection(_collection).doc();
      final booking = Booking(
        id: docRef.id,
        userId: userId,
        userName: userName,
        userEmail: userEmail,
        cakeId: cakeId,
        cakeName: cakeName,
        cakeImageUrl: cakeImageUrl,
        cakePrice: cakePrice,
        fullName: fullName,
        phoneNumber: phoneNumber,
        deliveryDate: deliveryDate,
        description: description,
        status: 'processing',
        createdAt: DateTime.now(),
      );

      await docRef.set(booking.toMap());

      return {
        'error': null,
        'bookingId': docRef.id,
      };
    } catch (e) {
      return {
        'error': 'Error creating booking: $e',
        'bookingId': null,
      };
    }
  }

  // Get all bookings for a specific user
  Stream<List<Booking>> getUserBookings(String userId) {
    return _firestore
        .collection(_collection)
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
      final bookings = snapshot.docs.map((doc) {
        return Booking.fromMap(doc.data());
      }).toList();

      // Sort in memory instead of using Firestore orderBy
      bookings.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      return bookings;
    });
  }

  // Get all bookings (for admin)
  Stream<List<Booking>> getAllBookings() {
    return _firestore
        .collection(_collection)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return Booking.fromMap(doc.data());
      }).toList();
    });
  }

  // Update booking status
  Future<String?> updateBookingStatus(String bookingId, String status) async {
    try {
      await _firestore.collection(_collection).doc(bookingId).update({
        'status': status,
      });

      return null; // Success
    } catch (e) {
      return 'Error updating booking: $e';
    }
  }

  // Delete booking
  Future<String?> deleteBooking(String bookingId) async {
    try {
      await _firestore.collection(_collection).doc(bookingId).delete();
      return null; // Success
    } catch (e) {
      return 'Error deleting booking: $e';
    }
  }

  // Get booking count for a user
  Future<int> getUserBookingCount(String userId) async {
    try {
      final snapshot = await _firestore
          .collection(_collection)
          .where('userId', isEqualTo: userId)
          .get();
      return snapshot.docs.length;
    } catch (e) {
      return 0;
    }
  }

  // Get processing bookings count for a user
  Future<int> getUserProcessingBookingsCount(String userId) async {
    try {
      final snapshot = await _firestore
          .collection(_collection)
          .where('userId', isEqualTo: userId)
          .where('status', isEqualTo: 'processing')
          .get();
      return snapshot.docs.length;
    } catch (e) {
      return 0;
    }
  }
}
