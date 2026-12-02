import 'package:material_ui/material_ui.dart';

import '../widgets/app_logo.dart';
import 'menu_screen.dart';

/// Main screen of the app.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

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
      body: const MenuScreen(),
    );
  }
}
