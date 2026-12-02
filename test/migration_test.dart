import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:chipotle_planner/data/database_helper.dart';

void main() {
  setUpAll(sqfliteFfiInit);

  test('upgrading a version 1 database adds the order plan tables', () async {
    final factory = databaseFactoryFfiNoIsolate;
    final path = '${await factory.getDatabasesPath()}/migration_test.db';
    await factory.deleteDatabase(path);

    final v1 = await factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, _) => db.execute(
          'CREATE TABLE food_items (id INTEGER PRIMARY KEY AUTOINCREMENT, '
          'name TEXT NOT NULL, category TEXT NOT NULL, cost REAL NOT NULL)',
        ),
      ),
    );
    await v1.close();

    final helper = DatabaseHelper.forTesting(factory, path);
    expect(await helper.getOrderPlans(), isEmpty);
    await helper.close();
    await factory.deleteDatabase(path);
  });
}
