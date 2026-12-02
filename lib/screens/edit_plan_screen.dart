import 'package:material_ui/material_ui.dart';

import '../models/order_plan.dart';
import 'planner_screen.dart';

/// Screen for updating a saved order plan using the planner in edit mode.
class EditPlanScreen extends StatelessWidget {
  const EditPlanScreen({super.key, required this.plan});

  final OrderPlan plan;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('EDIT ORDER PLAN')),
      body: PlannerScreen(
        planToEdit: plan,
        onSaved: () => Navigator.of(context).pop(),
      ),
    );
  }
}
