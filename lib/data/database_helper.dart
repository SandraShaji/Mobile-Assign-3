import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/food_item.dart';
import 'seed_data.dart';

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
  static const int _dbVersion = 1;

  static const String tableFoodItems = 'food_items';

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
      options: OpenDatabaseOptions(version: _dbVersion, onCreate: _onCreate),
    );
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
    await _seedFoodItems(db);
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
    final rows = await db.query(
      tableFoodItems,
      orderBy: 'category COLLATE NOCASE, name COLLATE NOCASE',
    );
    return rows.map(FoodItem.fromMap).toList();
  }

  Future<void> close() async {
    await _database?.close();
    _database = null;
  }
}
