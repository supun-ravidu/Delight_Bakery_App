import 'package:cloud_firestore/cloud_firestore.dart';

class Ingredient {
  final String id;
  final String name;
  final String unit; // kg, liters, pieces, etc.
  final double currentStock;
  final double minimumStock; // Alert threshold
  final double maximumStock; // Maximum capacity
  final double unitPrice;
  final DateTime lastUpdated;
  final String? supplier;
  final String? notes;

  Ingredient({
    required this.id,
    required this.name,
    required this.unit,
    required this.currentStock,
    required this.minimumStock,
    required this.maximumStock,
    required this.unitPrice,
    required this.lastUpdated,
    this.supplier,
    this.notes,
  });

  // Check if stock is low
  bool get isLowStock => currentStock <= minimumStock;

  // Check if out of stock
  bool get isOutOfStock => currentStock <= 0;

  // Stock status
  String get stockStatus {
    if (isOutOfStock) return 'Out of Stock';
    if (isLowStock) return 'Low Stock';
    return 'In Stock';
  }

  // Stock percentage
  double get stockPercentage {
    if (maximumStock == 0) return 0;
    return (currentStock / maximumStock * 100).clamp(0, 100);
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'unit': unit,
      'currentStock': currentStock,
      'minimumStock': minimumStock,
      'maximumStock': maximumStock,
      'unitPrice': unitPrice,
      'lastUpdated': Timestamp.fromDate(lastUpdated),
      'supplier': supplier,
      'notes': notes,
    };
  }

  factory Ingredient.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return Ingredient(
      id: doc.id,
      name: data['name'] ?? '',
      unit: data['unit'] ?? 'unit',
      currentStock: (data['currentStock'] ?? 0).toDouble(),
      minimumStock: (data['minimumStock'] ?? 0).toDouble(),
      maximumStock: (data['maximumStock'] ?? 0).toDouble(),
      unitPrice: (data['unitPrice'] ?? 0).toDouble(),
      lastUpdated: (data['lastUpdated'] as Timestamp?)?.toDate() ?? DateTime.now(),
      supplier: data['supplier'],
      notes: data['notes'],
    );
  }

  Ingredient copyWith({
    String? name,
    String? unit,
    double? currentStock,
    double? minimumStock,
    double? maximumStock,
    double? unitPrice,
    DateTime? lastUpdated,
    String? supplier,
    String? notes,
  }) {
    return Ingredient(
      id: id,
      name: name ?? this.name,
      unit: unit ?? this.unit,
      currentStock: currentStock ?? this.currentStock,
      minimumStock: minimumStock ?? this.minimumStock,
      maximumStock: maximumStock ?? this.maximumStock,
      unitPrice: unitPrice ?? this.unitPrice,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      supplier: supplier ?? this.supplier,
      notes: notes ?? this.notes,
    );
  }
}

