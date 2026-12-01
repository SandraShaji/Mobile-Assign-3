import 'package:material_ui/material_ui.dart';

import 'screens/home_screen.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const ChipotlePlannerApp());
}

/// Root widget: sets the app title and the Chipotle-inspired theme.
class ChipotlePlannerApp extends StatelessWidget {
  const ChipotlePlannerApp({super.key});

  static const String appName = 'Chipotle Order Planner';

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: appName,
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: const HomeScreen(),
    );
  }
}
