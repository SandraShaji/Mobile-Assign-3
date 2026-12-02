import 'package:material_ui/material_ui.dart';

import '../data/database_helper.dart';
import '../models/food_item.dart';
import '../utils/formatters.dart';
import '../widgets/category_header.dart';

/// Lists food items and their costs by category.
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
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<FoodItem>>(
      future: _itemsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Could not load menu: ${snapshot.error}'));
        }
        final items = snapshot.data ?? const [];
        if (items.isEmpty) {
          return const Center(child: Text('The menu is empty.'));
        }
        return _buildGroupedList(items);
      },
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
            title: Text(item.name),
            trailing: Text(
              formatMoney(item.cost),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ),
      );
    }
    return ListView(padding: const EdgeInsets.only(bottom: 88), children: rows);
  }
}
