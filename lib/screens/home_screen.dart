import 'package:material_ui/material_ui.dart';

import '../widgets/app_logo.dart';
import 'menu_screen.dart';
import 'planner_screen.dart';
import 'plans_screen.dart';

/// App shell with a bottom navigation bar to switch between tabs.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tabIndex = 0;

  static const List<Widget> _tabs = [
    MenuScreen(),
    PlannerScreen(),
    PlansScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppLogo(size: 30),
            SizedBox(width: 10),
            Text('CHIPOTLE PLANNER'),
          ],
        ),
      ),
      body: IndexedStack(index: _tabIndex, children: _tabs),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (index) => setState(() => _tabIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.restaurant_menu),
            label: 'Menu',
          ),
          NavigationDestination(
            icon: Icon(Icons.edit_calendar),
            label: 'Plan Order',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long),
            label: 'My Plans',
          ),
        ],
      ),
    );
  }
}
