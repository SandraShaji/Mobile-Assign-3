import 'package:material_ui/material_ui.dart';

import '../data/seed_data.dart';
import '../models/food_item.dart';

/// Shows the add/edit food item form and returns the item, or null.
Future<FoodItem?> showFoodItemDialog(
  BuildContext context, {
  FoodItem? existing,
}) {
  return showDialog<FoodItem>(
    context: context,
    builder: (_) => _FoodItemDialog(existing: existing),
  );
}

class _FoodItemDialog extends StatefulWidget {
  const _FoodItemDialog({this.existing});

  final FoodItem? existing;

  @override
  State<_FoodItemDialog> createState() => _FoodItemDialogState();
}

class _FoodItemDialogState extends State<_FoodItemDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _costController;
  late String _category;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final item = widget.existing;
    _nameController = TextEditingController(text: item?.name ?? '');
    _costController = TextEditingController(
      text: item == null ? '' : item.cost.toStringAsFixed(2),
    );
    _category = item?.category ?? MenuCategory.entrees;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _costController.dispose();
    super.dispose();
  }

  /// Validates the form and closes the dialog with the resulting item.
  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final cost = double.parse(_costController.text.trim());
    Navigator.of(context).pop(
      FoodItem(
        id: widget.existing?.id,
        name: _nameController.text.trim(),
        category: _category,
        cost: (cost * 100).round() / 100,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final categories = {...MenuCategory.all, _category}.toList();
    return AlertDialog(
      title: Text(_isEditing ? 'Edit food item' : 'Add food item'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              key: const Key('foodNameField'),
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Name'),
              validator: (value) => (value == null || value.trim().isEmpty)
                  ? 'Enter a name'
                  : null,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _category,
              decoration: const InputDecoration(labelText: 'Category'),
              items: [
                for (final c in categories)
                  DropdownMenuItem(value: c, child: Text(c)),
              ],
              onChanged: (value) => setState(() => _category = value!),
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const Key('foodCostField'),
              controller: _costController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Cost',
                prefixText: '\$ ',
              ),
              validator: (value) {
                final cost = double.tryParse(value?.trim() ?? '');
                if (cost == null || cost <= 0) return 'Enter a cost above 0';
                return null;
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          key: const Key('saveFoodButton'),
          onPressed: _submit,
          child: Text(_isEditing ? 'Update' : 'Add'),
        ),
      ],
    );
  }
}
