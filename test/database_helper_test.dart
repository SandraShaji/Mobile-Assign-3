import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:chipotle_planner/data/database_helper.dart';
import 'package:chipotle_planner/data/seed_data.dart';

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
}
