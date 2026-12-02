import '../utils/formatters.dart';
import 'food_item.dart';

/// One food item inside a saved order plan.
class OrderPlanItem {
  const OrderPlanItem({
    this.foodItemId,
    required this.name,
    required this.cost,
  });

  final int? foodItemId;
  final String name;
  final double cost;

  factory OrderPlanItem.fromFoodItem(FoodItem item) =>
      OrderPlanItem(foodItemId: item.id, name: item.name, cost: item.cost);

  factory OrderPlanItem.fromMap(Map<String, Object?> map) => OrderPlanItem(
    foodItemId: map['food_item_id'] as int?,
    name: map['item_name'] as String,
    cost: (map['item_cost'] as num).toDouble(),
  );

  Map<String, Object?> toMap(int planId) => {
    'plan_id': planId,
    'food_item_id': foodItemId,
    'item_name': name,
    'item_cost': cost,
  };
}

/// A saved order plan: the chosen date, the target cost and the items.
class OrderPlan {
  const OrderPlan({
    this.id,
    required this.date,
    required this.targetCost,
    required this.items,
  });

  final int? id;
  final DateTime date;
  final double targetCost;
  final List<OrderPlanItem> items;

  double get total =>
      (items.fold<double>(0, (sum, i) => sum + i.cost) * 100).round() / 100;

  factory OrderPlan.fromMap(
    Map<String, Object?> map,
    List<OrderPlanItem> items,
  ) {
    return OrderPlan(
      id: map['id'] as int?,
      date: fromStorageDate(map['plan_date'] as String),
      targetCost: (map['target_cost'] as num).toDouble(),
      items: items,
    );
  }

  Map<String, Object?> toMap() => {
    if (id != null) 'id': id,
    'plan_date': toStorageDate(date),
    'target_cost': targetCost,
  };
}
