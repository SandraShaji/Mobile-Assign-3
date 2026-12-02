import 'food_item.dart';

/// Result of trying to add an item to an [OrderSelection].
enum AddResult { added, noTarget, overTarget }

/// Holds the selected items and enforces the daily target cost.
class OrderSelection {
  OrderSelection({this.targetCost, Iterable<FoodItem> items = const []})
    : _items = [...items];

  double? targetCost;
  final List<FoodItem> _items;

  List<FoodItem> get items => List.unmodifiable(_items);

  bool get isEmpty => _items.isEmpty;

  double get total => _roundCents(_items.fold(0, (sum, i) => sum + i.cost));

  double get remaining => _roundCents((targetCost ?? 0) - total);

  bool get isOverTarget => targetCost != null && total > targetCost! + 0.001;

  bool contains(FoodItem item) => _items.any((i) => i.id == item.id);

  bool canAdd(FoodItem item) =>
      targetCost != null && total + item.cost <= targetCost! + 0.001;

  /// Adds [item] if it fits under the target and reports what happened.
  AddResult add(FoodItem item) {
    if (targetCost == null) return AddResult.noTarget;
    if (!canAdd(item)) return AddResult.overTarget;
    _items.add(item);
    return AddResult.added;
  }

  void remove(FoodItem item) => _items.removeWhere((i) => i.id == item.id);

  void clear() => _items.clear();

  void replaceAll(Iterable<FoodItem> items) {
    _items
      ..clear()
      ..addAll(items);
  }

  double totalWith(FoodItem item) => _roundCents(total + item.cost);

  static double _roundCents(double value) => (value * 100).round() / 100;
}
