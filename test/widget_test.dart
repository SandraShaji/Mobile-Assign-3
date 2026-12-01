import 'package:flutter_test/flutter_test.dart';

import 'package:chipotle_planner/main.dart';

void main() {
  testWidgets('App shows the Chipotle Planner title', (tester) async {
    await tester.pumpWidget(const ChipotlePlannerApp());
    expect(find.text('CHIPOTLE PLANNER'), findsOneWidget);
  });
}
