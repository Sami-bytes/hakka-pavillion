import 'package:flutter/material.dart';

import '../db/database_helper.dart';
import '../models/food_item.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/food_item_dialog.dart';

/// Lists all food items and lets the user add, edit, and delete them.
class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  late Future<List<FoodItem>> _menuFuture;

  @override
  void initState() {
    super.initState();
    _menuFuture = DatabaseHelper.instance.getFoodItems();
  }

  /// Re-queries the database so the list shows the latest changes.
  void _reload() {
    setState(() {
      _menuFuture = DatabaseHelper.instance.getFoodItems();
    });
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _addItem() async {
    final item = await showDialog<FoodItem>(
      context: context,
      builder: (context) => const FoodItemDialog(),
    );
    if (item == null) return; // cancelled
    final added = await DatabaseHelper.instance.insertFoodItem(item);
    if (!mounted) return;
    if (added) {
      _showMessage('Added ${item.name}.');
      _reload();
    } else {
      _showMessage('An item named "${item.name}" already exists.');
    }
  }

  Future<void> _editItem(FoodItem existing) async {
    final item = await showDialog<FoodItem>(
      context: context,
      builder: (context) => FoodItemDialog(existing: existing),
    );
    if (item == null) return;
    final updated = await DatabaseHelper.instance.updateFoodItem(item);
    if (!mounted) return;
    if (updated) {
      _showMessage('Updated ${item.name}.');
      _reload();
    } else {
      _showMessage('An item named "${item.name}" already exists.');
    }
  }

  Future<void> _deleteItem(FoodItem item) async {
    final confirmed = await confirmDelete(
      context,
      title: 'Delete ${item.name}?',
      message: 'It will be removed from the menu. '
          'Saved order plans keep their copy of this item.',
    );
    if (!confirmed) return;
    await DatabaseHelper.instance.deleteFoodItem(item.id!);
    if (!mounted) return;
    _showMessage('Deleted ${item.name}.');
    _reload();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Menu')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addItem,
        icon: const Icon(Icons.add),
        label: const Text('Add Item'),
      ),
      body: FutureBuilder<List<FoodItem>>(
        future: _menuFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Could not load menu: ${snapshot.error}'));
          }
          final items = snapshot.data!;
          if (items.isEmpty) {
            return const Center(child: Text('The menu is empty. Add an item!'));
          }
          return ListView.separated(
            padding: const EdgeInsets.only(bottom: 88), // room for the button
            itemCount: items.length,
            separatorBuilder: (context, index) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final item = items[index];
              return ListTile(
                title: Text(item.name),
                subtitle: const Text('Tap to edit'),
                onTap: () => _editItem(item),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      item.priceLabel,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline),
                      tooltip: 'Delete',
                      onPressed: () => _deleteItem(item),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}