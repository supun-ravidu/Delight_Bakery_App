import 'package:flutter/material.dart';
import '../models/ingredient.dart';
import '../services/inventory_service.dart';

class InventoryManagementScreen extends StatefulWidget {
  const InventoryManagementScreen({super.key});

  @override
  State<InventoryManagementScreen> createState() => _InventoryManagementScreenState();
}

class _InventoryManagementScreenState extends State<InventoryManagementScreen> with SingleTickerProviderStateMixin {
  final InventoryService _inventoryService = InventoryService();
  late TabController _tabController;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _showAddEditDialog({Ingredient? ingredient}) {
    final nameController = TextEditingController(text: ingredient?.name ?? '');
    final unitController = TextEditingController(text: ingredient?.unit ?? 'kg');
    final currentStockController = TextEditingController(
      text: ingredient?.currentStock.toString() ?? '0',
    );
    final minStockController = TextEditingController(
      text: ingredient?.minimumStock.toString() ?? '5',
    );
    final maxStockController = TextEditingController(
      text: ingredient?.maximumStock.toString() ?? '100',
    );
    final priceController = TextEditingController(
      text: ingredient?.unitPrice.toString() ?? '0',
    );
    final supplierController = TextEditingController(text: ingredient?.supplier ?? '');
    final notesController = TextEditingController(text: ingredient?.notes ?? '');

    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          ingredient == null ? 'Add Ingredient' : 'Edit Ingredient',
          style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.deepOrange),
        ),
        content: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Ingredient Name *',
                    prefixIcon: Icon(Icons.restaurant_menu),
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: unitController,
                  decoration: const InputDecoration(
                    labelText: 'Unit (kg, liters, pieces, etc.) *',
                    prefixIcon: Icon(Icons.scale),
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: currentStockController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Current Stock *',
                    prefixIcon: Icon(Icons.inventory),
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => double.tryParse(v ?? '') == null ? 'Invalid number' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: minStockController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Minimum Stock (Alert Level) *',
                    prefixIcon: Icon(Icons.warning_amber),
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => double.tryParse(v ?? '') == null ? 'Invalid number' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: maxStockController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Maximum Stock Capacity *',
                    prefixIcon: Icon(Icons.storage),
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => double.tryParse(v ?? '') == null ? 'Invalid number' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: priceController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Unit Price (\$) *',
                    prefixIcon: Icon(Icons.attach_money),
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => double.tryParse(v ?? '') == null ? 'Invalid number' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: supplierController,
                  decoration: const InputDecoration(
                    labelText: 'Supplier (Optional)',
                    prefixIcon: Icon(Icons.business),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: notesController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Notes (Optional)',
                    prefixIcon: Icon(Icons.notes),
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (formKey.currentState!.validate()) {
                final newIngredient = Ingredient(
                  id: ingredient?.id ?? '',
                  name: nameController.text.trim(),
                  unit: unitController.text.trim(),
                  currentStock: double.parse(currentStockController.text),
                  minimumStock: double.parse(minStockController.text),
                  maximumStock: double.parse(maxStockController.text),
                  unitPrice: double.parse(priceController.text),
                  lastUpdated: DateTime.now(),
                  supplier: supplierController.text.trim().isEmpty ? null : supplierController.text.trim(),
                  notes: notesController.text.trim().isEmpty ? null : notesController.text.trim(),
                );

                String? error;
                if (ingredient == null) {
                  error = await _inventoryService.addIngredient(newIngredient);
                } else {
                  error = await _inventoryService.updateIngredient(newIngredient);
                }

                if (mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(error ?? 'Ingredient ${ingredient == null ? 'added' : 'updated'} successfully!'),
                      backgroundColor: error == null ? Colors.green : Colors.red,
                    ),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.deepOrange),
            child: Text(ingredient == null ? 'Add' : 'Update'),
          ),
        ],
      ),
    );
  }

  void _showStockAdjustmentDialog(Ingredient ingredient) {
    final controller = TextEditingController();
    bool isAdding = true;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Adjust Stock', style: TextStyle(fontWeight: FontWeight.bold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${ingredient.name}\nCurrent Stock: ${ingredient.currentStock} ${ingredient.unit}',
                style: const TextStyle(fontSize: 16),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(value: true, label: Text('Add Stock'), icon: Icon(Icons.add)),
                  ButtonSegment(value: false, label: Text('Remove Stock'), icon: Icon(Icons.remove)),
                ],
                selected: {isAdding},
                onSelectionChanged: (Set<bool> newSelection) {
                  setDialogState(() {
                    isAdding = newSelection.first;
                  });
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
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
              onPressed: () async {
                final quantity = double.tryParse(controller.text);
                if (quantity != null && quantity > 0) {
                  String? error;
                  if (isAdding) {
                    error = await _inventoryService.addStock(ingredient.id, quantity);
                  } else {
                    error = await _inventoryService.deductStock(ingredient.id, quantity);
                  }

                  if (mounted) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(error ?? 'Stock ${isAdding ? 'added' : 'deducted'} successfully!'),
                        backgroundColor: error == null ? Colors.green : Colors.red,
                      ),
                    );
                  }
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: isAdding ? Colors.green : Colors.red),
              child: const Text('Confirm'),
            ),
          ],
        ),
      ),
    );
  }

  void _deleteIngredient(Ingredient ingredient) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Ingredient'),
        content: Text('Are you sure you want to delete "${ingredient.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final error = await _inventoryService.deleteIngredient(ingredient.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error ?? 'Ingredient deleted successfully!'),
            backgroundColor: error == null ? Colors.green : Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventory Management', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: Colors.deepOrange,
        iconTheme: const IconThemeData(color: Colors.white),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(icon: Icon(Icons.inventory_2), text: 'All'),
            Tab(icon: Icon(Icons.warning), text: 'Low Stock'),
            Tab(icon: Icon(Icons.error), text: 'Out of Stock'),
          ],
        ),
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search ingredients...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: Colors.grey[100],
              ),
              onChanged: (value) => setState(() => _searchQuery = value.toLowerCase()),
            ),
          ),
          // Tab Content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildAllIngredientsTab(),
                _buildLowStockTab(),
                _buildOutOfStockTab(),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddEditDialog(),
        backgroundColor: Colors.deepOrange,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Add Ingredient', style: TextStyle(color: Colors.white)),
      ),
    );
  }

  Widget _buildAllIngredientsTab() {
    return StreamBuilder<List<Ingredient>>(
      stream: _inventoryService.getAllIngredients(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        var ingredients = snapshot.data ?? [];
        if (_searchQuery.isNotEmpty) {
          ingredients = ingredients.where((i) => i.name.toLowerCase().contains(_searchQuery)).toList();
        }

        if (ingredients.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.inventory_2_outlined, size: 80, color: Colors.grey[400]),
                const SizedBox(height: 16),
                Text('No ingredients yet', style: TextStyle(fontSize: 18, color: Colors.grey[600])),
                const SizedBox(height: 8),
                Text('Add your first ingredient below', style: TextStyle(color: Colors.grey[500])),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: ingredients.length,
          itemBuilder: (context, index) => _buildIngredientCard(ingredients[index]),
        );
      },
    );
  }

  Widget _buildLowStockTab() {
    return StreamBuilder<List<Ingredient>>(
      stream: _inventoryService.getLowStockIngredients(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final ingredients = snapshot.data ?? [];

        if (ingredients.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.check_circle, size: 80, color: Colors.green[400]),
                const SizedBox(height: 16),
                const Text('All stock levels are good!', style: TextStyle(fontSize: 18, color: Colors.green)),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: ingredients.length,
          itemBuilder: (context, index) => _buildIngredientCard(ingredients[index]),
        );
      },
    );
  }

  Widget _buildOutOfStockTab() {
    return StreamBuilder<List<Ingredient>>(
      stream: _inventoryService.getOutOfStockIngredients(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final ingredients = snapshot.data ?? [];

        if (ingredients.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.check_circle, size: 80, color: Colors.green[400]),
                const SizedBox(height: 16),
                const Text('No out of stock items!', style: TextStyle(fontSize: 18, color: Colors.green)),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: ingredients.length,
          itemBuilder: (context, index) => _buildIngredientCard(ingredients[index]),
        );
      },
    );
  }

  Widget _buildIngredientCard(Ingredient ingredient) {
    Color statusColor = ingredient.isOutOfStock
        ? Colors.red
        : ingredient.isLowStock
            ? Colors.orange
            : Colors.green;

    return Card(
      elevation: 3,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.inventory_2, color: statusColor, size: 28),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ingredient.name,
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: statusColor,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          ingredient.stockStatus,
                          style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ),
                PopupMenuButton(
                  itemBuilder: (context) => [
                    const PopupMenuItem(value: 'adjust', child: Row(children: [Icon(Icons.tune), SizedBox(width: 8), Text('Adjust Stock')])),
                    const PopupMenuItem(value: 'edit', child: Row(children: [Icon(Icons.edit), SizedBox(width: 8), Text('Edit')])),
                    const PopupMenuItem(value: 'delete', child: Row(children: [Icon(Icons.delete, color: Colors.red), SizedBox(width: 8), Text('Delete', style: TextStyle(color: Colors.red))])),
                  ],
                  onSelected: (value) {
                    if (value == 'adjust') _showStockAdjustmentDialog(ingredient);
                    if (value == 'edit') _showAddEditDialog(ingredient: ingredient);
                    if (value == 'delete') _deleteIngredient(ingredient);
                  },
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Stock Progress Bar
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Stock: ${ingredient.currentStock} / ${ingredient.maximumStock} ${ingredient.unit}'),
                    Text('${ingredient.stockPercentage.toStringAsFixed(0)}%', style: TextStyle(color: statusColor, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: ingredient.stockPercentage / 100,
                    backgroundColor: Colors.grey[200],
                    color: statusColor,
                    minHeight: 8,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Additional Info
            Wrap(
              spacing: 16,
              runSpacing: 8,
              children: [
                _buildInfoChip(Icons.warning_amber, 'Min: ${ingredient.minimumStock} ${ingredient.unit}', Colors.orange),
                _buildInfoChip(Icons.attach_money, '\$${ingredient.unitPrice}/${ingredient.unit}', Colors.green),
                if (ingredient.supplier != null)
                  _buildInfoChip(Icons.business, ingredient.supplier!, Colors.blue),
              ],
            ),
            if (ingredient.notes != null && ingredient.notes!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text('Notes: ${ingredient.notes}', style: TextStyle(color: Colors.grey[600], fontSize: 12)),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(label, style: TextStyle(fontSize: 12, color: color)),
        ],
      ),
    );
  }
}

