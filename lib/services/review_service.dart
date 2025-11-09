import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/review.dart';

class ReviewService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'reviews';

  // Add a new review
  Future<String?> addReview({
    required String userName,
    required String userImageUrl,
    required int rating,
    required String reviewText,
  }) async {
    try {
      final docRef = _firestore.collection(_collection).doc();
      final review = Review(
        id: docRef.id,
        userName: userName,
        userImageUrl: userImageUrl,
        rating: rating,
        reviewText: reviewText,
        createdAt: DateTime.now(),
      );

      await docRef.set(review.toMap());
      return null; // Success
    } catch (e) {
      return 'Error adding review: $e';
    }
  }

  // Get all reviews as Stream
  Stream<List<Review>> getReviews() {
    return _firestore
        .collection(_collection)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return Review.fromMap(doc.data());
      }).toList();
    });
  }

  // Get all reviews as Future (for FutureBuilder)
  Future<List<Review>> fetchReviews() async {
    try {
      final snapshot = await _firestore
          .collection(_collection)
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs.map((doc) {
        return Review.fromMap(doc.data());
      }).toList();
    } catch (e) {
      print('Error fetching reviews: $e');
      return [];
    }
  }

  // Update a review
  Future<String?> updateReview({
    required String id,
    required String userName,
    required String userImageUrl,
    required int rating,
    required String reviewText,
  }) async {
    try {
      await _firestore.collection(_collection).doc(id).update({
        'userName': userName,
        'userImageUrl': userImageUrl,
        'rating': rating,
        'reviewText': reviewText,
      });
      return null; // Success
    } catch (e) {
      return 'Error updating review: $e';
    }
  }

  // Delete a review
  Future<String?> deleteReview(String id) async {
    try {
      await _firestore.collection(_collection).doc(id).delete();
      return null; // Success
    } catch (e) {
      return 'Error deleting review: $e';
    }
  }

  // Get review count
  Future<int> getReviewCount() async {
    try {
      final snapshot = await _firestore.collection(_collection).get();
      return snapshot.docs.length;
    } catch (e) {
      return 0;
    }
  }

  // Get average rating
  Future<double> getAverageRating() async {
    try {
      final snapshot = await _firestore.collection(_collection).get();
      if (snapshot.docs.isEmpty) return 5.0;

      final ratings = snapshot.docs.map((doc) => (doc.data()['rating'] ?? 5) as int).toList();
      final sum = ratings.reduce((a, b) => a + b);
      return sum / ratings.length;
    } catch (e) {
      return 5.0;
    }
  }
}
