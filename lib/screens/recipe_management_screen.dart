import 'package:flutter/material.dart';
import '../models/cake.dart';
import '../models/ingredient.dart';
import '../models/cake_recipe.dart';
import '../services/cake_service.dart';
import '../services/inventory_service.dart';
import '../services/recipe_service.dart';

class RecipeManagementScreen extends StatefulWidget {
  const RecipeManagementScreen({super.key});

  @override
  State<RecipeManagementScreen> createState() => _RecipeManagementScreenState();
}

class _RecipeManagementScreenState extends State<RecipeManagementScreen> {
  final CakeService _cakeService = CakeService();
  final InventoryService _inventoryService = InventoryService();
  final RecipeService _recipeService = RecipeService();

  void _showRecipeDialog(Cake cake) async {
    // Load existing recipe
    final existingRecipe = await _recipeService.getRecipeByCakeId(cake.id);
    final List<CakeIngredient> selectedIngredients = existingRecipe?.ingredients ?? [];

    showDialog(
      context: context,
      builder: (context) => _RecipeDialog(
        cake: cake,
        initialIngredients: selectedIngredients,
        inventoryService: _inventoryService,
        recipeService: _recipeService,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Recipe Management',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: Colors.teal,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.teal.shade50, Colors.white],
          ),
        ),
        child: StreamBuilder<List<Cake>>(
          stream: _cakeService.getCakes(),
          builder: (context, cakeSnapshot) {
            if (cakeSnapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (cakeSnapshot.hasError) {
              return Center(child: Text('Error: ${cakeSnapshot.error}'));
            }

            final cakes = cakeSnapshot.data ?? [];

            if (cakes.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.cake_outlined, size: 80, color: Colors.grey[400]),
                    const SizedBox(height: 16),
                    Text('No cakes available', style: TextStyle(fontSize: 18, color: Colors.grey[600])),
                    const SizedBox(height: 8),
                    const Text('Add cakes first to create recipes'),
                  ],
                ),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: cakes.length,
              itemBuilder: (context, index) {
                final cake = cakes[index];
                return _buildCakeRecipeCard(cake);
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildCakeRecipeCard(Cake cake) {
    return FutureBuilder<CakeRecipe?>(
      future: _recipeService.getRecipeByCakeId(cake.id),
      builder: (context, recipeSnapshot) {
        final recipe = recipeSnapshot.data;
        final hasRecipe = recipe != null && recipe.ingredients.isNotEmpty;

        return Card(
          elevation: 4,
          margin: const EdgeInsets.only(bottom: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: InkWell(
            onTap: () => _showRecipeDialog(cake),
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(
                          cake.imageUrl,
                          width: 80,
                          height: 80,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              width: 80,
                              height: 80,
                              color: Colors.grey[300],
                              child: const Icon(Icons.cake, size: 40),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              cake.name,
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '\$${cake.price.toStringAsFixed(2)}',
                              style: TextStyle(fontSize: 16, color: Colors.teal[700], fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: hasRecipe ? Colors.green.shade100 : Colors.orange.shade100,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    hasRecipe ? Icons.check_circle : Icons.warning,
                                    size: 16,
                                    color: hasRecipe ? Colors.green.shade700 : Colors.orange.shade700,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    hasRecipe ? '${recipe.ingredients.length} Ingredients' : 'No Recipe',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: hasRecipe ? Colors.green.shade700 : Colors.orange.shade700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
                    ],
                  ),
                  if (hasRecipe) ...[
                    const Divider(height: 24),
                    const Text(
                      'Ingredients:',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: recipe.ingredients.map((ing) {
                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.teal.shade50,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.teal.shade200),
                          ),
                          child: Text(
                            '${ing.ingredientName}: ${ing.quantity} ${ing.unit}',
                            style: TextStyle(fontSize: 12, color: Colors.teal.shade900),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _RecipeDialog extends StatefulWidget {
  final Cake cake;
  final List<CakeIngredient> initialIngredients;
  final InventoryService inventoryService;
  final RecipeService recipeService;

  const _RecipeDialog({
    required this.cake,
    required this.initialIngredients,
    required this.inventoryService,
    required this.recipeService,
  });

  @override
  State<_RecipeDialog> createState() => _RecipeDialogState();
}

class _RecipeDialogState extends State<_RecipeDialog> {
  late List<CakeIngredient> _selectedIngredients;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _selectedIngredients = List.from(widget.initialIngredients);
  }

  void _addIngredient(Ingredient ingredient) {
    final controller = TextEditingController(text: '1');
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Add ${ingredient.name}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('How much ${ingredient.name} is needed?'),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Quantity',
                suffixText: ingredient.unit,
                border: const OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final quantity = double.tryParse(controller.text);
              if (quantity != null && quantity > 0) {
                setState(() {
                  _selectedIngredients.add(CakeIngredient(
                    ingredientId: ingredient.id,
                    ingredientName: ingredient.name,
                    quantity: quantity,
                    unit: ingredient.unit,
                  ));
                });
                Navigator.pop(context);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _removeIngredient(int index) {
    setState(() {
      _selectedIngredients.removeAt(index);
    });
  }

  void _editIngredientQuantity(int index) {
    final ingredient = _selectedIngredients[index];
    final controller = TextEditingController(text: ingredient.quantity.toString());

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Edit ${ingredient.ingredientName}'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: 'Quantity',
            suffixText: ingredient.unit,
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final quantity = double.tryParse(controller.text);
              if (quantity != null && quantity > 0) {
                setState(() {
                  _selectedIngredients[index] = CakeIngredient(
                    ingredientId: ingredient.ingredientId,
                    ingredientName: ingredient.ingredientName,
                    quantity: quantity,
                    unit: ingredient.unit,
                  );
                });
                Navigator.pop(context);
              }
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  Future<void> _saveRecipe() async {
    setState(() => _isLoading = true);

    try {
      final recipe = CakeRecipe(
        id: '', // Will be set by Firestore
        cakeId: widget.cake.id,
        cakeName: widget.cake.name,
        ingredients: _selectedIngredients,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final error = await widget.recipeService.saveRecipe(recipe);

      if (mounted) {
        if (error == null) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Recipe saved successfully!'),
              backgroundColor: Colors.green,
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(error), backgroundColor: Colors.red),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 600, maxHeight: 700),
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.teal.shade600, Colors.teal.shade400],
                ),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      widget.cake.imageUrl,
                      width: 50,
                      height: 50,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          width: 50,
                          height: 50,
                          color: Colors.white30,
                          child: const Icon(Icons.cake, color: Colors.white),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.cake.name,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const Text(
                          'Recipe',
                          style: TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, color: Colors.white),
                  ),
                ],
              ),
            ),
            // Selected Ingredients
            Expanded(
              child: _selectedIngredients.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.restaurant_menu, size: 60, color: Colors.grey[400]),
                          const SizedBox(height: 16),
                          Text('No ingredients added yet', style: TextStyle(color: Colors.grey[600])),
                          const SizedBox(height: 8),
                          const Text('Add ingredients from the list below', style: TextStyle(fontSize: 12)),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _selectedIngredients.length,
                      itemBuilder: (context, index) {
                        final ingredient = _selectedIngredients[index];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: Colors.teal.shade100,
                              child: Icon(Icons.inventory_2, color: Colors.teal.shade700),
                            ),
                            title: Text(ingredient.ingredientName),
                            subtitle: Text('${ingredient.quantity} ${ingredient.unit}'),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit, size: 20),
                                  onPressed: () => _editIngredientQuantity(index),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete, size: 20, color: Colors.red),
                                  onPressed: () => _removeIngredient(index),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
            const Divider(height: 1),
            // Add Ingredient Section
            Container(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Add Ingredients:',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 12),
                  StreamBuilder<List<Ingredient>>(
                    stream: widget.inventoryService.getAllIngredients(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      final allIngredients = snapshot.data ?? [];
                      final availableIngredients = allIngredients.where((ing) {
                        return !_selectedIngredients.any((sel) => sel.ingredientId == ing.id);
                      }).toList();

                      if (availableIngredients.isEmpty) {
                        return const Text('All ingredients added or no ingredients available');
                      }

                      return SizedBox(
                        height: 60,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: availableIngredients.length,
                          itemBuilder: (context, index) {
                            final ingredient = availableIngredients[index];
                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ActionChip(
                                avatar: const Icon(Icons.add, size: 18),
                                label: Text(ingredient.name),
                                onPressed: () => _addIngredient(ingredient),
                                backgroundColor: Colors.teal.shade50,
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            // Save Button
            Container(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _isLoading || _selectedIngredients.isEmpty ? null : _saveRecipe,
                  icon: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Icon(Icons.save),
                  label: Text(_isLoading ? 'Saving...' : 'Save Recipe'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

