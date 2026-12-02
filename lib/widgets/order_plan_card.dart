import 'package:material_ui/material_ui.dart';

import '../models/order_plan.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';

/// Card showing a saved order plan: date, total vs target and its items.
class OrderPlanCard extends StatelessWidget {
  const OrderPlanCard({super.key, required this.plan, this.actions = const []});

  final OrderPlan plan;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 8, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.event, color: AppColors.chiliRed, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    formatDisplayDate(plan.date),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.adoboBrown,
                    ),
                  ),
                ),
                ...actions,
              ],
            ),
            Text(
              'Total ${formatMoney(plan.total)} of '
              '${formatMoney(plan.targetCost)} target',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            for (final item in plan.items)
              Padding(
                padding: const EdgeInsets.only(right: 8, top: 2),
                child: Row(
                  children: [
                    const Text('•  '),
                    Expanded(child: Text(item.name)),
                    Text(formatMoney(item.cost)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
