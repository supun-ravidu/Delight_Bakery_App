import 'package:cloud_firestore/cloud_firestore.dart';

class CakeIngredient {
  final String ingredientId;
  final String ingredientName;
  final double quantity;
  final String unit;

  CakeIngredient({
    required this.ingredientId,
    required this.ingredientName,
    required this.quantity,
    required this.unit,
  });

  Map<String, dynamic> toMap() {
    return {
      'ingredientId': ingredientId,
      'ingredientName': ingredientName,
      'quantity': quantity,
      'unit': unit,
    };
  }

  factory CakeIngredient.fromMap(Map<String, dynamic> map) {
    return CakeIngredient(
      ingredientId: map['ingredientId'] ?? '',
      ingredientName: map['ingredientName'] ?? '',
      quantity: (map['quantity'] ?? 0).toDouble(),
      unit: map['unit'] ?? 'unit',
    );
  }
}

class CakeRecipe {
  final String id;
  final String cakeId;
  final String cakeName;
  final List<CakeIngredient> ingredients;
  final DateTime createdAt;
  final DateTime updatedAt;

  CakeRecipe({
    required this.id,
    required this.cakeId,
    required this.cakeName,
    required this.ingredients,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'cakeId': cakeId,
      'cakeName': cakeName,
      'ingredients': ingredients.map((i) => i.toMap()).toList(),
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  factory CakeRecipe.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return CakeRecipe(
      id: doc.id,
      cakeId: data['cakeId'] ?? '',
      cakeName: data['cakeName'] ?? '',
      ingredients: (data['ingredients'] as List?)
              ?.map((i) => CakeIngredient.fromMap(i as Map<String, dynamic>))
              .toList() ??
          [],
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}

