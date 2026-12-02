import 'package:material_ui/material_ui.dart';

import '../data/database_helper.dart';
import '../models/food_item.dart';
import '../utils/formatters.dart';
import '../widgets/category_header.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/food_item_dialog.dart';

/// Lists food items by category and lets the user add, edit and delete them.
class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  final DatabaseHelper _db = DatabaseHelper.instance;
  late Future<List<FoodItem>> _itemsFuture;

  @override
  void initState() {
    super.initState();
    _itemsFuture = _db.getFoodItems();
    _db.changes.addListener(_reload);
  }

  @override
  void dispose() {
    _db.changes.removeListener(_reload);
    super.dispose();
  }

  /// Re-queries the menu after any database change.
  void _reload() {
    if (!mounted) return;
    setState(() {
      _itemsFuture = _db.getFoodItems();
    });
  }

  /// Opens the form to add a new item and inserts it.
  Future<void> _addItem() async {
    final item = await showFoodItemDialog(context);
    if (item == null) return;
    await _db.insertFoodItem(item);
    _showMessage('Added ${item.name}.');
  }

  /// Opens the form pre-filled with [item] and saves the changes.
  Future<void> _editItem(FoodItem item) async {
    final updated = await showFoodItemDialog(context, existing: item);
    if (updated == null) return;
    await _db.updateFoodItem(updated);
    _showMessage('Updated ${updated.name}.');
  }

  /// Confirms, then deletes [item] from the menu.
  Future<void> _deleteItem(FoodItem item) async {
    final confirmed = await confirmDelete(
      context,
      title: 'Delete food item?',
      message:
          'Remove "${item.name}" from the menu? '
          'Saved order plans keep their copy of it.',
    );
    if (!confirmed) return;
    await _db.deleteFoodItem(item.id!);
    _showMessage('Deleted ${item.name}.');
  }

  void _showMessage(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('addFoodButton'),
        heroTag: 'addFood',
        onPressed: _addItem,
        icon: const Icon(Icons.add),
        label: const Text('Add item'),
      ),
      body: FutureBuilder<List<FoodItem>>(
        future: _itemsFuture,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text('Could not load menu: ${snapshot.error}'),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final items = snapshot.data!;
          if (items.isEmpty) {
            return const Center(child: Text('The menu is empty.'));
          }
          return _buildGroupedList(items);
        },
      ),
    );
  }

  Widget _buildGroupedList(List<FoodItem> items) {
    final rows = <Widget>[];
    String? currentCategory;
    for (final item in items) {
      if (item.category != currentCategory) {
        currentCategory = item.category;
        rows.add(CategoryHeader(title: currentCategory));
      }
      rows.add(
        Card(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: ListTile(
            contentPadding: const EdgeInsets.only(left: 16, right: 4),
            title: Text(item.name),
            subtitle: Text(
              formatMoney(item.cost),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            onTap: () => _editItem(item),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: 'Edit',
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () => _editItem(item),
                ),
                IconButton(
                  tooltip: 'Delete',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _deleteItem(item),
                ),
              ],
            ),
          ),
        ),
      );
    }
    return ListView(padding: const EdgeInsets.only(bottom: 88), children: rows);
  }
}
