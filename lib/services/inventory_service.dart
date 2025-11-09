import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/ingredient.dart';

class InventoryService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String collection = 'ingredients';

  // Add new ingredient
  Future<String?> addIngredient(Ingredient ingredient) async {
    try {
      await _firestore.collection(collection).add(ingredient.toMap());
      return null;
    } catch (e) {
      return 'Error adding ingredient: $e';
    }
  }

  // Update ingredient
  Future<String?> updateIngredient(Ingredient ingredient) async {
    try {
      await _firestore
          .collection(collection)
          .doc(ingredient.id)
          .update(ingredient.toMap());
      return null;
    } catch (e) {
      return 'Error updating ingredient: $e';
    }
  }

  // Delete ingredient
  Future<String?> deleteIngredient(String id) async {
    try {
      await _firestore.collection(collection).doc(id).delete();
      return null;
    } catch (e) {
      return 'Error deleting ingredient: $e';
    }
  }

  // Get all ingredients
  Stream<List<Ingredient>> getAllIngredients() {
    return _firestore
        .collection(collection)
        .orderBy('name')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Ingredient.fromFirestore(doc))
            .toList());
  }

  // Get low stock ingredients
  Stream<List<Ingredient>> getLowStockIngredients() {
    return _firestore
        .collection(collection)
        .orderBy('name')
        .snapshots()
        .map((snapshot) {
      final allIngredients = snapshot.docs
          .map((doc) => Ingredient.fromFirestore(doc))
          .toList();
      return allIngredients.where((i) => i.isLowStock).toList();
    });
  }

  // Get out of stock ingredients
  Stream<List<Ingredient>> getOutOfStockIngredients() {
    return _firestore
        .collection(collection)
        .orderBy('name')
        .snapshots()
        .map((snapshot) {
      final allIngredients = snapshot.docs
          .map((doc) => Ingredient.fromFirestore(doc))
          .toList();
      return allIngredients.where((i) => i.isOutOfStock).toList();
    });
  }

  // Update stock quantity
  Future<String?> updateStock(String ingredientId, double newStock) async {
    try {
      await _firestore.collection(collection).doc(ingredientId).update({
        'currentStock': newStock,
        'lastUpdated': Timestamp.now(),
      });
      return null;
    } catch (e) {
      return 'Error updating stock: $e';
    }
  }

  // Add to stock
  Future<String?> addStock(String ingredientId, double quantity) async {
    try {
      await _firestore.collection(collection).doc(ingredientId).update({
        'currentStock': FieldValue.increment(quantity),
        'lastUpdated': Timestamp.now(),
      });
      return null;
    } catch (e) {
      return 'Error adding stock: $e';
    }
  }

  // Deduct from stock
  Future<String?> deductStock(String ingredientId, double quantity) async {
    try {
      await _firestore.collection(collection).doc(ingredientId).update({
        'currentStock': FieldValue.increment(-quantity),
        'lastUpdated': Timestamp.now(),
      });
      return null;
    } catch (e) {
      return 'Error deducting stock: $e';
    }
  }

  // Get single ingredient
  Future<Ingredient?> getIngredient(String id) async {
    try {
      final doc = await _firestore.collection(collection).doc(id).get();
      if (doc.exists) {
        return Ingredient.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // Check if ingredient has sufficient stock
  Future<bool> hasSufficientStock(String ingredientId, double required) async {
    try {
      final ingredient = await getIngredient(ingredientId);
      if (ingredient == null) return false;
      return ingredient.currentStock >= required;
    } catch (e) {
      return false;
    }
  }
}

