import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:chipotle_planner/main.dart';

void main() {
  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfiNoIsolate;
    final dir = await databaseFactory.getDatabasesPath();
    await databaseFactory.deleteDatabase('$dir/chipotle_planner.db');
  });

  testWidgets('App shows the Chipotle Planner title and seeded menu', (
    tester,
  ) async {
    await tester.pumpWidget(const ChipotlePlannerApp());
    expect(find.text('CHIPOTLE PLANNER'), findsOneWidget);

    await pumpUntilFound(tester, find.text('ENTREES'));
    expect(find.text('ENTREES'), findsOneWidget);
  });
}

/// Pumps frames until [finder] matches.
Future<void> pumpUntilFound(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 50 && finder.evaluate().isEmpty; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump();
  }
}
