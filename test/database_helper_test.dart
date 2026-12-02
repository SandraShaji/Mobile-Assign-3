import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:chipotle_planner/data/database_helper.dart';
import 'package:chipotle_planner/data/seed_data.dart';
import 'package:chipotle_planner/models/food_item.dart';
import 'package:chipotle_planner/models/order_plan.dart';

void main() {
  late DatabaseHelper db;

  setUpAll(sqfliteFfiInit);

  setUp(() {
    db = DatabaseHelper.forTesting(
      databaseFactoryFfiNoIsolate,
      inMemoryDatabasePath,
    );
  });

  tearDown(() => db.close());

  test(
    'database is seeded with at least 20 food items on first open',
    () async {
      final items = await db.getFoodItems();
      expect(items.length, seedFoodItems.length);
      expect(items.length, greaterThanOrEqualTo(20));
      expect(items.every((item) => item.id != null && item.cost > 0), isTrue);
    },
  );

  Future<OrderPlan> makePlan(DateTime date, {int itemCount = 2}) async {
    final menu = await db.getFoodItems();
    return OrderPlan(
      date: date,
      targetCost: 30,
      items: menu.take(itemCount).map(OrderPlanItem.fromFoodItem).toList(),
    );
  }

  test('saves an order plan and finds it by date', () async {
    final plan = await makePlan(DateTime(2026, 12, 1));
    final id = await db.insertOrderPlan(plan);

    final found = await db.getOrderPlanByDate(DateTime(2026, 12, 1));
    expect(found, isNotNull);
    expect(found!.id, id);
    expect(found.items.length, 2);
    expect(found.total, plan.total);
  });

  test('query returns null when no plan exists for the date', () async {
    expect(await db.getOrderPlanByDate(DateTime(2030, 1, 1)), isNull);
  });

  test('lists order plans by date, newest first', () async {
    await db.insertOrderPlan(await makePlan(DateTime(2026, 11, 20)));
    await db.insertOrderPlan(await makePlan(DateTime(2026, 12, 3)));
    await db.insertOrderPlan(await makePlan(DateTime(2026, 11, 28)));

    final dates = (await db.getOrderPlans()).map((p) => p.date).toList();
    expect(dates, [
      DateTime(2026, 12, 3),
      DateTime(2026, 11, 28),
      DateTime(2026, 11, 20),
    ]);
  });

  test('a second plan for the same date is rejected', () async {
    await db.insertOrderPlan(await makePlan(DateTime(2026, 12, 1)));
    expect(
      db.insertOrderPlan(await makePlan(DateTime(2026, 12, 1))),
      throwsA(isA<DuplicatePlanDateException>()),
    );
  });

  group('food item CRUD', () {
    test('adds, updates and deletes a food item', () async {
      final id = await db.insertFoodItem(
        const FoodItem(
          name: 'Pollo Asado Bowl',
          category: 'Entrees',
          cost: 13.5,
        ),
      );
      var items = await db.getFoodItems();
      expect(items.length, seedFoodItems.length + 1);

      await db.updateFoodItem(
        const FoodItem(
          name: 'Pollo Asado Bowl',
          category: 'Entrees',
          cost: 14,
        ).copyWith(id: id),
      );
      items = await db.getFoodItems();
      expect(items.firstWhere((i) => i.id == id).cost, 14);

      await db.deleteFoodItem(id);
      items = await db.getFoodItems();
      expect(items.any((i) => i.id == id), isFalse);
    });

    test('deleting a food item keeps it in existing plans', () async {
      final plan = await makePlan(DateTime(2026, 12, 1), itemCount: 1);
      await db.insertOrderPlan(plan);
      await db.deleteFoodItem(plan.items.first.foodItemId!);

      final saved = (await db.getOrderPlanByDate(DateTime(2026, 12, 1)))!;
      expect(saved.items.single.name, plan.items.first.name);
      expect(saved.items.single.foodItemId, isNull);
    });
  });

  group('order plan update/delete', () {
    test('updates the date, target and items of a plan', () async {
      final id = await db.insertOrderPlan(
        await makePlan(DateTime(2026, 12, 1)),
      );
      final menu = await db.getFoodItems();

      await db.updateOrderPlan(
        OrderPlan(
          id: id,
          date: DateTime(2026, 12, 5),
          targetCost: 50,
          items: menu.skip(5).take(3).map(OrderPlanItem.fromFoodItem).toList(),
        ),
      );

      expect(await db.getOrderPlanByDate(DateTime(2026, 12, 1)), isNull);
      final updated = (await db.getOrderPlanByDate(DateTime(2026, 12, 5)))!;
      expect(updated.id, id);
      expect(updated.targetCost, 50);
      expect(updated.items.length, 3);
    });

    test('deleting a plan removes it and its items', () async {
      final id = await db.insertOrderPlan(
        await makePlan(DateTime(2026, 12, 1)),
      );
      await db.deleteOrderPlan(id);

      expect(await db.getOrderPlans(), isEmpty);
      final raw = await (await db.database).query(
        DatabaseHelper.tableOrderPlanItems,
      );
      expect(raw, isEmpty);
    });
  });
}
