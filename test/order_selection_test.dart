import 'package:flutter_test/flutter_test.dart';

import 'package:chipotle_planner/models/food_item.dart';
import 'package:chipotle_planner/models/order_selection.dart';

void main() {
  const burrito = FoodItem(
    id: 1,
    name: 'Chicken Burrito',
    category: 'Entrees',
    cost: 12.45,
  );
  const chipsGuac = FoodItem(
    id: 2,
    name: 'Chips & Guacamole',
    category: 'Sides',
    cost: 5.75,
  );
  const drink = FoodItem(
    id: 3,
    name: 'Fountain Drink',
    category: 'Drinks',
    cost: 3.05,
  );

  test('cannot add items before a target cost is set', () {
    final selection = OrderSelection();
    expect(selection.add(burrito), AddResult.noTarget);
    expect(selection.isEmpty, isTrue);
  });

  test('adds items while the total stays within the target', () {
    final selection = OrderSelection(targetCost: 20);
    expect(selection.add(burrito), AddResult.added);
    expect(selection.add(drink), AddResult.added);
    expect(selection.total, 15.50);
    expect(selection.remaining, 4.50);
  });

  test('rejects an item that would exceed the target', () {
    final selection = OrderSelection(targetCost: 17)..add(burrito);
    expect(selection.add(chipsGuac), AddResult.overTarget);
    expect(selection.items, [burrito]);
    expect(selection.add(drink), AddResult.added);
  });

  test('an item that exactly reaches the target is allowed', () {
    final selection = OrderSelection(targetCost: 15.50)..add(burrito);
    expect(selection.add(drink), AddResult.added);
    expect(selection.remaining, 0);
  });

  test('lowering the target below the total flags the selection', () {
    final selection = OrderSelection(targetCost: 20)..add(burrito);
    selection.targetCost = 10;
    expect(selection.isOverTarget, isTrue);
  });
}
