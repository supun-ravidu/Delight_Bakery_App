import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/cake.dart';

class CakeService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'cakes';

  // Add a new cake
  Future<String?> addCake({
    required String name,
    required double price,
    required String imageUrl,
    required String category,
  }) async {
    try {
      final docRef = _firestore.collection(_collection).doc();
      final cake = Cake(
        id: docRef.id,
        name: name,
        price: price,
        imageUrl: imageUrl,
        category: category,
        createdAt: DateTime.now(),
      );

      await docRef.set(cake.toMap());
      return null; // Success
    } catch (e) {
      return 'Error adding cake: $e';
    }
  }

  // Get all cakes
  Stream<List<Cake>> getCakes() {
    return _firestore
        .collection(_collection)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return Cake.fromMap(doc.data());
      }).toList();
    });
  }

  // Get cakes by category
  Stream<List<Cake>> getCakesByCategory(String category) {
    return _firestore
        .collection(_collection)
        .where('category', isEqualTo: category)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return Cake.fromMap(doc.data());
      }).toList();
    });
  }

  // Update a cake
  Future<String?> updateCake({
    required String id,
    required String name,
    required double price,
    required String imageUrl,
    required String category,
  }) async {
    try {
      await _firestore.collection(_collection).doc(id).update({
        'name': name,
        'price': price,
        'imageUrl': imageUrl,
        'category': category,
      });
      return null; // Success
    } catch (e) {
      return 'Error updating cake: $e';
    }
  }

  // Delete a cake
  Future<String?> deleteCake(String id) async {
    try {
      await _firestore.collection(_collection).doc(id).delete();
      return null; // Success
    } catch (e) {
      return 'Error deleting cake: $e';
    }
  }

  // Get single cake by ID
  Future<Cake?> getCakeById(String id) async {
    try {
      final doc = await _firestore.collection(_collection).doc(id).get();
      if (doc.exists) {
        return Cake.fromMap(doc.data()!);
      }
      return null;
    } catch (e) {
      print('Error getting cake: $e');
      return null;
    }
  }
}
