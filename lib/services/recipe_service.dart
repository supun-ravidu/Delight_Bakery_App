import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/cake_recipe.dart';
import '../models/ingredient.dart';
import 'inventory_service.dart';

class RecipeService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String collection = 'cake_recipes';
  final InventoryService _inventoryService = InventoryService();

  // Add or update cake recipe
  Future<String?> saveRecipe(CakeRecipe recipe) async {
    try {
      if (recipe.id.isEmpty) {
        // Add new
        await _firestore.collection(collection).add(recipe.toMap());
      } else {
        // Update existing
        await _firestore.collection(collection).doc(recipe.id).set(recipe.toMap());
      }
      return null;
    } catch (e) {
      return 'Error saving recipe: $e';
    }
  }

  // Delete recipe
  Future<String?> deleteRecipe(String id) async {
    try {
      await _firestore.collection(collection).doc(id).delete();
      return null;
    } catch (e) {
      return 'Error deleting recipe: $e';
    }
  }

  // Get recipe by cake ID
  Future<CakeRecipe?> getRecipeByCakeId(String cakeId) async {
    try {
      final snapshot = await _firestore
          .collection(collection)
          .where('cakeId', isEqualTo: cakeId)
          .limit(1)
          .get();

      if (snapshot.docs.isNotEmpty) {
        return CakeRecipe.fromFirestore(snapshot.docs.first);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // Get all recipes
  Stream<List<CakeRecipe>> getAllRecipes() {
    return _firestore
        .collection(collection)
        .orderBy('cakeName')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => CakeRecipe.fromFirestore(doc))
            .toList());
  }

  // Check if cake can be made (all ingredients available)
  Future<bool> canMakeCake(String cakeId) async {
    try {
      final recipe = await getRecipeByCakeId(cakeId);
      if (recipe == null || recipe.ingredients.isEmpty) {
        return true; // If no recipe, assume it can be made
      }

      for (var ingredient in recipe.ingredients) {
        final hasStock = await _inventoryService.hasSufficientStock(
          ingredient.ingredientId,
          ingredient.quantity,
        );
        if (!hasStock) return false;
      }

      return true;
    } catch (e) {
      return false;
    }
  }

  // Check multiple cakes availability
  Future<Map<String, bool>> checkCakesAvailability(List<String> cakeIds) async {
    Map<String, bool> availability = {};
    for (var cakeId in cakeIds) {
      availability[cakeId] = await canMakeCake(cakeId);
    }
    return availability;
  }

  // Deduct ingredients for a cake order
  Future<String?> deductIngredientsForOrder(String cakeId) async {
    try {
      final recipe = await getRecipeByCakeId(cakeId);
      if (recipe == null || recipe.ingredients.isEmpty) {
        return null; // No recipe, no deduction needed
      }

      // First check if all ingredients are available
      for (var ingredient in recipe.ingredients) {
        final hasStock = await _inventoryService.hasSufficientStock(
          ingredient.ingredientId,
          ingredient.quantity,
        );
        if (!hasStock) {
          return 'Insufficient ${ingredient.ingredientName}';
        }
      }

      // Deduct all ingredients
      for (var ingredient in recipe.ingredients) {
        await _inventoryService.deductStock(
          ingredient.ingredientId,
          ingredient.quantity,
        );
      }

      return null;
    } catch (e) {
      return 'Error deducting ingredients: $e';
    }
  }

  // Get missing ingredients for a cake
  Future<List<String>> getMissingIngredients(String cakeId) async {
    List<String> missing = [];
    try {
      final recipe = await getRecipeByCakeId(cakeId);
      if (recipe == null || recipe.ingredients.isEmpty) {
        return missing;
      }

      for (var ingredient in recipe.ingredients) {
        final hasStock = await _inventoryService.hasSufficientStock(
          ingredient.ingredientId,
          ingredient.quantity,
        );
        if (!hasStock) {
          missing.add(ingredient.ingredientName);
        }
      }
    } catch (e) {
      // Return empty list on error
    }
    return missing;
  }
}

