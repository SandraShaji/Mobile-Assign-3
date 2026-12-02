import 'package:material_ui/material_ui.dart';

import '../data/database_helper.dart';
import '../models/food_item.dart';
import '../models/order_plan.dart';
import '../models/order_selection.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/category_header.dart';

/// Lets the user enter a daily target cost, pick a date and choose food items.
class PlannerScreen extends StatefulWidget {
  const PlannerScreen({super.key, this.planToEdit, this.onSaved});

  final OrderPlan? planToEdit;
  final VoidCallback? onSaved;

  @override
  State<PlannerScreen> createState() => _PlannerScreenState();
}

class _PlannerScreenState extends State<PlannerScreen> {
  final DatabaseHelper _db = DatabaseHelper.instance;
  final TextEditingController _targetController = TextEditingController();
  final OrderSelection _selection = OrderSelection();

  DateTime _selectedDate = DateUtils.dateOnly(DateTime.now());
  List<FoodItem> _menu = const [];
  bool _loading = true;
  bool _saving = false;

  bool get _isEditing => widget.planToEdit != null;

  @override
  void initState() {
    super.initState();
    final plan = widget.planToEdit;
    if (plan != null) {
      _selectedDate = plan.date;
      _selection.targetCost = plan.targetCost;
      _targetController.text = plan.targetCost.toStringAsFixed(2);
    }
    _db.changes.addListener(_loadMenu);
    _loadMenu(initial: true);
  }

  @override
  void dispose() {
    _db.changes.removeListener(_loadMenu);
    _targetController.dispose();
    super.dispose();
  }

  /// Loads the menu and refreshes the selected items.
  Future<void> _loadMenu({bool initial = false}) async {
    final items = await _db.getFoodItems();
    if (!mounted) return;
    final byId = {for (final item in items) item.id: item};
    final plan = widget.planToEdit;
    setState(() {
      _menu = items;
      _loading = false;
      if (initial && plan != null) {
        _selection.replaceAll(
          plan.items.map((i) => byId[i.foodItemId]).whereType<FoodItem>(),
        );
      } else {
        _selection.replaceAll(
          _selection.items.map((i) => byId[i.id]).whereType<FoodItem>(),
        );
      }
    });
  }

  /// Parses the target cost field; invalid or empty input means "no target".
  void _onTargetChanged(String value) {
    final parsed = double.tryParse(value.trim());
    setState(() {
      _selection.targetCost = (parsed != null && parsed > 0) ? parsed : null;
    });
  }

  /// Opens the Material date picker and stores the chosen day.
  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      setState(() => _selectedDate = DateUtils.dateOnly(picked));
    }
  }

  /// Selects or deselects an item, refusing selections that exceed the target.
  void _toggleItem(FoodItem item) {
    if (_selection.contains(item)) {
      setState(() => _selection.remove(item));
      return;
    }
    final result = _selection.add(item);
    switch (result) {
      case AddResult.added:
        setState(() {});
      case AddResult.noTarget:
        _showMessage('Enter a target cost for the day first.');
      case AddResult.overTarget:
        _showMessage(
          'Can\'t add ${item.name}: total would be '
          '${formatMoney(_selection.totalWith(item))}, over your '
          '${formatMoney(_selection.targetCost!)} target.',
          isError: true,
        );
    }
  }

  /// Validates the selection and saves it as an order plan for the chosen date.
  Future<void> _savePlan() async {
    final target = _selection.targetCost;
    if (target == null) {
      _showMessage('Enter a target cost for the day first.', isError: true);
      return;
    }
    if (_selection.isEmpty) {
      _showMessage('Select at least one food item.', isError: true);
      return;
    }
    if (_selection.isOverTarget) {
      _showMessage('Your selection is over the target cost.', isError: true);
      return;
    }

    final plan = OrderPlan(
      id: widget.planToEdit?.id,
      date: _selectedDate,
      targetCost: target,
      items: _selection.items.map(OrderPlanItem.fromFoodItem).toList(),
    );

    setState(() => _saving = true);
    try {
      if (_isEditing) {
        await _db.updateOrderPlan(plan);
      } else {
        await _db.insertOrderPlan(plan);
      }
      if (!mounted) return;
      _showMessage(
        'Order plan ${_isEditing ? 'updated' : 'saved'} for '
        '${formatDisplayDate(_selectedDate)} (${formatMoney(plan.total)}).',
      );
      if (_isEditing) {
        widget.onSaved?.call();
      } else {
        setState(_selection.clear);
      }
    } on DuplicatePlanDateException catch (e) {
      _showMessage(e.toString(), isError: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _showMessage(String text, {bool isError = false}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(text),
          backgroundColor: isError ? AppColors.chiliRed : null,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    return Column(
      children: [
        _buildInputs(),
        _buildSummaryBar(),
        _buildSaveBar(),
        Expanded(child: _buildItemList()),
      ],
    );
  }

  Widget _buildSaveBar() {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
        child: Row(
          children: [
            OutlinedButton(
              onPressed: _selection.isEmpty
                  ? null
                  : () => setState(_selection.clear),
              child: const Text('Clear'),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton.icon(
                key: const Key('savePlanButton'),
                onPressed: _saving ? null : _savePlan,
                icon: const Icon(Icons.save),
                label: Text(
                  '${_isEditing ? 'Update' : 'Save'} plan '
                  '(${_selection.items.length} items)',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputs() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              key: const Key('targetCostField'),
              controller: _targetController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Target cost per day',
                prefixText: '\$ ',
              ),
              onChanged: _onTargetChanged,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: OutlinedButton.icon(
              key: const Key('pickDateButton'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
                backgroundColor: Colors.white,
              ),
              onPressed: _pickDate,
              icon: const Icon(Icons.calendar_month),
              label: Text(formatDisplayDate(_selectedDate)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryBar() {
    final target = _selection.targetCost;
    final over = _selection.isOverTarget;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: over ? AppColors.chiliRed : AppColors.adoboBrown,
        borderRadius: BorderRadius.circular(10),
      ),
      child: DefaultTextStyle(
        style: const TextStyle(color: Colors.white, fontSize: 15),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                'Total: ${formatMoney(_selection.total)}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                target == null
                    ? 'No target set'
                    : over
                    ? 'Over target by ${formatMoney(-_selection.remaining)}'
                    : 'Remaining: ${formatMoney(_selection.remaining)}',
                textAlign: TextAlign.right,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildItemList() {
    final rows = <Widget>[];
    String? currentCategory;
    for (final item in _menu) {
      if (item.category != currentCategory) {
        currentCategory = item.category;
        rows.add(CategoryHeader(title: currentCategory));
      }
      final selected = _selection.contains(item);
      final fits = selected || _selection.canAdd(item);
      rows.add(
        CheckboxListTile(
          value: selected,
          onChanged: (_) => _toggleItem(item),
          activeColor: AppColors.chiliRed,
          title: Text(
            item.name,
            style: TextStyle(color: fits ? null : Colors.black38),
          ),
          subtitle: (!fits && _selection.targetCost != null)
              ? const Text('Over target')
              : null,
          secondary: Text(
            formatMoney(item.cost),
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: fits ? null : Colors.black38,
            ),
          ),
        ),
      );
    }
    return ListView(children: rows);
  }
}
