import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/food_item.dart';
import '../models/order_plan.dart';
import '../utils/formatters.dart';
import 'seed_data.dart';

/// Thrown when saving a plan for a date that already has one.
class DuplicatePlanDateException implements Exception {
  const DuplicatePlanDateException(this.date);
  final DateTime date;

  @override
  String toString() =>
      'An order plan already exists for ${formatDisplayDate(date)}.';
}

/// Single access point to the app's local SQLite database.
class DatabaseHelper {
  DatabaseHelper._(this._factory, this._path);

  static final DatabaseHelper instance = DatabaseHelper._(
    databaseFactory,
    null,
  );

  /// Creates a helper with a custom database factory and path (for tests).
  factory DatabaseHelper.forTesting(DatabaseFactory factory, String path) =>
      DatabaseHelper._(factory, path);

  static const String _dbName = 'chipotle_planner.db';
  static const int _dbVersion = 2;

  static const String tableFoodItems = 'food_items';
  static const String tableOrderPlans = 'order_plans';
  static const String tableOrderPlanItems = 'order_plan_items';

  final ValueNotifier<int> changes = ValueNotifier<int>(0);

  final DatabaseFactory _factory;
  final String? _path;
  Database? _database;

  /// Returns the open database, opening it on first use.
  Future<Database> get database async {
    return _database ??= await _open();
  }

  Future<Database> _open() async {
    final path = _path ?? p.join(await _factory.getDatabasesPath(), _dbName);
    return _factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: _dbVersion,
        onConfigure: _onConfigure,
        onCreate: _onCreate,
        onUpgrade: _onUpgrade,
      ),
    );
  }

  /// Turns on foreign key support for this connection.
  Future<void> _onConfigure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  /// Creates the schema and seeds the menu on a fresh install.
  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $tableFoodItems (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        category TEXT NOT NULL,
        cost REAL NOT NULL CHECK (cost >= 0)
      )
    ''');
    await _createOrderPlanTables(db);
    await _seedFoodItems(db);
  }

  /// Migrates an existing database (e.g. installed from an earlier build).
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await _createOrderPlanTables(db);
    }
  }

  /// Creates the order_plans and order_plan_items tables.
  Future<void> _createOrderPlanTables(DatabaseExecutor db) async {
    await db.execute('''
      CREATE TABLE $tableOrderPlans (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        plan_date TEXT NOT NULL UNIQUE,
        target_cost REAL NOT NULL CHECK (target_cost > 0)
      )
    ''');
    await db.execute('''
      CREATE TABLE $tableOrderPlanItems (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        plan_id INTEGER NOT NULL
          REFERENCES $tableOrderPlans(id) ON DELETE CASCADE,
        food_item_id INTEGER
          REFERENCES $tableFoodItems(id) ON DELETE SET NULL,
        item_name TEXT NOT NULL,
        item_cost REAL NOT NULL
      )
    ''');
    await db.execute(
      'CREATE INDEX idx_plan_items_plan ON $tableOrderPlanItems(plan_id)',
    );
  }

  /// Inserts the default Chipotle menu in a single batch.
  Future<void> _seedFoodItems(DatabaseExecutor db) async {
    final batch = db.batch();
    for (final item in seedFoodItems) {
      batch.insert(tableFoodItems, item.toMap());
    }
    await batch.commit(noResult: true);
  }

  /// Returns all menu items ordered by category, then name.
  Future<List<FoodItem>> getFoodItems() async {
    final db = await database;
    final categoryRank = [
      for (var i = 0; i < MenuCategory.all.length; i++)
        "WHEN '${MenuCategory.all[i]}' THEN $i",
    ].join(' ');
    final rows = await db.query(
      tableFoodItems,
      orderBy:
          'CASE category $categoryRank ELSE ${MenuCategory.all.length} '
          'END, category COLLATE NOCASE, name COLLATE NOCASE',
    );
    return rows.map(FoodItem.fromMap).toList();
  }

  /// Adds a new menu item and returns its generated id.
  Future<int> insertFoodItem(FoodItem item) async {
    final db = await database;
    final id = await db.insert(tableFoodItems, item.toMap()..remove('id'));
    _notifyChanged();
    return id;
  }

  /// Updates the name, category and cost of an existing menu item.
  Future<int> updateFoodItem(FoodItem item) async {
    final db = await database;
    final count = await db.update(
      tableFoodItems,
      item.toMap(),
      where: 'id = ?',
      whereArgs: [item.id],
    );
    _notifyChanged();
    return count;
  }

  /// Deletes a menu item; saved plans keep their copy of it.
  Future<int> deleteFoodItem(int id) async {
    final db = await database;
    final count = await db.delete(
      tableFoodItems,
      where: 'id = ?',
      whereArgs: [id],
    );
    _notifyChanged();
    return count;
  }

  /// Saves a new plan and its items in one transaction and returns its id.
  Future<int> insertOrderPlan(OrderPlan plan) async {
    final db = await database;
    try {
      final id = await db.transaction((txn) async {
        final planId = await txn.insert(tableOrderPlans, plan.toMap());
        await _insertPlanItems(txn, planId, plan.items);
        return planId;
      });
      _notifyChanged();
      return id;
    } on DatabaseException catch (e) {
      if (e.isUniqueConstraintError()) {
        throw DuplicatePlanDateException(plan.date);
      }
      rethrow;
    }
  }

  Future<void> _insertPlanItems(
    DatabaseExecutor txn,
    int planId,
    List<OrderPlanItem> items,
  ) async {
    final batch = txn.batch();
    for (final item in items) {
      batch.insert(tableOrderPlanItems, item.toMap(planId));
    }
    await batch.commit(noResult: true);
  }

  /// Returns the plan saved for [date], or null if none.
  Future<OrderPlan?> getOrderPlanByDate(DateTime date) async {
    final db = await database;
    final rows = await db.query(
      tableOrderPlans,
      where: 'plan_date = ?',
      whereArgs: [toStorageDate(date)],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    final items = await _getPlanItems(db, rows.first['id'] as int);
    return OrderPlan.fromMap(rows.first, items);
  }

  /// Returns every saved plan, newest date first.
  Future<List<OrderPlan>> getOrderPlans() async {
    final db = await database;
    final planRows = await db.query(tableOrderPlans, orderBy: 'plan_date DESC');
    final itemRows = await db.query(tableOrderPlanItems, orderBy: 'id');
    final itemsByPlan = <int, List<OrderPlanItem>>{};
    for (final row in itemRows) {
      itemsByPlan
          .putIfAbsent(row['plan_id'] as int, () => [])
          .add(OrderPlanItem.fromMap(row));
    }
    return planRows
        .map((row) => OrderPlan.fromMap(row, itemsByPlan[row['id']] ?? []))
        .toList();
  }

  Future<List<OrderPlanItem>> _getPlanItems(Database db, int planId) async {
    final rows = await db.query(
      tableOrderPlanItems,
      where: 'plan_id = ?',
      whereArgs: [planId],
      orderBy: 'id',
    );
    return rows.map(OrderPlanItem.fromMap).toList();
  }

  /// Replaces a plan's date, target and items in one transaction.
  Future<void> updateOrderPlan(OrderPlan plan) async {
    final db = await database;
    try {
      await db.transaction((txn) async {
        await txn.update(
          tableOrderPlans,
          plan.toMap(),
          where: 'id = ?',
          whereArgs: [plan.id],
        );
        await txn.delete(
          tableOrderPlanItems,
          where: 'plan_id = ?',
          whereArgs: [plan.id],
        );
        await _insertPlanItems(txn, plan.id!, plan.items);
      });
      _notifyChanged();
    } on DatabaseException catch (e) {
      if (e.isUniqueConstraintError()) {
        throw DuplicatePlanDateException(plan.date);
      }
      rethrow;
    }
  }

  /// Deletes a plan; its items are removed by ON DELETE CASCADE.
  Future<int> deleteOrderPlan(int id) async {
    final db = await database;
    final count = await db.delete(
      tableOrderPlans,
      where: 'id = ?',
      whereArgs: [id],
    );
    _notifyChanged();
    return count;
  }

  void _notifyChanged() => changes.value++;

  Future<void> close() async {
    await _database?.close();
    _database = null;
  }
}
